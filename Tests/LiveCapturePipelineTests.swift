// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import ComposableArchitecture
import CoreGraphics
import CustomDump
import Foundation
import Testing
import TOML
@testable import SwiftyCrow

@Suite("Live capture freshness")
@MainActor
struct LiveCapturePipelineTests {

  // MARK: Internal

  @Test
  func `identical pixels skip OCR and changed pixels coalesce until dismissal`() async throws {
    let first = try LiveFrame(image: image(gray: 0.2))
    let identical = try LiveFrame(image: image(gray: 0.2))
    let noisy = try LiveFrame(image: image(gray: 0.22))
    let changed = try LiveFrame(image: image(gray: 0.7))
    expectNoDifference(first.signature, identical.signature)
    #expect(first.signature != changed.signature)
    let calls = LockIsolated(0)
    let cancellations = LockIsolated(0)
    let clock = TestClock()
    let store = TestStore(initialState: state()) { CaptureFeature() } withDependencies: {
      $0.continuousClock = clock
      $0.ocr.recognizeText = { _, _ in
        calls.withValue { $0 += 1 }
        let stream = AsyncThrowingStream<OCRResult, any Error> { continuation in
          continuation.onTermination = { _ in cancellations.withValue { $0 += 1 } }
        }
        for try await result in stream { return result }
        throw CancellationError()
      }
    }
    store.exhaustivity = .off
    let frame = store.state.overlayFrame
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(first)))
    // Let the effect enter its controllable OCR stream.
    for _ in 0..<100 where calls.value < 1 { await Task.yield() }
    expectNoDifference(calls.value, 1)
    let generation = store.state.recognitionGeneration
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(identical)))
    expectNoDifference(store.state.recognitionGeneration, generation)
    expectNoDifference(calls.value, 1)
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(noisy)))
    expectNoDifference(calls.value, 1)
    expectNoDifference(cancellations.value, 0)
    #expect(store.state.pendingRecognitionFrame == noisy)
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(identical)))
    #expect(store.state.pendingRecognitionFrame == nil)
    expectNoDifference(calls.value, 1)
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(noisy)))
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(changed)))
    expectNoDifference(calls.value, 1)
    expectNoDifference(cancellations.value, 0)
    expectNoDifference(store.state.recognitionGeneration, generation)
    #expect(store.state.pendingRecognitionFrame == changed)
    await store.send(.dismissOverlay)
    await store.finish()
    expectNoDifference(cancellations.value, 1)
  }

  @Test
  func `discarded settings response retires OCR before settings return`() async throws {
    let first = try LiveFrame(image: image(gray: 0.2))
    let noisy = try LiveFrame(image: image(gray: 0.22))
    let continuations = LockIsolated<[AsyncThrowingStream<OCRResult, any Error>.Continuation]>([])
    let store = TestStore(initialState: state()) { CaptureFeature() } withDependencies: {
      $0.continuousClock = TestClock()
      $0.languageDetection = .liveValue
      $0.ocr.recognizeText = { _, _ in
        let stream = AsyncThrowingStream<OCRResult, any Error> { continuation in
          continuations.withValue { $0.append(continuation) }
        }
        for try await result in stream { return result }
        throw CancellationError()
      }
    }
    store.exhaustivity = .off
    let frame = store.state.overlayFrame
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(first)))
    for _ in 0..<100 where continuations.value.isEmpty { await Task.yield() }
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(noisy)))
    #expect(store.state.pendingRecognitionFrame == noisy)
    store.state.$settings.withLock { $0.languages.target = Language(code: "ja") }
    let oldOCR = try #require(continuations.value.first)
    oldOCR.yield(recognition())
    oldOCR.finish()
    await store.receive(\.liveCaptureResponse)
    #expect(!store.state.recognitionInFlight)
    #expect(store.state.pendingRecognitionFrame == nil)
    #expect(store.state.lastFrameSignature == nil)
    #expect(store.state.overlayLines.isEmpty)

    store.state.$settings.withLock { $0.languages.target = Language(code: "ko") }
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(noisy)))
    for _ in 0..<100 where continuations.value.count < 2 { await Task.yield() }
    expectNoDifference(continuations.value.count, 2)
    #expect(store.state.recognitionInFlight)
    await store.send(.dismissOverlay)
    await store.finish()
  }

  @Test
  func `continuous pixel changes keep translation and publish latest OCR`() async throws {
    let first = try LiveFrame(image: image(gray: 0.2))
    let second = try LiveFrame(image: image(gray: 0.9))
    let third = try LiveFrame(image: image(gray: 0.1))
    let newest = try LiveFrame(image: image(gray: 0.11))
    var initial = state()
    initial.lastFrameSignature = first.signature
    initial.recognitionSettings = LiveFrame.Settings(initial.settings)
    var translated = line()
    translated.showTranslation("안녕하세요", language: Locale.Language(identifier: "ko"))
    initial.overlayLines = [translated]
    initial.translationCache[.init(
      source: Locale.Language(identifier: "en").maximalIdentifier,
      strategy: .lowLatency,
      target: "ko",
      text: "Hello",
    )] = .init(text: "안녕하세요")
    let continuations = LockIsolated<[AsyncThrowingStream<OCRResult, any Error>.Continuation]>([])
    let recognizedFrames = LockIsolated<[LiveFrame.Signature]>([])
    let cancellations = LockIsolated(0)
    let store = TestStore(initialState: initial) { CaptureFeature() } withDependencies: {
      $0.continuousClock = TestClock()
      $0.uuid = .incrementing
      $0.ocr.recognizeText = { image, _ in
        let signature = try LiveFrame(image: image).signature
        recognizedFrames.withValue { $0.append(signature) }
        return try await withTaskCancellationHandler {
          let stream = AsyncThrowingStream<OCRResult, any Error> { continuation in
            continuations.withValue { $0.append(continuation) }
          }
          for try await result in stream { return result }
          throw CancellationError()
        } onCancel: {
          cancellations.withValue { $0 += 1 }
        }
      }
      $0.languageDetection = LanguageDetectionClient(detect: { _, _ in nil })
      $0.translation = TranslationClient(translateBatch: { items, _, _, _ in
        AsyncThrowingStream { continuation in
          for item in items { continuation.yield(.init(id: item.id, text: "번역: " + item.text)) }
          continuation.finish()
        }
      })
    }
    store.exhaustivity = .off
    let frame = initial.overlayFrame
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(second)))
    for _ in 0..<100 where continuations.value.count < 1 { await Task.yield() }
    expectNoDifference(store.state.overlayLines.map(\.translatedText), ["안녕하세요"])
    #expect(!store.state.overlayLines[0].sourcePixelsAreCurrent)
    #expect(!store.state.isCapturing)
    #expect(store.state.recognitionInFlight)
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(third)))
    await store.send(.liveFrameResponse(generation: 0, frame: frame, result: .success(newest)))
    expectNoDifference(recognizedFrames.value, [second.signature])
    expectNoDifference(cancellations.value, 0)
    #expect(store.state.pendingRecognitionFrame == newest)

    let firstOCR = try #require(continuations.value.first)
    firstOCR.yield(recognition())
    firstOCR.finish()
    await store.receive(\.liveCaptureResponse)
    for _ in 0..<100 where continuations.value.count < 2 { await Task.yield() }
    expectNoDifference(recognizedFrames.value, [second.signature, newest.signature])
    #expect(store.state.pendingRecognitionFrame == nil)

    expectNoDifference(store.state.overlayLines.map(\.translatedText), ["안녕하세요"])
    #expect(!store.state.overlayLines[0].shouldReplaceSourcePixels)
    // Even a small source edit reaches OCR and replaces the previous text.
    // The earlier completed OCR is applied while a newer frame is pending.
    var changed = recognition()
    changed.lines[0].text = "Goodbye"
    let latestOCR = try #require(continuations.value.last)
    latestOCR.yield(changed)
    latestOCR.finish()
    await store.receive(\.liveCaptureResponse)
    await store.receive(\.translationResponse)
    await store.receive(\.translationFinished)
    expectNoDifference(store.state.overlayLines.map(\.source.text), ["Goodbye"])
    expectNoDifference(store.state.overlayLines.map(\.translatedText), ["번역: Goodbye"])
    expectNoDifference(cancellations.value, 0)
    #expect(!store.state.recognitionInFlight)
    #expect(store.state.recognitionSignature == nil)
    #expect(store.state.lastFrameSignature == newest.signature)
    #expect(store.state.overlayLines[0].sourcePixelsAreCurrent)
    await store.send(.dismissOverlay)
    #expect(store.state.recognitionSignature == nil)
    #expect(store.state.pendingRecognitionFrame == nil)
    await store.finish()
  }

  @Test
  func `exact identity includes every pixel and excludes row padding`() throws {
    func frame(padding: UInt8, changed: UInt8 = 10) throws -> LiveFrame {
      var pixels = [UInt8](repeating: padding, count: 32)
      for row in 0..<2 {
        for column in 0..<3 {
          let offset = row * 16 + column * 4
          pixels[offset] = 10
          pixels[offset + 1] = 10
          pixels[offset + 2] = 10
          pixels[offset + 3] = 255
        }
      }
      pixels[24] = changed
      let provider = try #require(CGDataProvider(data: Data(pixels) as CFData))
      let image = try #require(CGImage(
        width: 3,
        height: 2,
        bitsPerComponent: 8,
        bitsPerPixel: 32,
        bytesPerRow: 16,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
        provider: provider,
        decode: nil,
        shouldInterpolate: false,
        intent: .defaultIntent,
      ))
      return try LiveFrame(image: image)
    }
    let original = try frame(padding: 0)
    let changedPadding = try frame(padding: 255)
    let smallEdit = try frame(padding: 0, changed: 20)
    let smallBrightLabel = try frame(padding: 0, changed: 220)
    expectNoDifference(original.signature, changedPadding.signature)
    #expect(smallEdit.signature != original.signature)
    #expect(smallBrightLabel.signature != original.signature)
  }

  @Test
  func `capture loop keeps sampling while OCR is suspended`() async throws {
    let clock = TestClock()
    let pixels = try image(gray: 0.4)
    let captures = LockIsolated(0)
    let recognitions = LockIsolated(0)
    let store = TestStore(initialState: state()) { CaptureFeature() } withDependencies: {
      $0.continuousClock = clock
      $0.screenCapture = ScreenCaptureClient(captureImage: { _, _, _ in
        captures.withValue { $0 += 1 }
        return pixels
      }, captureWindow: { _ in pixels }, captureWindowSnapshot: { _ in
        Issue.record("A fixed region must not capture a window")
        throw ScreenCaptureError.windowUnavailable
      })
      $0.ocr.recognizeText = { _, _ in
        recognitions.withValue { $0 += 1 }
        try await clock.sleep(for: .seconds(60))
        return OCRResult(lines: [])
      }
    }
    store.exhaustivity = .off
    await store.send(.setLive(true))
    await store.receive(\.liveFrameResponse)
    await clock.advance(by: .seconds(1))
    await store.receive(\.liveFrameResponse)
    #expect(captures.value >= 2)
    expectNoDifference(recognitions.value, 1)
    #expect(store.state.isCapturing)
    await store.send(.dismissOverlay)
    await store.finish()
  }

  @Test
  func `scroll invalidates both late OCR and late translations`() async throws {
    var initial = state()
    initial.overlayLines = [line()]
    initial.isTranslating = true
    initial.recognitionGeneration = 4
    initial.translationGeneration = 8
    initial.recognitionSignature = try LiveFrame(image: image(gray: 0.2)).signature
    initial.pendingRecognitionFrame = try LiveFrame(image: image(gray: 0.22))
    let store = TestStore(initialState: initial) { CaptureFeature() }
    store.exhaustivity = .off
    let frame = store.state.overlayFrame
    await store.send(.sourceInteractionBegan)
    #expect(store.state.overlayLines.isEmpty)
    #expect(!store.state.isTranslating)
    #expect(!store.state.recognitionInFlight)
    #expect(store.state.recognitionSignature == nil)
    #expect(store.state.pendingRecognitionFrame == nil)
    let afterScroll = store.state
    await store.send(.liveCaptureResponse(generation: 4, frame: frame, result: .success(capture())))
    await store.send(.translationResponse(
      generation: 8,
      lineID: line().id,
      key: .init(source: "en", strategy: .lowLatency, target: "ko", text: "Hello"),
      translation: .init(text: "안녕하세요"),
    ))
    expectNoDifference(store.state, afterScroll)
    await store.send(.dismissOverlay)
  }

  @Test
  func `first frame without recognition context hides old masks`() async throws {
    var initial = state()
    var translated = line()
    translated.showTranslation("안녕하세요", language: Locale.Language(identifier: "ko"))
    initial.overlayLines = [translated]
    let clock = TestClock()
    let store = TestStore(initialState: initial) { CaptureFeature() } withDependencies: {
      $0.continuousClock = clock
      $0.ocr.recognizeText = { _, _ in
        try await clock.sleep(for: .seconds(60))
        return OCRResult(lines: [])
      }
    }
    store.exhaustivity = .off
    await store.send(.liveFrameResponse(
      generation: 0,
      frame: store.state.overlayFrame,
      result: .success(try LiveFrame(image: image(gray: 0.8))),
    ))
    #expect(store.state.overlayLines.isEmpty)
    #expect(store.state.isCapturing)
    #expect(store.state.backdrop == nil)
    await store.send(.dismissOverlay)
    await store.finish()
  }

  @Test
  func `image size change clears translation and cancels old recognition`() async throws {
    let first = try LiveFrame(image: image(gray: 0.2))
    var initial = state()
    initial.recognitionSettings = LiveFrame.Settings(initial.settings)
    initial.lastFrameSignature = first.signature
    initial.overlayLines = [line()]
    let calls = LockIsolated(0)
    let cancellations = LockIsolated(0)
    let store = TestStore(initialState: initial) { CaptureFeature() } withDependencies: {
      $0.continuousClock = TestClock()
      $0.ocr.recognizeText = { _, _ in
        calls.withValue { $0 += 1 }
        let stream = AsyncThrowingStream<OCRResult, any Error> { continuation in
          continuation.onTermination = { reason in
            if case .cancelled = reason {
              cancellations.withValue { $0 += 1 }
            }
          }
        }
        for try await result in stream { return result }
        throw CancellationError()
      }
    }
    store.exhaustivity = .off
    let frame = initial.overlayFrame
    await store.send(.liveFrameResponse(
      generation: 0,
      frame: frame,
      result: .success(try LiveFrame(image: image(gray: 0.9))),
    ))
    for _ in 0..<100 where calls.value < 1 { await Task.yield() }
    #expect(!store.state.overlayLines.isEmpty)
    let oldGeneration = store.state.recognitionGeneration
    await store.send(.liveFrameResponse(
      generation: 0,
      frame: frame,
      result: .success(try LiveFrame(image: image(gray: 0.9, width: 64))),
    ))
    for _ in 0..<100 where calls.value < 2 || cancellations.value < 1 { await Task.yield() }
    expectNoDifference(calls.value, 2)
    expectNoDifference(cancellations.value, 1)
    #expect(store.state.overlayLines.isEmpty)
    #expect(store.state.recognitionGeneration > oldGeneration)
    #expect(store.state.pendingRecognitionFrame == nil)
    let resizedState = store.state
    await store.send(.liveCaptureResponse(generation: oldGeneration, frame: frame, result: .success(capture())))
    expectNoDifference(store.state, resizedState)
    await store.send(.dismissOverlay)
    await store.finish()
  }

  @Test
  func `empty OCR retires translation and rejects its late response`() async {
    var initial = state()
    initial.overlayLines = [line()]
    initial.isTranslating = true
    initial.translationGeneration = 8
    initial.recognitionSettings = LiveFrame.Settings(initial.settings)
    let store = TestStore(initialState: initial) { CaptureFeature() }
    store.exhaustivity = .off
    let empty = capture(sources: [])
    await store.send(.liveCaptureResponse(generation: 0, frame: initial.overlayFrame, result: .success(empty)))
    #expect(store.state.overlayLines.isEmpty)
    #expect(!store.state.isTranslating)
    #expect(store.state.translationRequestContext == nil)
    let cleared = store.state
    await store.send(.translationResponse(
      generation: 8,
      lineID: line().id,
      key: .init(source: "en", strategy: .lowLatency, target: "ko", text: "Hello"),
      translation: .init(text: "안녕하세요"),
    ))
    expectNoDifference(store.state, cleared)
    await store.send(.dismissOverlay)
    await store.finish()
  }

  @Test
  func `failure clears stale content and allows identical frame retry`() async throws {
    var initial = state()
    initial.overlayLines = [line()]
    initial.lastFrameSignature = try LiveFrame(image: image(gray: 0.4)).signature
    let store = TestStore(initialState: initial) { CaptureFeature() }
    store.exhaustivity = .off
    await store.send(.liveFrameResponse(
      generation: 0,
      frame: store.state.overlayFrame,
      result: .failure(ScreenCaptureError.emptyRegion),
    ))
    #expect(store.state.overlayLines.isEmpty)
    #expect(store.state.lastFrameSignature == nil)
    #expect(store.state.lastError != nil)
    #expect(store.state.isLive)
  }

  @Test
  func `request geometry uses original snapshot so small drift cannot accumulate`() {
    let original = line().source
    let size = CGSize(width: 1000, height: 600)
    var drifted = original
    drifted.box.origin.x += 0.01
    #expect(drifted.canReuseTranslation(relativeTo: original, imageSize: size))
    drifted.box.origin.x += 0.01
    #expect(!drifted.canReuseTranslation(relativeTo: original, imageSize: size))
    var reflowed = original
    reflowed.box.size.width += 0.08
    #expect(!reflowed.canReuseTranslation(relativeTo: original, imageSize: size))
  }

  @Test
  func `material OCR movement replaces in flight translation request`() async {
    var initial = state()
    let original = line()
    initial.overlayLines = [original]
    initial.recognitionSettings = LiveFrame.Settings(initial.settings)
    initial.isTranslating = true
    initial.translationRequestContext = .init(
      strategy: .lowLatency,
      target: "ko",
      imageSize: CGSize(width: 1000, height: 600),
      sources: [original.id: original.source],
    )
    let requests = LockIsolated(0)
    let store = TestStore(initialState: initial) { CaptureFeature() } withDependencies: {
      $0.languageDetection = LanguageDetectionClient(detect: { _, _ in nil })
      $0.translation = TranslationClient(translateBatch: { items, _, _, _ in
        requests.withValue { $0 += 1 }
        return AsyncThrowingStream { continuation in
          for item in items { continuation.yield(.init(id: item.id, text: "안녕하세요")) }
          continuation.finish()
        }
      })
    }
    store.exhaustivity = .off
    var movedSource = original.source
    movedSource.box.origin.y += 0.2
    let moved = capture(sources: [movedSource], previous: [original])
    await store.send(.liveCaptureResponse(generation: 0, frame: initial.overlayFrame, result: .success(moved)))
    await store.receive(\.translationResponse)
    await store.receive(\.translationFinished)
    expectNoDifference(requests.value, 1)
    expectNoDifference(store.state.translationGeneration, 1)
    expectNoDifference(store.state.overlayLines[0].source.box, moved.sources[0].box)
    expectNoDifference(store.state.overlayLines[0].translatedText, "안녕하세요")
  }

  @Test
  func `cadence adapts to changes and backs off after failures`() throws {
    let first = try LiveFrame(image: image(gray: 0.2)).signature
    let changed = try LiveFrame(image: image(gray: 0.7)).signature
    var cadence = LiveCaptureCadence()
    expectNoDifference(cadence.interval(after: first), .milliseconds(150))
    expectNoDifference(cadence.interval(after: first), .milliseconds(150))
    expectNoDifference(cadence.interval(after: first), .milliseconds(150))
    expectNoDifference(cadence.interval(after: first), .milliseconds(500))
    expectNoDifference(cadence.interval(after: changed), .milliseconds(150))
    expectNoDifference(cadence.interval(after: nil), .milliseconds(500))
    expectNoDifference(cadence.interval(after: nil), .seconds(1))
    expectNoDifference(cadence.interval(after: nil), .seconds(2))
    expectNoDifference(cadence.interval(after: nil), .seconds(2))
    expectNoDifference(cadence.interval(after: changed), .milliseconds(150))
  }

  @Test
  func `legacy capture interval is ignored and not written back`() throws {
    let settings = try TOMLDecoder().decode(AppSettings.self, from: """
      [capture]
      interval = 99.0
      [languages.target]
      code = "ko"
      """)
    expectNoDifference(settings.languages.target, Language(code: "ko"))
    let encoded = String(decoding: try TOMLEncoder().encode(settings), as: UTF8.self)
    #expect(!settings.capture.freezeBeforeSelection)
    #expect(encoded.contains("freezeBeforeSelection = false"))
    #expect(!encoded.contains("interval"))
  }

  @Test
  func `live window selection captures its identity instead of the display rectangle`() async throws {
    let pixels = try image(gray: 0.4)
    let selected = CGRect(x: 40, y: 50, width: 320, height: 160)
    let calls = LockIsolated<[CGWindowID]>([])
    let store = TestStore(initialState: state()) { CaptureFeature() } withDependencies: {
      $0.continuousClock = TestClock()
      $0.regionSelector.selectRegion = { _ in .window(id: 42, frame: selected) }
      $0.screenCapture.captureWindowSnapshot = { id in
        calls.withValue { $0.append(id) }
        return CapturedWindow(image: pixels, frame: selected)
      }
      $0.screenCapture.captureImage = { _, _, _ in
        Issue.record("Window identity was discarded")
        return pixels
      }
      $0.ocr.recognizeText = { _, _ in OCRResult(lines: []) }
    }
    store.exhaustivity = .off
    await store.send(.liveSelectRequested)
    await store.receive(\.liveTargetSelected)
    await store.receive(\.setLive)
    await store.receive(\.liveFrameResponse)
    #expect(store.state.sourceWindowID == 42)
    #expect(calls.value == [42])
    #expect(store.state.overlayFrame.selectionKind == .window)
    #expect(store.state.lastFrameSignature != nil)
    #expect(store.state.overlayFrame.rect == selected)
    await store.send(.dismissOverlay)
    await store.finish()
  }

  @Test
  func `source window movement retires old frame work without changing selection`() async throws {
    var initial = state()
    initial.isLive = false
    initial.sourceWindowID = 42
    initial.overlayLines = [line()]
    let oldFrame = initial.overlayFrame
    let oldGeneration = initial.captureGeneration
    let snapshot = try LiveFrame(image: image(gray: 0.3))
    let moved = CGRect(x: 300, y: 200, width: 600, height: 400)
    let store = TestStore(initialState: initial) { CaptureFeature() }
    store.exhaustivity = .off
    await store.send(.sourceWindowGeometryChanged(id: 42, frame: moved))
    #expect(store.state.overlayFrame.rect == moved)
    #expect(store.state.sourceWindowID == 42)
    #expect(store.state.overlayLines.isEmpty)
    #expect(store.state.captureGeneration > oldGeneration)
    #expect(store.state.recognitionGeneration > initial.recognitionGeneration)
    #expect(store.state.translationGeneration > initial.translationGeneration)
    await store.send(.liveFrameResponse(generation: oldGeneration, frame: oldFrame, result: .success(snapshot)))
    #expect(store.state.recognitionSignature == nil)
    await store.send(.sourceWindowGeometryChanged(id: 99, frame: .zero))
    #expect(store.state.overlayFrame.rect == moved)
    await store.send(.sourceWindowGeometryChanged(id: 42, frame: nil))
    #expect(!store.state.sourceWindowAvailable)
    #expect(!store.state.isLive)
    await store.finish()
  }

  @Test
  func `unavailable window suspends capture until the same window returns`() async throws {
    let clock = TestClock()
    let pixels = try image(gray: 0.3)
    let frame = CGRect(x: 10, y: 20, width: 320, height: 160)
    let captures = LockIsolated(0)
    var initial = state()
    initial.sourceWindowID = 42
    initial.$overlayFrame.withLock { $0 = OverlayFrame(rect: frame) }
    let store = TestStore(initialState: initial) { CaptureFeature() } withDependencies: {
      $0.continuousClock = clock
      $0.screenCapture.captureWindowSnapshot = { _ in
        captures.withValue { $0 += 1 }
        return CapturedWindow(image: pixels, frame: frame)
      }
      $0.ocr.recognizeText = { _, _ in OCRResult(lines: []) }
    }
    store.exhaustivity = .off
    await store.send(.sourceWindowGeometryChanged(id: 42, frame: nil))
    #expect(store.state.isLive)
    #expect(!store.state.sourceWindowAvailable)
    await clock.advance(by: .seconds(10))
    #expect(captures.value == 0)
    await store.send(.sourceWindowGeometryChanged(id: 42, frame: frame))
    await store.receive(\.liveFrameResponse)
    #expect(captures.value == 1)
    #expect(store.state.sourceWindowAvailable)
    await store.send(.dismissOverlay)
    await store.finish()
  }

  @Test
  func `closing the selected window does not recall its old screen rectangle`() async {
    var initial = state()
    initial.sourceWindowID = 42
    let store = TestStore(initialState: initial) { CaptureFeature() }
    store.exhaustivity = .off
    await store.send(.sourceWindowClosed(id: 99))
    #expect(store.state.overlayActive)
    await store.send(.sourceWindowClosed(id: 42))
    await store.receive(\.dismissOverlay)
    #expect(store.state.sourceWindowID == nil)
    #expect(!store.state.overlayFrame.hasSelection)
    #expect(!store.state.overlayActive)
    #expect(!store.state.isLive)
    await store.send(.toggleLiveOverlayRequested)
    #expect(!store.state.overlayActive)
    await store.finish()
  }

  @Test
  func `unchanged sources keep completed content even after cache eviction`() async {
    var initial = state()
    var translated = line()
    translated.showTranslation("안녕하세요", language: .init(identifier: "ko"))
    initial.overlayLines = [translated]
    initial.recognitionSettings = LiveFrame.Settings(initial.settings)
    initial.translationGeneration = 4
    let store = TestStore(initialState: initial) { CaptureFeature() }
    let same = capture(sources: [translated.source], previous: [translated])
    await store.send(.liveCaptureResponse(generation: 0, frame: initial.overlayFrame, result: .success(same))) {
      $0.imageSize = same.imageSize
    }
    #expect(store.state.translationGeneration == 4)
    #expect(store.state.overlayLines.first?.translatedText == "안녕하세요")
  }

  @Test
  func `unchanged but unavailable content retries translation`() async {
    var initial = state()
    var failed = line()
    failed.showUnavailable()
    initial.overlayLines = [failed]
    initial.translationUnavailable = true
    initial.recognitionSettings = LiveFrame.Settings(initial.settings)
    let store = TestStore(initialState: initial) { CaptureFeature() } withDependencies: {
      $0.translation.translateBatch = { lines, _, _, _ in
        AsyncThrowingStream { continuation in
          for line in lines { continuation.yield(.init(id: line.id, text: "안녕하세요")) }
          continuation.finish()
        }
      }
    }
    store.exhaustivity = .off
    let same = capture(sources: [failed.source], previous: [failed])
    await store.send(.liveCaptureResponse(generation: 0, frame: initial.overlayFrame, result: .success(same)))
    await store.receive(\.translationResponse)
    await store.receive(\.translationFinished)
    #expect(store.state.overlayLines.first?.translatedText == "안녕하세요")
    #expect(!store.state.translationUnavailable)
  }

  // MARK: Private

  private func state() -> CaptureFeature.State {
    var state = CaptureFeature.State()
    state.overlayActive = true
    state.isLive = true
    state.$settings.withLock {
      $0.languages.source = Language(code: "en")
      $0.languages.target = Language(code: "ko")
    }
    return state
  }

  private func line() -> OverlayLine {
    OverlayLine(
      id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
      source: .init(recognized: recognition().lines[0], language: Locale.Language(identifier: "en")),
      initialContent: .pending,
    )
  }

  private func capture(sources: [OverlayLine.Source]? = nil, previous: [OverlayLine] = []) -> CaptureFeature.LiveCapture {
    .init(
      backdrop: nil,
      imageSize: CGSize(width: 1000, height: 600),
      rawSources: sources ?? [line().source],
      previous: previous,
      witness: { _ in nil },
    )
  }

  private func recognition() -> OCRResult {
    OCRResult(lines: [
      .init(boundingBoxNormalized: CGRect(x: 0.2, y: 0.2, width: 0.3, height: 0.06), text: "Hello")
    ])
  }

  private func image(gray: CGFloat, width: Int = 32) throws -> CGImage {
    let context = try #require(CGContext(
      data: nil,
      width: width,
      height: 16,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    context.setFillColor(CGColor(gray: gray, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: width, height: 16))
    return try #require(context.makeImage())
  }

}
