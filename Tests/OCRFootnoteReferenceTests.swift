// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import CoreGraphics
import Foundation
import Testing
@testable import SwiftyCrow

struct OCRFootnoteReferenceTests {
  @Test(arguments: ["The instruments were calibrated.", "The instruments' were calibrated."])
  func `only the matching raised numeral can acquire a note reference`(_ transcript: String) throws {
    let context = try #require(CGContext(
      data: nil,
      width: 320,
      height: 140,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 320, height: 140))
    context.translateBy(x: 0, y: 140)
    context.scaleBy(x: 1, y: -1)
    context.setFillColor(CGColor(gray: 0, alpha: 1))
    func normalized(_ rect: CGRect) -> CGRect {
      rect.applying(CGAffineTransform(scaleX: 1.0 / 320, y: 1.0 / 140))
    }
    func one(x: CGFloat, y: CGFloat) {
      context.fill(CGRect(x: x + 2, y: y, width: 2, height: 10))
      context.fill(CGRect(x: x, y: y + 8, width: 6, height: 2))
      context.fill(CGRect(x: x, y: y + 1, width: 2, height: 2))
    }
    let bodyStyle = OverlaySourceAppearance(
      background: .white,
      foreground: .black,
      confidence: 1,
      foregroundConfidence: 1,
      fontSizeScale: 24.0 / 140,
    )
    let noteStyle = OverlaySourceAppearance(
      background: .white,
      foreground: .black,
      confidence: 1,
      foregroundConfidence: 1,
      fontSizeScale: 17.0 / 140,
    )
    let markerBox = normalized(CGRect(x: 18, y: 105, width: 6, height: 10))
    let note = OCRResult.Line(
      boundingBoxNormalized: normalized(CGRect(x: 18, y: 105, width: 160, height: 11)),
      text: "1. Reference note",
      appearance: noteStyle,
      styleRuns: [.init(range: NSRange(location: 0, length: 1), box: markerBox, appearance: noteStyle, inkBox: markerBox)],
    )
    let words = ["The", "instruments", "were", "calibrated", "."]
    let rects = [
      CGRect(x: 18, y: 22, width: 35, height: 18),
      CGRect(x: 61, y: 20, width: 122, height: 20),
      CGRect(x: 190, y: 23, width: 40, height: 17),
      CGRect(x: 239, y: 22, width: 75, height: 18),
      CGRect(x: 315, y: 38, width: 2, height: 2),
    ]
    var runs = zip(words, rects).map { word, rect in
      let box = normalized(rect)
      return OverlaySourceStyleRun(
        range: (transcript as NSString).range(of: word),
        box: box,
        appearance: bodyStyle,
        inkBox: box,
      )
    }
    if transcript.contains("'") {
      var alias = runs[1]
      alias.range = (transcript as NSString).range(of: "'")
      runs.insert(alias, at: 2)
    }
    let body = OCRResult.Line(
      boundingBoxNormalized: normalized(CGRect(x: 18, y: 20, width: 300, height: 20)),
      text: transcript,
      imageAspectRatio: 320.0 / 140,
      appearance: bodyStyle,
      styleRuns: runs,
    )
    context.fill(CGRect(x: 61, y: 26, width: 111, height: 14))
    one(x: 18, y: 105)
    let withoutMark = try #require(context.makeImage())
    let original = OCRResult(lines: [body, note])
    #expect(OCRFootnoteReferences.separating(in: original, image: withoutMark) == original)
    one(x: 177, y: 20)
    let marked = try #require(context.makeImage())
    let plain = OCRResult(lines: [body])
    #expect(OCRFootnoteReferences.separating(in: plain, image: marked) == plain)
    let result = OCRInlineSourceFragments.capturingAnnotations(original, image: marked)
    let corrected = try #require(result.lines.first)
    #expect(corrected.text == "The instruments¹ were calibrated.")
    #expect(corrected.styleRuns.count(where: { $0.sourceFragment?.kind == .annotation }) == 1)
    #expect(corrected.styleRuns.allSatisfy { Range($0.range, in: corrected.text) != nil })
    #expect(result.lines.last == note)
    var ambiguous = note
    ambiguous.text = "2. Another note"
    let conflict = OCRResult(lines: [body, note, ambiguous])
    #expect(OCRFootnoteReferences.separating(in: conflict, image: marked) == conflict)
  }
}
