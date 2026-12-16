// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import ComposableArchitecture
import Foundation
import Testing
@testable import SwiftyCrow

@MainActor
struct OverlayReadingOrderTests {

  // MARK: Internal

  @Test(arguments: [false, true])
  func `both copy actions follow the original vertical article`(_ translated: Bool) async {
    var state = withDependencies { $0.defaultFileStorage = .inMemory } operation: {
      RegionCaptureFeature.State(target: .region(.zero))
    }
    state.overlayLines = [
      line("川沿いの本屋", x: 0.07, vertical: false),
      line("私は足を止めた。", x: 0.58),
      line("窓に明かりが灯る。", x: 0.70),
      line("川沿いを歩く。", x: 0.81),
    ]
    for (i, text) in ["Bookshop", "I stopped.", "A light comes on.", "I walk by the river."].enumerated() {
      state.overlayLines[i].showTranslation(text, language: Locale.Language(identifier: "en"))
    }
    let result = LockIsolated("")
    let store = TestStore(initialState: state) { RegionCaptureFeature() } withDependencies: {
      $0.pasteboard.copyString = { result.setValue($0) }
    }
    let action: RegionCaptureFeature.Action = translated ? .copyTranslationRequested : .copyOriginalRequested
    await store.send(action) { $0.finished = true }
    await store.finish()
    let expected = translated
      ? "Bookshop\nI walk by the river.\nA light comes on.\nI stopped."
      : "川沿いの本屋\n川沿いを歩く。\n窓に明かりが灯る。\n私は足を止めた。"
    #expect(result.value == expected)
  }

  @Test
  func `columns retain their page bands and never cross an intervening caption`() {
    let items = [
      line("b", x: 0.5),
      line("a", x: 0.6, y: 0.12),
      line("d", x: 0.7, y: 0.56),
      line("c", x: 0.8, y: 0.57),
      line("caption", x: 0.8, y: 0.6, vertical: false),
      line("f", x: 0.82, y: 0.54),
      line("e", x: 0.92, y: 0.56),
    ]
    #expect(items.inSourceReadingOrder.map(\.source.text) == ["a", "b", "c", "d", "caption", "e", "f"])
    #expect(items.map(\.source.text) == ["b", "a", "d", "c", "caption", "f", "e"])
  }

  @Test
  func `Mongolian progresses left to right and independent regions keep their order`() {
    let items = [line("right", x: 0.7, locale: "mn-Mong"), line("left", x: 0.4, locale: "mn-Mong")]
    #expect(items.inSourceReadingOrder.map(\.source.text) == ["left", "right"])
    var separate = [line("left", x: 0.4), line("right", x: 0.8)]
    separate[1].source.recognitionContextID = 1
    #expect(separate.inSourceReadingOrder == separate)
    separate[1].source.recognitionContextID = nil
    separate[1].source.isReconstructedTextRegion = true
    #expect(separate.inSourceReadingOrder == separate)
  }

  // MARK: Private

  private func line(_ text: String, x: CGFloat, y: CGFloat = 0.10, vertical: Bool = true, locale: String = "ja") -> OverlayLine {
    let l = OCRResult.Line(
      boundingBoxNormalized: CGRect(x: x, y: y, width: 0.03, height: 0.37),
      text: text,
      isVerticalBlock: vertical,
      verticalCharScale: vertical
        ? 0.03
        : 0,
    )
    return OverlayLine(id: UUID(), source: .init(recognized: l, language: Locale.Language(identifier: locale)))
  }

}
