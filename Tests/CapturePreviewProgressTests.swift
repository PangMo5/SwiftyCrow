// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import ComposableArchitecture
import Foundation
import Testing
@testable import SwiftyCrow

// MARK: - CapturePreviewProgressTests

@MainActor
struct CapturePreviewProgressTests {

  // MARK: Internal

  @Test(arguments: [false, true])
  func `auto source failure keeps original and stops loading with an explicit error`(_ missingModel: Bool) async throws {
    var state = withDependencies { $0.defaultFileStorage = .inMemory } operation: {
      RegionCaptureFeature.State(target: .region(.zero))
    }
    state.isRecognizing = true
    let original = try #require(fixture())
    state.backdrop = original
    state.$settings.withLock {
      $0.languages.source = .auto
      $0.languages.target = Language(code: "ko")
    }
    let store = Store(initialState: state) { RegionCaptureFeature() } withDependencies: {
      $0.uuid = .incrementing
      $0.languageDetection = .liveValue
      $0.translation.translateBatch = { _, source, target, _ in
        #expect(source.languageCode?.identifier == "de")
        #expect(target.languageCode?.identifier == "ko")
        return AsyncThrowingStream {
          if missingModel {
            $0.finish(throwing: TranslationModelResolver.ModelError(message: "Required model is not installed."))
          } else {
            $0.finish()
          }
        }
      }
    }
    var line = OCRResult.Line(boundingBoxNormalized: .zero, text: "Künstliche Intelligenz")
    line.recognitionLanguages = ["de"]
    await store.send(.captured(.success(.init(lines: [line])))).finish()
    #expect(!store.state.isRecognizing && !store.state.isRestoring && !store.state.isTranslating)
    #expect(store.state.lastError != nil)
    #expect(store.state.translationUnavailable == missingModel)
    #expect(store.state.overlayLines[0].isUnavailable)
    #expect(store.state.overlayLines[0].translatedText == nil)
    #expect(!store.state.overlayLines[0].shouldReplaceSourcePixels)
    #expect(store.state.backdrop == original)
  }

  @Test
  func `translation can finish during restoration but cannot paint unrestored pixels`() async throws {
    var state = withDependencies { $0.defaultFileStorage = .inMemory } operation: {
      RegionCaptureFeature.State(target: .region(CGRect(x: 0, y: 0, width: 300, height: 200)))
    }
    state.isRecognizing = true
    state.$settings.withLock {
      $0.languages.source = Language(code: "en")
      $0.languages.target = Language(code: "ko")
    }
    let store = Store(initialState: state) { RegionCaptureFeature() } withDependencies: {
      $0.uuid = .incrementing
      $0.languageDetection = .liveValue
      $0.translation.translateBatch = { lines, _, _, _ in
        AsyncThrowingStream { continuation in
          for line in lines { continuation.yield(.init(id: line.id, text: "번역 완료")) }
          continuation.finish()
        }
      }
    }
    var line = OCRResult.Line(boundingBoxNormalized: CGRect(x: 0.1, y: 0.2, width: 0.8, height: 0.1), text: "Open the settings")
    let original = try #require(fixture())
    store.send(.capturePreviewReady(original))
    let plan = await withDependencies {
      $0.uuid = .incrementing
      $0.languageDetection = .liveValue
    } operation: {
      await RegionCaptureFeature().translationPlan(.init(lines: [line]), settings: state.settings, restorationPending: true)
    }
    await store.send(.recognized(plan, restorationPending: true)).finish()
    let id = store.state.overlayLines[0].id
    #expect(store.state.isRestoring)
    #expect(store.state.overlayLines[0].translatedText == "번역 완료")
    #expect(!store.state.overlayLines[0].shouldReplaceSourcePixels)
    // Final masks update the same line identity without replacing the image.
    #expect(store.state.backdrop == original)
    line.replacementPatches = [.init(box: line.boundingBoxNormalized)]
    await store.send(.captured(.success(.init(lines: [line])))).finish()
    #expect(!store.state.isRestoring)
    #expect(store.state.overlayLines[0].id == id)
    #expect(store.state.overlayLines[0].translatedText == "번역 완료")
    #expect(store.state.overlayLines[0].shouldReplaceSourcePixels)
    #expect(store.state.overlayLines[0].source.replacementPatches == line.replacementPatches)
  }

  @Test
  func `restoration failure discards provisional translations and late responses`() async throws {
    var state = withDependencies { $0.defaultFileStorage = .inMemory } operation: {
      RegionCaptureFeature.State(target: .region(.zero))
    }
    state.isRestoring = true
    let original = try #require(fixture())
    state.backdrop = original
    let store = Store(initialState: state) { RegionCaptureFeature() }
    await store.send(.captured(.failure(CocoaError(.coderInvalidValue)))).finish()
    let late = OverlayLine(id: UUID(), source: .init(
      recognized: .init(boundingBoxNormalized: .zero, text: "Late recognition"),
      language: .init(identifier: "en"),
    ))
    store.send(.recognized(
      .init(lines: [late], batches: [], target: .init(identifier: "ko"), strategy: .lowLatency),
      restorationPending: true,
    ))
    store.send(.translationResponse(id: UUID(), translation: .init(text: "late"), target: Locale.Language(identifier: "ko")))
    #expect(store.state.overlayLines.isEmpty)
    #expect(store.state.backdrop == original)
    #expect(!store.state.isRestoring)
  }

  @Test
  func `original preview is available while OCR runs and survives an OCR failure`() async throws {
    var state = withDependencies { $0.defaultFileStorage = .inMemory } operation: {
      RegionCaptureFeature.State(target: .region(CGRect(x: 0, y: 0, width: 300, height: 200)))
    }
    state.isRecognizing = true
    let store = TestStore(initialState: state) { RegionCaptureFeature() }
    let image = try #require(fixture())
    let size = CGSize(width: 300, height: 200)
    await store.send(.capturePreviewReady(image)) {
      $0.backdrop = image
    }
    await store.send(.captureIsTakingLong) { $0.isTakingLong = true }
    let error = DeadlineExceededError(stage: .ocr)
    await store.send(.captured(.failure(error))) {
      $0.isRecognizing = false
      $0.isTakingLong = false
      $0.lastError = error.localizedDescription
    }
    #expect(store.state.backdrop == image)
    #expect(store.state.imageSize == size)
  }

  // MARK: Private

  private func fixture() -> OverlayBackdrop? {
    CGContext(
      data: nil,
      width: 300,
      height: 200,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    )?
      .makeImage().map { OverlayBackdrop(image: $0) }
  }

}
