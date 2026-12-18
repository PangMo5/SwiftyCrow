// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import ComposableArchitecture
import CoreGraphics
import Foundation
import Sharing
import Testing
import TOML
@testable import SwiftyCrow

struct SelectionSnapshotTests {
  @Test
  func `screen freezing is opt in and survives a TOML round trip`() throws {
    #expect(!AppSettings().capture.freezeBeforeSelection)
    for config in ["", "[capture]", "[capture]\ninterval = 3.0", "[translation]\nkeepOCRReady = true"] {
      let settings = try TOMLDecoder().decode(AppSettings.self, from: config)
      #expect(!settings.capture.freezeBeforeSelection)
    }
    let enabled = try TOMLDecoder().decode(AppSettings.self, from: "[capture]\nfreezeBeforeSelection = true")
    #expect(enabled.capture.freezeBeforeSelection)
    let data = try TOMLEncoder().encode(enabled)
    let restored = try TOMLDecoder().decode(AppSettings.self, from: String(decoding: data, as: UTF8.self))
    #expect(restored == enabled)
    #expect(throws: (any Error).self) {
      try TOMLDecoder().decode(AppSettings.self, from: "[capture]\nfreezeBeforeSelection = \"true\"")
    }
  }

  @Test
  @MainActor
  func `changing the setting immediately affects the next capture and persists on quit`() async throws {
    let url = URL.temporaryDirectory.appending(path: UUID().uuidString + ".json")
    defer { try? FileManager.default.removeItem(at: url) }
    let state = withDependencies {
      $0.defaultFileStorage = .inMemory
      $0.defaultAppStorage = .inMemory
    } operation: { AppFeature.State() }
    let settings = withDependencies { $0.defaultFileStorage = .fileSystem } operation: {
      Shared(wrappedValue: AppSettings(), .fileStorage(url))
    }
    state.settingsScreen.$settings = settings
    state.capture.$settings = settings
    let calls = LockIsolated<[String]>([])
    let rect = CGRect(x: 10, y: 20, width: 50, height: 20)
    let store = Store(initialState: state) { AppFeature() } withDependencies: {
      $0.regionSelector.selectRegion = { mode in
        #expect(mode == .region)
        calls.withValue { $0.append("select") }
        return .region(rect)
      }
      $0.regionSelector.selectFrozenRegion = {
        calls.withValue { $0.append("snapshot") }
        return nil
      }
      $0.regionResult.present = { source in
        guard case .target(.region(let selected)) = source else {
          Issue.record("Expected capture after the drag")
          return
        }
        #expect(selected == rect)
        calls.withValue { $0.append("present") }
      }
    }
    await store.send(.capture(.selectRegionRequested)).finish()
    #expect(calls.value == ["select", "present"])
    for enabled in [true, false] {
      calls.setValue([])
      await store.send(.settingsScreen(.freezeBeforeSelectionChanged(enabled))).finish()
      let saved = try JSONDecoder().decode(AppSettings.self, from: Data(contentsOf: url))
      #expect(saved.capture.freezeBeforeSelection == enabled)
      await store.send(.capture(.selectRegionRequested)).finish()
      #expect(calls.value == (enabled ? ["snapshot"] : ["select", "present"]))
    }
  }

  @Test
  @MainActor
  func `live selection never freezes the desktop`() async {
    let state = withDependencies { $0.defaultFileStorage = .inMemory } operation: { CaptureFeature.State() }
    state.$settings.withLock { $0.capture.freezeBeforeSelection = true }
    let calls = LockIsolated(0)
    let store = TestStore(initialState: state) { CaptureFeature() } withDependencies: {
      $0.regionSelector.selectRegion = { mode in
        #expect(mode == .region)
        calls.withValue { $0 += 1 }
        return nil
      }
    }
    await store.send(.liveSelectRequested).finish()
    #expect(calls.value == 1)
  }

  @Test
  func `each display is captured once and crops keep their original pixels`() async throws {
    let left = SelectionDisplay(id: 12, frame: CGRect(x: -60, y: 20, width: 60, height: 40), scale: 2)
    let main = SelectionDisplay(id: 7, frame: CGRect(x: 0, y: 0, width: 120, height: 80), scale: 1)
    let calls = LockIsolated<[CGDirectDisplayID]>([])
    var client = ScreenCaptureClient()
    client.captureImage = { frame, id, excludedPID in
      #expect(frame == nil)
      #expect(excludedPID == ProcessInfo.processInfo.processIdentifier)
      let id = try #require(id)
      calls.withValue { $0.append(id) }
      let context = try #require(CGContext(
        data: nil,
        width: 120,
        height: 80,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
      ))
      context.setFillColor(CGColor(gray: 0, alpha: 1))
      context.fill(CGRect(x: 0, y: 0, width: 120, height: 80))
      if id == left.id {
        context.setFillColor(CGColor(gray: 1, alpha: 1))
        context.fill(CGRect(x: 11, y: 55, width: 20, height: 18))
      }
      return try #require(context.makeImage())
    }
    let snapshots = try await SelectionSnapshot.capture([left, main], using: client)
    #expect(calls.value.sorted() == [7, 12])
    let retina = try #require(snapshots.first { $0.display == left })
    let crop = try await retina.crop(CGRect(x: -54.5, y: 47.5, width: 10, height: 9))
    #expect(crop.width == 20 && crop.height == 18)
    let data = try #require(crop.dataProvider?.data)
    let bytes = try #require(CFDataGetBytePtr(data))
    for y in 0..<crop.height {
      for x in 0..<crop.width {
        #expect(bytes[y * crop.bytesPerRow + x * 4] == 255)
      }
    }
    let standard = try #require(snapshots.first { $0.display == main })
    let other = try await standard.crop(CGRect(x: 11, y: 55, width: 20, height: 18))
    #expect(other.width == 20 && other.height == 18)
    let otherData = try #require(other.dataProvider?.data)
    #expect(CFDataGetBytePtr(otherData)?[0] == 0)
    #expect(calls.value.count == 2)
  }

  @Test
  func `a stale display scale cannot silently change the selected region`() async throws {
    let display = SelectionDisplay(id: 5, frame: CGRect(x: 0, y: 0, width: 32, height: 32), scale: 2)
    var client = ScreenCaptureClient()
    client.captureImage = { _, _, _ in
      let context = try #require(CGContext(
        data: nil,
        width: 32,
        height: 32,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
      ))
      return try #require(context.makeImage())
    }
    await #expect(throws: ScreenCaptureError.noDisplay) {
      try await SelectionSnapshot.capture([display], using: client)
    }
  }
}
