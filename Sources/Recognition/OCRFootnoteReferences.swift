// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import CoreGraphics
import Foundation

/// Vision sometimes folds a raised numeral into a word as an apostrophe,
/// or omits it entirely. A separately observed small numbered note supplies
/// both the candidate digit and a sample of its actual printed shape.
enum OCRFootnoteReferences {

  // MARK: Internal

  typealias Line = OCRResult.Line

  static func separating(in result: OCRResult, image: CGImage) -> OCRResult {
    let scale = CGAffineTransform(scaleX: CGFloat(image.width), y: CGFloat(image.height))
    let notes = result.lines.compactMap { line -> Note? in
      guard
        !line.isVerticalBlock,
        !line.preservesSource,
        line.tableCell == nil,
        let first = line.text.first,
        first.isASCII,
        let digit = first.wholeNumberValue,
        line.text.dropFirst().hasPrefix(". "),
        line.text.count >= 10,
        let run = line.styleRuns.first,
        let ink = run.inkBox,
        run.range.location == 0,
        let mark = Mark(
          image: image,
          rect: ink.applying(scale).insetBy(dx: -2, dy: -2),
          appearance: run.appearance,
          first: true,
        )
      else { return nil }
      return Note(digit: digit, mark: mark, line: line)
    }
    guard !notes.isEmpty else { return result }
    var output = result
    for i in result.lines.indices {
      let original = result.lines[i]
      guard
        !original.isVerticalBlock,
        !original.preservesSource,
        original.rowCount == 1,
        original.tableCell == nil,
        original.rotationRadians == 0,
        original.styleRuns.count >= 3,
        original.appearance.fontSizeScale > 0
      else { continue }
      let references = notes.filter { note in
        note.line.recognitionContextID == original.recognitionContextID
          && note.line.boundingBoxNormalized.minY > original.boundingBoxNormalized.maxY
          && note.line.appearance.fontSizeScale > 0
          && note.line.appearance.fontSizeScale < original.appearance.fontSizeScale * 0.9
      }
      guard !references.isEmpty else { continue }
      var line = original
      for run in original.styleRuns.reversed() {
        guard
          let range = Range(run.range, in: original.text),
          let ink = run.inkBox,
          run.range.length >= 3,
          original.text[range].allSatisfy(\.isLetter),
          run.sourceFragment == nil,
          range.upperBound < original.text.endIndex
        else { continue }
        let suffix = original.text[range.upperBound...]
        let alias = suffix.first.map { "'’".contains($0) } == true
        let offset = NSMaxRange(run.range)
        guard
          suffix.dropFirst(alias ? 1 : 0).first?.isWhitespace == true,
          !alias || original.styleRuns.contains(where: { $0.range == NSRange(location: offset, length: 1) })
        else { continue }
        let box = ink.applying(scale)
        let search = CGRect(x: box.maxX - box.height * 0.7, y: box.minY - 2, width: box.height * 0.7 + 2, height: box.height + 4)
        guard
          let mark = Mark(image: image, rect: search, appearance: run.appearance, first: false),
          mark.rect.maxY < box.maxY - box.height * 0.25,
          (0.35...0.72).contains(mark.rect.height / box.height)
        else { continue }
        let digits = Set(references.filter { mark.matches($0.mark) }.map(\.digit))
        guard digits.count == 1, let digit = digits.first else { continue }
        let marker = String(Array("⁰¹²³⁴⁵⁶⁷⁸⁹")[digit])
        let edit = NSRange(location: offset, length: alias ? 1 : 0)
        line.text = (line.text as NSString).replacingCharacters(in: edit, with: marker)
        if alias {
          line.styleRuns.removeAll { $0.range == edit }
        } else {
          for j in line.styleRuns.indices where line.styleRuns[j].range.location >= offset {
            line.styleRuns[j].range.location += 1
          }
        }
        let measured = mark.rect.applying(scale.inverted())
        line.styleRuns.append(.init(
          range: NSRange(location: offset, length: 1),
          box: measured,
          appearance: run.appearance,
          inkBox: measured,
        ))
        line.styleRuns.sort { $0.range.location < $1.range.location }
        line.spacingAnchors = []
      }
      output.lines[i] = line
    }
    return output
  }

  // MARK: Private

  private struct Note {
    let digit: Int
    let mark: Mark
    let line: Line
  }

  /// Extract only the first or last contiguous glyph, excluding the period
  /// after the note number and the body characters before its reference.
  private struct Mark {

    // MARK: Lifecycle

    init?(image: CGImage, rect: CGRect, appearance: OverlaySourceAppearance, first: Bool) {
      let bounds = rect.integral.intersection(CGRect(x: 0, y: 0, width: image.width, height: image.height))
      let bg = appearance.background
      let contrast = appearance.foreground.distance(to: bg)
      guard
        (3...160).contains(bounds.width),
        (6...180).contains(bounds.height),
        contrast > 0.3,
        let crop = image.cropping(to: bounds),
        let context = CGContext(
          data: nil,
          width: crop.width,
          height: crop.height,
          bitsPerComponent: 8,
          bytesPerRow: crop.width * 4,
          space: CGColorSpace(name: CGColorSpace.sRGB)!,
          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
        ),
        let bytes = context.data?.assumingMemoryBound(to: UInt8.self)
      else { return nil }
      let w = crop.width
      let h = crop.height
      context.draw(crop, in: CGRect(x: 0, y: 0, width: w, height: h))
      defer { withExtendedLifetime(context) { } }
      func ink(_ x: Int, _ y: Int) -> CGFloat {
        let p = 4 * (y * w + x)
        let color = OverlayColor(
          red: CGFloat(bytes[p]) / 255,
          green: CGFloat(bytes[p + 1]) / 255,
          blue: CGFloat(bytes[p + 2]) / 255,
          alpha: 1,
        )
        return min(1, color.distance(to: bg) / contrast)
      }
      let columns = (0..<w).map { x in (0..<h).contains { ink(x, $0) > 0.40 } }
      guard let end = first ? columns.firstIndex(of: true) : columns.lastIndex(of: true) else { return nil }
      var left = end
      var right = end
      while left > 0, columns[left - 1] { left -= 1 }
      while right + 1 < w, columns[right + 1] { right += 1 }
      var top = h
      var bottom = 0
      for y in 0..<h where (left...right).contains(where: { ink($0, y) > 0.4 }) {
        top = min(y, top)
        bottom = y
      }
      guard right - left >= 2, bottom - top >= 5 else { return nil }
      let nx = right - left + 1
      let ny = bottom - top + 1
      self.rect = CGRect(x: bounds.minX + CGFloat(left), y: bounds.minY + CGFloat(top), width: CGFloat(nx), height: CGFloat(ny))
      var pixels = [CGFloat]()
      for y in 0..<12 {
        for x in 0..<8 { pixels.append(ink(left + (2 * x + 1) * nx / 16, top + (2 * y + 1) * ny / 24)) }
      }
      samples = pixels
    }

    // MARK: Internal

    let rect: CGRect
    let samples: [CGFloat]

    func matches(_ other: Self) -> Bool {
      guard
        (0.7...1.45).contains(rect.height / other.rect.height),
        (0.75...1.33).contains(rect.width * other.rect.height / (rect.height * other.rect.width))
      else { return false }
      let difference = zip(samples, other.samples).reduce(CGFloat.zero) { $0 + abs($1.0 - $1.1) }
      return difference / CGFloat(samples.count) < 0.2
    }

  }

}
