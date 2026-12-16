// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import CoreGraphics
import Foundation

/// Reconsider only rows where the actual glyph pitch or script conflicts
/// with the transcription. Never replace a paragraph with a crop's geometry.
enum OCRReadingRecovery {

  // MARK: Internal

  struct GlyphGrid {

    // MARK: Lifecycle

    init?(image: CGImage, count: Int, verifySpelling: Bool = false) {
      let width = image.width
      let height = image.height
      guard
        (3...28).contains(count),
        width >= (count + 1) * 8,
        height >= 10,
        width <= 1800,
        height <= 160,
        let context = CGContext(
          data: nil,
          width: width,
          height: height,
          bitsPerComponent: 8,
          bytesPerRow: width,
          space: CGColorSpaceCreateDeviceGray(),
          bitmapInfo: CGImageAlphaInfo.none.rawValue,
        )
      else { return nil }
      context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
      guard let data = context.data?.assumingMemoryBound(to: UInt8.self) else { return nil }
      defer { withExtendedLifetime(context) { }}
      let sides = (0..<height).flatMap { y in [Int(data[width * y]), Int(data[width * y + width - 1])] }
      let edge = sides.sorted()
      let background = edge[edge.count / 2]
      var columns = [Int](repeating: 0, count: width)
      var rows = [Int](repeating: 0, count: height)
      // Exclude a nearby rule or image at the edge of the crop. A line
      // of text must occupy the center, bounded by clear rows.
      var startRow = height / 2
      var endRow = height / 2
      func hasInk(_ y: Int) -> Bool {
        (0..<width).contains { abs(Int(data[y * width + $0]) - background) > 75 }
      }
      while startRow > 0, hasInk(startRow - 1) { startRow -= 1 }
      while endRow < height - 1, hasInk(endRow + 1) { endRow += 1 }
      for y in startRow...endRow {
        for x in 0..<width where abs(Int(data[y * width + x]) - background) > 75 {
          columns[x] += 1
          rows[y] += 1
        }
      }
      guard
        let left = columns.firstIndex(where: { $0 > 1 }),
        let right = columns.lastIndex(where: { $0 > 1 }),
        let top = rows.firstIndex(where: { $0 > 1 }),
        let bottom = rows.lastIndex(where: { $0 > 1 })
      else { return nil }
      let inkWidth = right - left + 1
      let inkHeight = bottom - top + 1
      guard inkHeight >= 10, verifySpelling || CGFloat(inkWidth) / CGFloat(count * inkHeight) > 1.08 else { return nil }
      func seams(_ cells: Int) -> CGFloat {
        let step = CGFloat(inkWidth) / (CGFloat(cells) - 0.1)
        guard step >= CGFloat(inkHeight) * 0.85, step <= CGFloat(inkHeight) * 1.4 else { return 0 }
        let radius = max(2, Int((step * 0.07).rounded()))
        var clear = 0
        for k in 1..<cells {
          let x = left + Int((step * (CGFloat(k) - 0.05)).rounded())
          if columns[max(0, x - radius)...min(width - 1, x + radius)].contains(where: { $0 <= 1 }) {
            clear += 1
          }
        }
        return CGFloat(clear) / CGFloat(cells - 1)
      }
      let original = seams(count)
      let scores = [count + 1, count + 2].map { (count: $0, score: seams($0)) }
      let best: Int
      if let match = scores.max(by: { $0.score < $1.score }), match.score >= 0.8, match.score > original + 0.3 {
        best = match.count
      } else if verifySpelling, original >= 0.9, scores.allSatisfy({ $0.score < original - 0.3 }) {
        best = count
      } else {
        return nil
      }
      // A full-width space is a gap, not a missing ideograph.
      for cell in 0..<best {
        let start = left + inkWidth * cell / best
        let end = left + inkWidth * (cell + 1) / best
        guard columns[start..<end].contains(where: { $0 > 1 }) else { return nil }
      }
      let pad = floor(CGFloat(inkWidth) / CGFloat(best) * 0.045)
      self.count = best
      bounds = CGRect(x: left, y: top, width: inkWidth, height: inkHeight).insetBy(dx: -pad, dy: -pad)
        .intersection(CGRect(x: 0, y: 0, width: width, height: height))
      gray = CGFloat(background) / 255
    }

    // MARK: Internal

    let count: Int
    let bounds: CGRect

    func column(from image: CGImage, separateCells: Bool = true) -> CGImage? {
      let padding = separateCells ? 20 : 6
      let stride = 50 + 2 * padding
      // Keep the verification sheet within the normal recognition budget.
      guard count <= 20, let canvas = CGContext(
        data: nil,
        width: stride,
        height: stride * count,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
      ) else { return nil }
      canvas.setFillColor(CGColor(gray: gray, alpha: 1))
      canvas.fill(CGRect(x: 0, y: 0, width: canvas.width, height: canvas.height))
      let pitch = bounds.width / CGFloat(count)
      for index in 0..<count {
        let x = (pitch * CGFloat(index)).rounded()
        let end = (pitch * CGFloat(index + 1)).rounded()
        guard let glyph = image.cropping(to: CGRect(x: bounds.minX + x, y: bounds.minY, width: end - x, height: bounds.height))
        else { return nil }
        canvas.draw(glyph, in: CGRect(x: padding, y: (count - index - 1) * stride + padding, width: 50, height: 50))
      }
      return canvas.makeImage()
    }

    // MARK: Private

    private let gray: CGFloat

  }

  static func recover(_ lines: [OCRResult.Line], image: CGImage, language: Language) async throws -> [OCRResult.Line] {
    let scale = CGAffineTransform(scaleX: CGFloat(image.width), y: CGFloat(image.height))
    let canvas = CGRect(x: 0, y: 0, width: image.width, height: image.height)
    var result = lines
    var budget = 6
    var chinese: Language?
    for index in lines.indices {
      guard budget > 0 else { break }
      try Task.checkCancellation()
      let line = lines[index]
      guard
        !line.isVerticalBlock,
        !line.preservesSource,
        line.rowCount == 1,
        abs(line.rotationRadians) < 0.025,
        (3...120).contains(line.text.count)
      else { continue }
      let bounds = line.boundingBoxNormalized.applying(scale)
      let crop = bounds.insetBy(dx: -4, dy: -4).integral.intersection(canvas)
      guard !crop.isEmpty, crop.width <= 1800, crop.height <= 160 else { continue }
      let languageCode = language.isAuto ? line.recognitionLanguages.first : language.code
      let replacement: String?
      if
        languageCode?.hasPrefix("zh") == true,
        (3...28).contains(line.text.count),
        line.text.first.map(isHan) == true,
        line.text.allSatisfy({ isHan($0) || "。，、！？；：".contains($0) }),
        let measurement = measurement(of: line, image: image, crop: crop)
      {
        let (cut, grid, suffix) = measurement
        let expected = grid.count + suffix.count
        let verifiesSpelling = expected == line.text.count
        if chinese == nil {
          let detected = language.isAuto
            ? LanguageDetectionClient.liveValue.detect(lines.map(\.text).joined(separator: "\n"), 0.6)
            : language
          chinese = detected?.code.hasPrefix("zh") == true ? detected : .auto
        }
        let hint = chinese ?? .auto
        budget -= 1
        let fresh = try await VisionTextRecognizer.additionalText(
          in: image,
          language: hint,
          crop: crop,
          minimumGlyphHeight: bounds.height,
          preferredScale: grid.count > 10 || grid.bounds.height < 24 ? 2 : 3,
          usesLanguageCorrection: false,
        )
        let horizontal = fresh.count == 1 ? fresh.first?.text : nil
        if let horizontal, isComplete(horizontal, extending: line.text, count: expected) {
          replacement = horizontal
        } else if verifiesSpelling, horizontal?.count != expected - 1 {
          continue
        } else if budget > 0, let column = grid.column(from: cut, separateCells: !verifiesSpelling) {
          try Task.checkCancellation()
          // Separate the measured cells to remove language-model pressure to
          // elide short linking words without changing the glyph shapes.
          budget -= 1
          let fresh = try await VisionTextRecognizer.additionalText(
            in: column,
            language: hint,
            crop: CGRect(x: 0, y: 0, width: column.width, height: column.height),
            minimumGlyphHeight: 50,
            usesLanguageCorrection: false,
          )
          guard fresh.count == 1, let value = fresh.first else { continue }
          let text = value.text.filter { !$0.isWhitespace } + suffix
          if verifiesSpelling {
            // The full row and the isolated cells must agree everywhere
            // except one glyph, omitted by the independent horizontal crop.
            guard
              let horizontal,
              value.recognitionConfidence >= 0.9,
              confirmsSubstitution(text, original: line.text, withoutGlyph: horizontal)
            else { continue }
            replacement = text
          } else {
            replacement = isComplete(text, extending: line.text, count: expected) ? text : nil
          }
        } else {
          continue
        }
      } else if languageCode?.hasPrefix("en") == true, needsLatinReread(line) {
        budget -= 1
        let fresh = try await VisionTextRecognizer.additionalText(
          in: image,
          language: .init(code: "en"),
          crop: crop,
          minimumGlyphHeight: bounds.height,
          preferredScale: 2,
          usesLanguageCorrection: false,
        )
        guard
          fresh.count == 1,
          let value = fresh.first,
          value.recognitionConfidence > line.recognitionConfidence,
          acceptsLatin(value.text, original: line.text)
        else { continue }
        replacement = value.text
      } else {
        continue
      }
      if let replacement {
        result[index].text = replacement
        result[index].spacingAnchors = []
        result[index].styleRuns = alignedRuns(line, replacement: replacement)
      }
    }
    return result
  }

  static func isComplete(_ candidate: String, extending original: String, count: Int) -> Bool {
    guard candidate.count == count, (1...2).contains(count - original.count) else { return false }
    return retains(original[...], in: candidate[...], allowing: isHan)
  }

  static func confirmsSubstitution(_ candidate: String, original: String, withoutGlyph: String) -> Bool {
    guard candidate.count == original.count, withoutGlyph.count == original.count - 1 else { return false }
    var unchanged = ""
    for (first, second) in zip(original, candidate) {
      if first == second {
        unchanged.append(first)
      } else if !isHan(first) || !isHan(second) {
        return false
      }
    }
    return unchanged == withoutGlyph
  }

  static func acceptsLatin(_ candidate: String, original: String) -> Bool {
    let words = original.split(separator: " ", omittingEmptySubsequences: false)
    let other = candidate.split(separator: " ", omittingEmptySubsequences: false)
    guard words.count == other.count else { return false }
    let changed = zip(words, other).filter { $0 != $1 }
    guard changed.count == 1, let (before, after) = changed.first else { return false }
    if before.allSatisfy({ $0.isASCII && $0.isUppercase }) {
      return (2...6).contains(before.count) && after.count == before.count + 1
        && retains(before, in: after, allowing: { $0.isASCII && $0.isUppercase })
    }
    // A weak Cyrillic lookalike in an otherwise Latin line must agree at
    // every glyph. Preserve real quotations and mixed-language text.
    return before.count == after.count && before.contains(where: { !$0.isASCII }) &&
      after.allSatisfy { $0.isASCII && $0.isLetter } && zip(before, after).allSatisfy { $0 == $1 || lookalikes[$0] == $1 }
  }

  // MARK: Private

  private static let lookalikes = Dictionary(uniqueKeysWithValues: zip("АВЕКМНОРСТХаеорсхуі", "ABEKMHOPCTXaeopcxyi"))

  /// A trailing full-width stop often owns only a few pixels. Measure the
  /// complete characters before it, keeping the original stop in the reading.
  private static func measurement(of line: OCRResult.Line, image: CGImage, crop: CGRect) -> (CGImage, GlyphGrid, String)? {
    var area = crop
    var suffix = ""
    if let last = line.text.last, !isHan(last) {
      guard
        let punctuation = line.styleRuns.last,
        punctuation.range.length == 1,
        NSMaxRange(punctuation.range) == line.text.utf16.count
      else { return nil }
      let end = punctuation.box.minX * CGFloat(image.width)
      guard end > crop.minX, end < crop.maxX else { return nil }
      area.size.width = end - crop.minX
      suffix = String(last)
    }
    let count = line.text.count - suffix.count
    let verify = suffix.isEmpty && count <= 10 && line.recognitionConfidence < 0.72 && line.text.allSatisfy(isHan)
    guard
      let slice = image.cropping(to: area),
      let grid = GlyphGrid(image: slice, count: count, verifySpelling: verify)
    else { return nil }
    return (slice, grid, suffix)
  }

  private static func retains(_ original: Substring, in candidate: Substring, allowing insertion: (Character) -> Bool) -> Bool {
    var remaining = original
    for character in candidate {
      if remaining.first == character {
        remaining = remaining.dropFirst()
      } else if !insertion(character) {
        return false
      }
    }
    return remaining.isEmpty
  }

  private static func needsLatinReread(_ line: OCRResult.Line) -> Bool {
    guard
      line.recognitionConfidence < 0.72,
      line.text.split(separator: " ", maxSplits: 2).count >= 3,
      !OCRTextSemantics.isCode(line.text)
    else { return false }
    if
      line.recognitionConfidence < 0.55,
      line.text.contains(where: { $0.isASCII && $0.isLetter }),
      line.text.unicodeScalars.contains(where: { (0x0400...0x04ff).contains($0.value) })
    {
      return true
    }
    return line.styleRuns.contains { run in
      guard
        (2...6).contains(run.range.length),
        let range = Range(run.range, in: line.text),
        run.box.width * line.imageAspectRatio > run.box.height * CGFloat(run.range.length) * 0.88
      else { return false }
      return line.text[range].allSatisfy { $0.isASCII && $0.isUppercase }
    }
  }

  private static func alignedRuns(_ line: OCRResult.Line, replacement: String) -> [OverlaySourceStyleRun] {
    let before = OCRTextTokenization.ranges(in: line.text).map { NSRange($0, in: line.text) }
    let after = OCRTextTokenization.ranges(in: replacement).map { NSRange($0, in: replacement) }
    guard before.count == after.count else { return [] }
    let ranges = Dictionary(uniqueKeysWithValues: zip(before, after))
    return line.styleRuns.compactMap { run in
      guard let corrected = ranges[run.range] else { return nil }
      var run = run
      run.range = corrected
      return run
    }
  }

  private static func isHan(_ character: Character) -> Bool {
    character.unicodeScalars.contains { (0x3400...0x9fff).contains($0.value) || (0x20000...0x2faff).contains($0.value) }
  }

}
