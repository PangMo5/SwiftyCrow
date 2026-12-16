// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import ComposableArchitecture
import ConcurrencyExtras
import Foundation
import Sharing
import Testing
import TOML
@testable import SwiftyCrow

struct OCRPreparationTests {

  // MARK: Internal

  @MainActor
  @Test
  func `a rapid change of mind is on disk before quitting`() async throws {
    let file = URL.temporaryDirectory.appending(path: UUID().uuidString + ".json")
    defer { try? FileManager.default.removeItem(at: file) }
    let state = withDependencies { $0.defaultFileStorage = .inMemory } operation: { SettingsFeature.State() }
    state.$settings = withDependencies { $0.defaultFileStorage = .fileSystem } operation: {
      Shared(wrappedValue: AppSettings(), .fileStorage(file))
    }
    let store = Store(initialState: state) { SettingsFeature() }
    for enabled in [true, false, true] {
      await store.send(.keepOCRReadyChanged(enabled)).finish()
      let saved = try JSONDecoder().decode(AppSettings.self, from: Data(contentsOf: file))
      #expect(saved.translation.keepOCRReady == enabled)
      #expect(store.settings == saved)
    }
  }

  @Test
  func `background preparation is opt in for new and existing configurations`() throws {
    #expect(!AppSettings().translation.keepOCRReady)
    for text in ["", "[translation]", "[translation]\nstrategy = \"lowLatency\""] {
      let settings = try TOMLDecoder().decode(AppSettings.self, from: text)
      #expect(!settings.translation.keepOCRReady)
    }
    let settings = try TOMLDecoder().decode(AppSettings.self, from: """
      [translation]
      strategy = "highFidelity"
      keepOCRReady = true
      """)
    #expect(settings.translation.keepOCRReady)
    #expect(settings.translation.strategy == .highFidelity)
    let encoded = try TOMLEncoder().encode(settings)
    let loaded = try TOMLDecoder().decode(AppSettings.self, from: String(decoding: encoded, as: UTF8.self))
    #expect(settings == loaded)
    #expect(throws: (any Error).self) {
      try TOMLDecoder().decode(AppSettings.self, from: "[translation]\nkeepOCRReady = \"true\"")
    }
  }

  @Test
  func `startup and foreground share one preparation`() async throws {
    let started = AsyncStream<Void>.makeStream()
    let release = AsyncStream<Void>.makeStream()
    let calls = LockIsolated(0)
    let preparation = OCRPreparation(register: Self.unscheduled) {
      calls.withValue { $0 += 1 }
      started.continuation.yield(())
      for await _ in release.stream { break }
      #expect(!Task.isCancelled)
    }
    await preparation.start()
    for await _ in started.stream { break }
    await preparation.start()
    await preparation.setKeepReady(true)
    await preparation.setKeepReady(false)
    async let first = preparation.withRecognition { 1 }
    async let second = preparation.withRecognition { 2 }
    release.continuation.yield(())
    let values = try await [first, second]
    #expect(values == [1, 2])
    await preparation.start()
    #expect(calls.value == 1)
  }

  @Test
  func `foreground before startup does not add a second recognition`() async throws {
    let calls = LockIsolated(0)
    let preparation = OCRPreparation(register: Self.unscheduled) { calls.withValue { $0 += 1 } }
    try await preparation.withRecognition { }
    await preparation.start()
    #expect(calls.value == 0)
  }

  @Test
  func `a late timer cannot run after disabling and re-enabling`() async throws {
    let time = LockIsolated(ContinuousClock.now)
    let registrations = LockIsolated([OCRPreparation.Refresh]())
    let calls = LockIsolated(0)
    let preparation = OCRPreparation(
      now: { time.value },
      register: { callback in
        registrations.withValue { $0.append(callback) }
        return Self.unscheduled(callback)
      },
    ) {
      calls.withValue { $0 += 1 }
      time.withValue { $0 += .seconds(28) }
    }
    await preparation.start()
    try await preparation.withRecognition { }
    await preparation.setKeepReady(true)
    await preparation.setKeepReady(true)
    await preparation.setKeepReady(false)
    await preparation.setKeepReady(true)
    let callbacks = registrations.value
    try #require(callbacks.count == 2)
    time.withValue { $0 += .seconds(600) }
    #expect(await callbacks[0]() == .finished)
    #expect(calls.value == 1)
    #expect(await callbacks[1]() == .finished)
    #expect(calls.value == 2)
    await preparation.cancel()
    time.withValue { $0 += .seconds(3600) }
    #expect(await callbacks[1]() == .finished)
    #expect(calls.value == 2)
  }

  @Test
  func `only idle sessions refresh and repeated wakes skip recent work`() async throws {
    let time = LockIsolated(ContinuousClock.now)
    let allowed = LockIsolated(true)
    let calls = LockIsolated(0)
    let preparation = OCRPreparation(now: { time.value }, canRefresh: { allowed.value }, register: Self.unscheduled) {
      calls.withValue { $0 += 1 }
    }
    try await preparation.withRecognition { }
    await preparation.setKeepReady(true)
    time.withValue { $0 += .seconds(299) }
    await preparation.refreshIfNeeded()
    #expect(calls.value == 0)
    time.withValue { $0 += .seconds(1) }
    allowed.setValue(false)
    await preparation.refreshIfNeeded()
    #expect(calls.value == 0)
    allowed.setValue(true)
    await preparation.refreshIfNeeded()
    await preparation.refreshIfNeeded()
    #expect(calls.value == 1)
    time.withValue { $0 += .seconds(600) }
    await preparation.refreshIfNeeded()
    #expect(calls.value == 2)
    await preparation.setKeepReady(false)
    time.withValue { $0 += .seconds(3600) }
    await preparation.refreshIfNeeded()
    #expect(calls.value == 2)
    await preparation.setKeepReady(true)
    await preparation.setKeepReady(true)
    try await preparation.withRecognition { }
    #expect(calls.value == 3)
    await preparation.cancel()
    time.withValue { $0 += .seconds(3600) }
    await preparation.setKeepReady(true)
    await preparation.refreshIfNeeded()
    #expect(calls.value == 3)
  }

  @Test
  func `a long capture blocks refresh and releases it even on failure`() async throws {
    let time = LockIsolated(ContinuousClock.now)
    let calls = LockIsolated(0)
    let preparation = OCRPreparation(now: { time.value }, register: Self.unscheduled) {
      calls.withValue { $0 += 1 }
    }
    try await preparation.withRecognition { }
    await preparation.setKeepReady(true)
    await #expect(throws: CancellationError.self) {
      try await preparation.withRecognition {
        time.withValue { $0 += .seconds(3600) }
        await preparation.refreshIfNeeded()
        throw CancellationError()
      }
    }
    await preparation.refreshIfNeeded()
    #expect(calls.value == 0)
    time.withValue { $0 += .seconds(600) }
    await preparation.refreshIfNeeded()
    #expect(calls.value == 1)
    await preparation.cancel()
  }

  @Test(arguments: [true, false])
  func `slow or failed refresh backs off without blocking real captures`(fails: Bool) async throws {
    let time = LockIsolated(ContinuousClock.now)
    let calls = LockIsolated(0)
    let preparation = OCRPreparation(now: { time.value }, register: Self.unscheduled) {
      calls.withValue { $0 += 1 }
      if fails {
        throw CocoaError(.coderInvalidValue)
      }
      time.withValue { $0 += .seconds(28) }
    }
    try await preparation.withRecognition { }
    await preparation.setKeepReady(true)
    time.withValue { $0 += .seconds(600) }
    await preparation.refreshIfNeeded()
    let value = try await preparation.withRecognition { "foreground" }
    #expect(value == "foreground")
    time.withValue { $0 += .seconds(1799) }
    await preparation.refreshIfNeeded()
    #expect(calls.value == 1)
    time.withValue { $0 += .seconds(1) }
    await preparation.refreshIfNeeded()
    #expect(calls.value == 2)
    await preparation.cancel()
  }

  @Test
  func `disabling cancels an unneeded refresh and a late callback cannot restart it`() async throws {
    let time = LockIsolated(ContinuousClock.now)
    let started = AsyncStream<Void>.makeStream()
    let release = AsyncStream<Void>.makeStream()
    let calls = LockIsolated(0)
    let preparation = OCRPreparation(now: { time.value }, register: Self.unscheduled) {
      calls.withValue { $0 += 1 }
      started.continuation.yield(())
      for await _ in release.stream { break }
      #expect(Task.isCancelled)
      try Task.checkCancellation()
    }
    try await preparation.withRecognition { }
    await preparation.setKeepReady(true)
    time.withValue { $0 += .seconds(600) }
    async let refresh = preparation.refreshIfNeeded()
    for await _ in started.stream { break }
    await preparation.refreshIfNeeded()
    await preparation.setKeepReady(false)
    release.continuation.finish()
    _ = await refresh
    time.withValue { $0 += .seconds(600) }
    await preparation.refreshIfNeeded()
    try await preparation.withRecognition { }
    #expect(calls.value == 1)
  }

  // MARK: Private

  /// Foundation only permits querying shouldDefer inside a real activity.
  /// Drive callbacks manually without submitting anything to the system scheduler.
  private final class ManualActivity: NSBackgroundActivityScheduler {
    override var shouldDefer: Bool {
      false
    }
  }

  private static let unscheduled: @Sendable (@escaping OCRPreparation.Refresh) -> NSBackgroundActivityScheduler = { _ in
    ManualActivity(identifier: "dev.PangMo5.SwiftyCrow.tests." + UUID().uuidString)
  }

}
