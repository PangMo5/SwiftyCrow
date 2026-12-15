// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import CoreGraphics
import Foundation
import Testing
@testable import SwiftyCrow

@Suite("Script and glyph count evidence")
struct OCRReadingRecoveryTests {
  @Test
  func `a disputed cell must be the only difference and match the crop omission`() {
    #expect(OCRReadingRecovery.confirmsSubstitution("港口的歷史", original: "港口昀歷史", withoutGlyph: "港口歷史"))
    #expect(!OCRReadingRecovery.confirmsSubstitution("港口的歷史", original: "渡口昀歷史", withoutGlyph: "港口歷史"))
    #expect(!OCRReadingRecovery.confirmsSubstitution("港口的歷史", original: "港口昀歷史", withoutGlyph: "港口昀史"))
    #expect(!OCRReadingRecovery.confirmsSubstitution("港口、歷史", original: "港口昀歷史", withoutGlyph: "港口歷史"))
  }

  @Test
  func `a longer Han reading needs every original glyph and the measured pitch`() {
    #expect(OCRReadingRecovery.isComplete("港口的歷史", extending: "港口歷史", count: 5))
    #expect(OCRReadingRecovery.isComplete("松樹的葉，海中的魚", extending: "松樹葉，海中魚", count: 9))
    #expect(!OCRReadingRecovery.isComplete("港口的歷史", extending: "港口歷史", count: 6))
    #expect(!OCRReadingRecovery.isComplete("港口的历史", extending: "港口歷史", count: 5))
    #expect(!OCRReadingRecovery.isComplete("港口、歷史", extending: "港口歷史", count: 5))
    #expect(!OCRReadingRecovery.isComplete("港口的歷史", extending: "港口的歷史", count: 5))
    #expect(!OCRReadingRecovery.isComplete("港口的歷史", extending: "口港歷史", count: 5))
  }

  @Test
  func `rereading a weak Latin word cannot rewrite neighboring words or real Cyrillic`() {
    #expect(OCRReadingRecovery.acceptsLatin("Keep me informed", original: "Кеер me informed"))
    #expect(OCRReadingRecovery.acceptsLatin("Sample DNS query", original: "Sample DS query"))
    #expect(!OCRReadingRecovery.acceptsLatin("Keep me updated", original: "Кеер me informed"))
    #expect(!OCRReadingRecovery.acceptsLatin("Keep me informed", original: "Крот me informed"))
    #expect(!OCRReadingRecovery.acceptsLatin("Sample DDS query", original: "Sample SD query"))
    #expect(!OCRReadingRecovery.acceptsLatin("Sample DNS query", original: "Sample D query"))
    #expect(!OCRReadingRecovery.acceptsLatin("Sample DNS query", original: "Sample DS-query"))
  }

  @Test(arguments: [false, true])
  func `character pitch requires real gaps and excludes a nearby rule`(_ dark: Bool) throws {
    let context = try #require(CGContext(
      data: nil,
      width: 108,
      height: 30,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceGray(),
      bitmapInfo: CGImageAlphaInfo.none.rawValue,
    ))
    context.setFillColor(CGColor(gray: dark ? 0.1 : 0.9, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 108, height: 30))
    context.setFillColor(CGColor(gray: dark ? 0.9 : 0.1, alpha: 1))
    context.fill(CGRect(x: 0, y: 28, width: 108, height: 2))
    for index in 0..<5 {
      context.fill(CGRect(x: 6 + index * 20, y: 6, width: 16, height: 18))
    }
    let image = try #require(context.makeImage())
    let grid = try #require(OCRReadingRecovery.GlyphGrid(image: image, count: 4))
    #expect(grid.count == 5)
    #expect(grid.column(from: image) != nil)
    #expect(OCRReadingRecovery.GlyphGrid(image: image, count: 5) == nil)
    #expect(OCRReadingRecovery.GlyphGrid(image: image, count: 0) == nil)
    context.fill(CGRect(x: 6, y: 6, width: 96, height: 18))
    let solid = try #require(context.makeImage())
    #expect(OCRReadingRecovery.GlyphGrid(image: solid, count: 4) == nil)
  }
}
