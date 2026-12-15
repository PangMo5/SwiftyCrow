// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import CoreGraphics
import Foundation
import Testing
@testable import SwiftyCrow

@Suite("Detailed interface rows")
struct OCRInterfaceRowsTests {

  // MARK: Internal

  @Test
  func `wrapping evidence protects a justified article but not isolated controls`() {
    let text = "walk to the sea"
    var row = line(text, x: 12, y: 35, width: 216)
    row.recognitionGroupID = 3
    row.continuesToNextLine = true
    let pieces = [("walk", 12, 42), ("to", 86, 18), ("the", 134, 28), ("sea", 192, 36)]
    row.styleRuns = pieces.map { token, x, width in
      let rect = box(x: x, y: 35, width: width)
      return .init(range: (text as NSString).range(of: token), box: rect, appearance: row.appearance, inkBox: rect)
    }
    var top = line("A trip to the beach", x: 12, y: 22, width: 216)
    var bottom = line("just before sunrise.", x: 12, y: 48, width: 216)
    top.recognitionGroupID = 3
    top.continuesToNextLine = true
    bottom.recognitionGroupID = 3
    func refine(_ input: [OCRResult.Line]) -> [String] {
      OCRVisualSpacing.refining(.init(lines: input), width: 240, height: 100) { x, y in
        guard (36...42).contains(y) else { return .white }
        return pieces.contains { x >= $0.1 && x < $0.1 + $0.2 } ? .black : .white
      }.lines.map(\.text)
    }
    #expect(refine([top, row, bottom]) == [top.text, text, bottom.text])
    row.continuesToNextLine = false
    #expect(refine([row]) == pieces.map { $0.0 })
  }

  @Test
  func `opposite values distinguish two property keys from wrapped text`() {
    var first = line("Region", x: 10, y: 30, width: 42)
    var second = line("Depth", x: 10, y: 42, width: 40)
    var north = line("North coast", x: 100, y: 30, width: 59)
    var depth = line("0.4 m", x: 125, y: 42, width: 34)
    first.appearance.fontWeight = .bold
    second.appearance.fontWeight = .bold
    first.recognitionGroupID = 5
    second.recognitionGroupID = 5
    north.appearance.fontWeight = .regular
    depth.appearance.fontWeight = .regular
    north.recognitionGroupID = 6
    depth.recognitionGroupID = 7
    func resolve() -> [Bool] {
      OCRInterfaceRows.resolve(.init(lines: [first, second, north, depth]), width: 240, height: 100) { _, _ in .white }
        .lines.prefix(2).map(\.preventsJoining)
    }
    #expect(resolve() == [true, true])
    depth.recognitionGroupID = 6
    #expect(resolve() == [false, false])
  }

  @Test
  func `a second occurrence with a genuinely different slope remains rotated`() {
    let title = line("Order", x: 14, y: 32, width: 60)
    var tilted = line("Order", x: 14, y: 65, width: 60)
    tilted.rotationRadians = 0.06
    func resolve(slope: CGFloat) -> CGFloat? {
      OCRInterfaceRows.resolve(.init(lines: [title, tilted]), width: 240, height: 100) { x, y in
        guard (15..<73).contains(x), x % 8 < 5 else { return .white }
        let offset = y > 50 ? 65 + CGFloat(x - 44) * slope : 32
        return (3...7).contains(CGFloat(y) - offset) ? .black : .white
      }.lines.last?.rotationRadians
    }
    #expect(resolve(slope: 0) == 0)
    #expect(resolve(slope: 0.06) == 0.06)
  }

  @Test(arguments: [CGFloat(-0.08), 0.05, 0.10])
  func `ink evidence distinguishes a tilted OCR envelope from a tilted word`(_ angle: CGFloat) {
    var source = line("Skew", x: 20, width: 95)
    source.rotationRadians = angle
    source.boundingBoxNormalized = CGRect(x: 0, y: 0, width: 1, height: 1)
    func evidence(actual: CGFloat) -> Bool {
      OCRGeometry.hasUprightInk(source, width: 116, height: 48) { x, y in
        guard (8...108).contains(x), x % 18 < 13 else { return .white }
        let local = CGFloat(y) - tan(actual) * CGFloat(x - 58)
        return (15...20).contains(local) || (27...31).contains(local) ? .black : .white
      }
    }
    #expect(evidence(actual: 0))
    #expect(!evidence(actual: angle))
  }

  @Test
  func `a filename needs measured spacing before repairing its extension`() {
    var name = line("report. pdf", x: 10, width: 86)
    name.styleRuns = [("report.", 10, 54), ("pdf", 66, 30)].map { text, x, width in
      let rect = box(x: x, width: width)
      return .init(range: (name.text as NSString).range(of: text), box: rect, appearance: name.appearance, inkBox: rect)
    }
    func resolve(_ row: OCRResult.Line) -> OCRResult.Line? {
      OCRInterfaceRows.resolve(.init(lines: [row]), width: 240, height: 100) { _, _ in .white }.lines.first
    }
    let joined = resolve(name)
    #expect(joined?.text == "report.pdf")
    #expect(joined?.styleRuns.last?.range == NSRange(location: 7, length: 3))
    #expect(joined?.preservesSource == true)
    name.styleRuns[1].inkBox = box(x: 78, width: 30)
    #expect(resolve(name)?.text == "report. pdf")
  }

  @Test
  func `short centered dialogue survives weight noise without joining adjacent panels`() {
    var top = line("I heard a", x: 84, y: 32, width: 72)
    var bottom = line("strange noise!", x: 74, y: 45, width: 92)
    top.recognitionGroupID = 1
    bottom.recognitionGroupID = 2
    top.appearance.fontWeight = .regular
    bottom.appearance.fontWeight = .bold
    top.appearance.foregroundConfidence = 0.8
    bottom.appearance.foregroundConfidence = 0.8
    top.horizontalInkScale = 0.086
    bottom.horizontalInkScale = 0.082
    top.surface = .init(box: .init(x: 0.2, y: 0.1, width: 0.6, height: 0.8), confidence: 0.85)
    bottom.surface = top.surface
    #expect(OCRResult(lines: [top, bottom]).coalescingParagraphFragments().lines.map(\.text) == ["I heard a strange noise!"])
    top.text = "Wait!"
    #expect(OCRResult(lines: [top, bottom]).coalescingParagraphFragments().lines.count == 2)
    top.text = "I heard a"
    bottom.surface = nil
    #expect(OCRResult(lines: [top, bottom]).coalescingParagraphFragments().lines.count == 2)
  }

  @Test(arguments: [true, false])
  func `a linked name needs a real neighboring badge before both are retained`(_ outlined: Bool) {
    var project = line("Harbor", x: 10, width: 48)
    project.styleRuns[0].appearance.foreground = blue
    let badge = line("Public", x: 76, width: 42)
    let body = line("Explore the coast", x: 10, y: 55, width: 124)
    let result = OCRInterfaceRows.resolve(.init(lines: [project, badge, body]), width: 240, height: 100) { x, y in
      guard (68...126).contains(x), (15...35).contains(y) else { return .white }
      if y == 15 || y == 35 || (outlined && (x == 68 || x == 126)) {
        return .black
      }
      return .white
    }
    #expect(result.lines.map(\.preservesSource) == [outlined, outlined, false])
    #expect(result.lines.map(\.text) == ["Harbor", "Public", "Explore the coast"])
  }

  @Test
  func `the marker and the caption use distinct ink for erasing and placing text`() throws {
    let text = line("Messages", x: 18, width: 76)
    let result = OCRInterfaceRows.resolve(.init(lines: [text]), width: 240, height: 100) { x, y in
      if (12..<22).contains(x), (20..<30).contains(y) {
        return blue
      }
      if (30..<90).contains(x), (20..<30).contains(y) {
        return .black
      }
      return .white
    }
    let value = try #require(result.lines.first)
    #expect(!value.preservesSource)
    #expect(value.boundingBoxNormalized.minX == 30 / CGFloat(240))
    #expect(value.styleRuns.first?.inkBox?.minX == value.boundingBoxNormalized.minX)
    let clip = try #require(value.replacementPatches.first?.clippingBox)
    #expect(clip.minX * 240 >= 22)
  }

  @Test
  func `a marked statistic protects its icons and count but a marked standalone label translates`() {
    let language = line("Crystal", x: 30, width: 49)
    let count = line("84", x: 108, width: 18)
    let setting = line("Privacy", x: 30, y: 60, width: 47)
    let result = OCRInterfaceRows.resolve(.init(lines: [language, count, setting]), width: 240, height: 100) { x, y in
      (16..<26).contains(x) && ((20..<30).contains(y) || (60..<70).contains(y)) ? blue : .white
    }
    #expect(result.lines.map(\.preservesSource) == [true, true, false])
  }

  @Test
  func `the axis shares type and a clipping band but isolated tilted text keeps its angle`() {
    var labels = ["One", "Two", "Three", "Four", "Five"].enumerated().map { offset, text in
      line(text, x: 10 + 40 * offset, width: 26)
    }
    labels[2].rotationRadians = 0.07
    labels[2].orientedBox = labels[2].boundingBoxNormalized
    labels[2].appearance.fontSizeScale = 0.05
    var word = line("Name", x: 10, y: 55, width: 36)
    word.rotationRadians = 0.07
    let result = OCRInterfaceRows.aligningTicks(.init(lines: labels + [word]), imageHeight: 100)
    let ticks = result.lines.prefix(5)
    #expect(ticks.allSatisfy { $0.rotationRadians == 0 && $0.orientedBox == nil && $0.preventsJoining })
    #expect(Set(ticks.map(\.appearance.fontSizeScale)).count == 1)
    #expect(ticks.allSatisfy { ($0.replacementPatches.first?.clippingBox?.maxY ?? 1) < 0.33 })
    #expect(result.lines.last == word)
  }

  @Test(arguments: ["@luna", "★ @luna", "W @luna"])
  func `a handle next to a quiet timestamp remains an independent original`(_ owner: String) throws {
    let value = owner + " Yesterday"
    let name = (value as NSString).range(of: "@luna")
    var row = line(value, x: 10, width: 162)
    row.styleRuns = OCRTextTokenization.ranges(in: value).map { range in
      let span = NSRange(range, in: value)
      let rect: CGRect =
        if span.location < name.location {
          box(x: 10, width: 10)
        } else if span.location < NSMaxRange(name) {
          box(x: 26, width: 44)
        } else {
          box(x: 74, width: 72)
        }
      var style = row.appearance
      if span.location >= NSMaxRange(name) {
        style.foreground = blue
      }
      return .init(range: span, box: rect, appearance: style, inkBox: rect)
    }
    let split = OCRVisualStructure.separatingStyleAccessories(.init(lines: [row]))
    let handle = try #require(split.lines.first { $0.text == "@luna" })
    #expect(handle.preservesSource)
    #expect(handle.styleRuns.allSatisfy { Range($0.range, in: handle.text) != nil })
    #expect(split.lines.filter { !$0.preservesSource }.map(\.text) == ["Yesterday"])
    #expect(split.lines.map(\.text).joined(separator: " ") == value)
  }

  @Test(arguments: ["v(t) = A sin(ωt + φ)", "E = mc²", "T(x) = a + bx"])
  func `standalone equations keep the source glyphs`(_ equation: String) {
    #expect(OCRTextSemantics.isDisplayedEquation(equation))
    #expect(OCRTextSemantics.isIdentifier(equation))
  }

  @Test(arguments: ["We use x = 3 in our example.", "A = a new result in 2026", "Who is @mina?", "@mina thanks"])
  func `a reference inside a sentence does not protect all of the prose`(_ text: String) {
    #expect(!OCRTextSemantics.isDisplayedEquation(text))
    #expect(!OCRTextSemantics.isIdentifier(text))
  }

  @Test
  func `cosmetic spacing does not replace original typography`() {
    let source = OverlayLine.Source(recognized: line("City Herald", x: 10, width: 120), language: .init(identifier: "en"))
    var value = OverlayLine(id: UUID(), source: source)
    value.showTranslation("City  Herald", language: .init(identifier: "ko"))
    #expect(!value.shouldReplaceSourcePixels)
    value.showTranslation("도시 소식", language: .init(identifier: "ko"))
    #expect(value.shouldReplaceSourcePixels)
  }

  // MARK: Private

  private let blue = OverlayColor(red: 0.1, green: 0.4, blue: 0.85, alpha: 1)

  private func box(x: Int, y: Int = 20, width: Int) -> CGRect {
    CGRect(x: CGFloat(x) / 240, y: CGFloat(y) / 100, width: CGFloat(width) / 240, height: 0.1)
  }

  private func line(_ text: String, x: Int, y: Int = 20, width: Int) -> OCRResult.Line {
    let bounds = box(x: x, y: y, width: width)
    let style = OverlaySourceAppearance(background: .white, foreground: .black, confidence: 1, fontSizeScale: 0.11)
    return .init(
      boundingBoxNormalized: bounds,
      text: text,
      imageAspectRatio: 2.4,
      appearance: style,
      replacementPatches: [.init(box: bounds, appearance: style)],
      styleRuns: [.init(
        range: NSRange(text.startIndex..<text.endIndex, in: text),
        box: bounds,
        appearance: style,
        inkBox: bounds,
      )],
    )
  }

}
