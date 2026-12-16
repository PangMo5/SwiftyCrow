// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import CoreGraphics
import CoreText
import Foundation

/// A capture arriving during preparation joins that work instead of compiling
/// a second request concurrently. Only the app's own sample goes to Vision.
actor OCRPreparation {

  // MARK: Lifecycle

  init(
    now: @escaping @Sendable () -> ContinuousClock.Instant = { .now },
    canRefresh: @escaping @Sendable () -> Bool = { true },
    register: @escaping @Sendable (@escaping Refresh) -> NSBackgroundActivityScheduler = { OCRPreparation.registerActivity($0) },
    operation: @escaping @Sendable () async throws -> Void,
  ) {
    self.now = now
    self.canRefresh = canRefresh
    self.register = register
    self.operation = operation
  }

  // MARK: Internal

  typealias Refresh = @Sendable () async -> NSBackgroundActivityScheduler.Result

  static let shared = OCRPreparation(canRefresh: {
    let process = ProcessInfo.processInfo
    let thermalState = process.thermalState
    return !process.isLowPowerModeEnabled
      && (thermalState == .nominal || thermalState == .fair)
      && !CaptureAnalysisExecutor.isUnderMemoryPressure
      && CGDisplayIsAsleep(CGMainDisplayID()) == 0
  }) {
    guard let image = preparationImage() else { throw CocoaError(.coderInvalidValue) }
    _ = try await VisionTextRecognizer.document(in: image, language: .auto)
  }

  func start() {
    guard !stopped, current == nil, activeRecognitions == 0, nextRefresh == nil else { return }
    prepare(.launch)
  }

  func setKeepReady(_ enabled: Bool) {
    guard !stopped, enabled != (schedule != nil) else { return }
    guard enabled else {
      schedule?.activity.invalidate()
      schedule = nil
      // Keep the original launch preparation and any work a capture has joined.
      if current?.trigger != .launch, activeRecognitions == 0 {
        current?.task.cancel()
      }
      return
    }

    let id = UUID()
    let activity = register { [weak self] in
      await self?.refreshIfNeeded(scheduledBy: id) ?? .finished
    }
    schedule = (id, activity)
    // Turning this on during a long-running session should help immediately.
    refreshIfIdle(.enabled)
  }

  @discardableResult
  func refreshIfNeeded(scheduledBy id: UUID? = nil) async -> NSBackgroundActivityScheduler.Result {
    guard let schedule else { return .finished }
    if let id {
      guard id == schedule.id else { return .finished }
      if schedule.activity.shouldDefer {
        return .deferred
      }
    }
    if let refresh = refreshIfIdle(id == nil ? .wake : .scheduled) {
      await refresh.value
    }
    return .finished
  }

  func withRecognition<Result: Sendable>(_ recognize: @Sendable () async throws -> Result) async throws -> Result {
    try Task.checkCancellation()
    activeRecognitions += 1
    defer {
      activeRecognitions -= 1
      postponeRefresh(by: Self.idleInterval)
    }
    // Awaiting raises the priority of preparation for a foreground capture.
    if let current {
      await current.task.value
    }
    try Task.checkCancellation()
    return try await recognize()
  }

  func cancel() {
    stopped = true
    schedule?.activity.invalidate()
    schedule = nil
    current?.task.cancel()
  }

  // MARK: Private

  private enum Trigger: String { case launch, enabled, wake, scheduled }

  private static let idleInterval = Duration.seconds(5 * 60)
  private static let retryInterval = Duration.seconds(30 * 60)

  private let now: @Sendable () -> ContinuousClock.Instant
  private let canRefresh: @Sendable () -> Bool
  private let register: @Sendable (@escaping Refresh) -> NSBackgroundActivityScheduler
  private let operation: @Sendable () async throws -> Void
  private var schedule: (id: UUID, activity: NSBackgroundActivityScheduler)?
  private var current: (trigger: Trigger, task: Task<Void, Never>)?
  private var nextRefresh: ContinuousClock.Instant?
  private var activeRecognitions = 0
  private var stopped = false

  private static func registerActivity(_ refresh: @escaping Refresh) -> NSBackgroundActivityScheduler {
    let bundleID = Bundle.main.bundleIdentifier ?? "dev.PangMo5.SwiftyCrow"
    let activity = NSBackgroundActivityScheduler(identifier: bundleID + ".ocrPreparation")
    activity.repeats = true
    activity.interval = 10 * 60
    activity.tolerance = 60
    // Maintenance can be deferred for the entire battery session. Schedule at
    // utility priority, keeping the actual sample recognition at background QoS.
    activity.qualityOfService = .utility
    activity.schedule { completion in
      Task(priority: .background) { completion(await refresh()) }
    }
    return activity
  }

  private static func preparationImage() -> CGImage? {
    guard
      let context = CGContext(
        data: nil,
        width: 480,
        height: 120,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
      )
    else { return nil }
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 480, height: 120))
    let text = NSAttributedString(string: "Screen text", attributes: [
      NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName("Helvetica" as CFString, 28, nil),
      NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0, alpha: 1),
    ])
    context.textPosition = CGPoint(x: 20, y: 50)
    CTLineDraw(CTLineCreateWithAttributedString(text), context)
    return context.makeImage()
  }

  @discardableResult
  private func refreshIfIdle(_ trigger: Trigger) -> Task<Void, Never>? {
    guard current == nil, activeRecognitions == 0, let nextRefresh, now() >= nextRefresh, canRefresh() else {
      return nil
    }
    return prepare(trigger)
  }

  @discardableResult
  private func prepare(_ trigger: Trigger) -> Task<Void, Never> {
    let work = Task(priority: trigger == .launch ? .utility : .background) {
      let start = now()
      defer { current = nil }
      do {
        try Task.checkCancellation()
        try await operation()
        let elapsed = now() - start
        // A purged model can take tens of seconds to rebuild. Avoid repeatedly
        // paying that cost in the background under sustained storage pressure.
        postponeRefresh(by: trigger != .launch && elapsed >= .seconds(2) ? Self.retryInterval : Self.idleInterval)
        Log.ocr.log(
          "Background document preparation completed in \(elapsed.loggedSeconds, privacy: .public)s (\(trigger.rawValue, privacy: .public))"
        )
      } catch is CancellationError {
        postponeRefresh(by: Self.idleInterval)
      } catch {
        postponeRefresh(by: Self.retryInterval)
        Log.ocr.error("Background document preparation failed: \(error.localizedDescription, privacy: .public)")
      }
    }
    current = (trigger, work)
    return work
  }

  private func postponeRefresh(by interval: Duration) {
    let deadline = now() + interval
    nextRefresh = max(nextRefresh ?? deadline, deadline)
  }

}
