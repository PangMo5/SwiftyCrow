// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import Foundation

// MARK: - OCRInterfaceRows

/// Resolve compact controls after ink sampling but before any paragraph
/// composition. Vision can give a pictogram and its neighbor the same word
/// box, or split a single metadata row into several observations.
enum OCRInterfaceRows {

  // MARK: Internal

  typealias Line = OCRResult.Line

  static func resolve(
    _ input: OCRResult,
    width: Int,
    height: Int,
    sample: (Int, Int) -> OverlayColor?,
  ) -> OCRResult {
    guard width > 0, height > 0 else { return input }
    let scale = CGAffineTransform(scaleX: CGFloat(width), y: CGFloat(height))
    let canvas = CGRect(x: 0, y: 0, width: width, height: height)
    var lines = input.lines
    let compact = lines.indices.filter { index in
      let line = lines[index]
      return !line.isVerticalBlock && !line.isReconstructedTextRegion && line.rowCount == 1
        && abs(line.rotationRadians) < 0.15 && !line.text.isEmpty && line.text.count <= 64
        && !line.styleRuns.contains { $0.sourceFragment != nil }
    }
    let boxes = lines.map { $0.boundingBoxNormalized.applying(scale) }
    let labelIndices = compact.filter { lines[$0].text.contains(where: \.isLetter) }
    for field in pairedFieldLabels(in: lines, candidates: compact, boxes: boxes) {
      lines[field].preventsJoining = true
    }
    var legends = [Int: CGRect]()
    var markedLabels = [Int: String]()
    let equations = compact.filter { OCRTextSemantics.isDisplayedEquation(lines[$0].text) }
    for index in labelIndices {
      let line = lines[index]
      let box = boxes[index]
      guard !box.isEmpty, box.height >= 4, box.height < 128 else { continue }
      // A descender can tilt just one occurrence of an otherwise identical
      // short UI label. Require matching measured pixels, not spelling alone.
      if
        (0.025...0.1).contains(abs(line.rotationRadians)),
        !line.preservesSource,
        line.styleRuns.count == 1,
        let ink = line.styleRuns.first?.inkBox,
        labelIndices.contains(where: { peer in
          let copy = input.lines[peer]
          guard
            copy.rotationRadians == 0,
            copy.text == line.text,
            !copy.preservesSource,
            copy.recognitionContextID == line.recognitionContextID,
            copy.styleRuns.count == 1,
            let other = copy.styleRuns.first?.inkBox,
            copy.appearance.foreground.distance(to: line.appearance.foreground) < 0.08,
            copy.appearance.background.distance(to: line.appearance.background) < 0.06
          else { return false }
          return hasMatchingBaseline(
            ink.applying(scale),
            other.applying(scale),
            canvas: canvas,
            background: line.appearance.background,
            sample: sample,
          )
        })
      {
        lines[index].rotationRadians = 0
        lines[index].orientedBox = nil
      }
      if
        !equations.isEmpty,
        line.text.range(of: #"^\([\p{N}IlıOo.]+\)$"#, options: .regularExpression) != nil,
        equations.contains(where: { boxes[$0].maxX < box.minX && abs(boxes[$0].midY - box.midY) < box.height * 0.5 })
      {
        lines[index].retainPixels()
        continue
      }
      if let name = joinedFileName(line, scale: scale) {
        lines[index] = name
        continue
      }
      let words = line.text.split(whereSeparator: \.isWhitespace)
      guard words.count <= 8 else { continue }
      // A small outlined status after a single colored identifier belongs
      // to the identifier. Preserve both, including their exact boundary.
      let path = (line.text.contains("/") || line.text.contains(".")) && OCRVisualStructure.isPath(line.text)
      if let title = path ? line.styleRuns.last : linkedTitle(in: line) {
        let ink = (path ? line.boundingBoxNormalized : (title.inkBox ?? title.box)).applying(scale)
        for other in labelIndices {
          let status = lines[other]
          guard
            status.recognitionContextID == line.recognitionContextID,
            abs(boxes[other].midY - ink.midY) < box.height * 0.6,
            boxes[other].maxX > ink.maxX,
            boxes[other].minX - ink.maxX < box.height * 2,
            let suffix = status.styleRuns.last,
            let measured = suffix.inkBox,
            path || suffix.appearance.foreground.distance(to: title.appearance.foreground) > 0.18,
            let range = Range(suffix.range, in: status.text),
            status.text[range].allSatisfy(\.isLetter),
            (2...18).contains(suffix.range.length)
          else { continue }
          let badge = measured.applying(scale)
          let gap = badge.minX - ink.maxX
          guard
            gap > 0,
            gap < ink.height * 2,
            badge.height < ink.height * 1.5,
            abs(badge.midY - ink.midY) < ink.height * 0.5,
            outlined(badge, background: suffix.appearance.background, canvas: canvas, sample: sample)
          else { continue }
          lines[index].retainPixels()
          lines[other].retainPixels()
          break
        }
      }
      guard !lines[index].preservesSource else { continue }
      let swatches = markers(near: box, canvas: canvas, sample: sample)
      if let strip = legend(swatches, near: box), words.count > 1 {
        legends[index] = strip.applying(scale.inverted())
        continue
      }
      if let marker = swatches.first(where: { $0.midX < box.minX + box.height && $0.maxX > box.minX - box.height }) {
        excludeMarker(marker, from: &lines[index], scale: scale, canvas: canvas, sample: sample)
      }
      let proseWords = words.filter { $0.count(where: \.isLetter) >= 2 }
      guard
        proseWords.count == 1,
        let word = proseWords.first,
        word.count <= 24,
        let dot = swatches.first(where: { abs($0.midX - box.minX) <= box.height * 1.8 })
      else { continue }
      markedLabels[index] = String(word)
      // Numeric values with neighboring icons are measurements, including
      // when Vision reports the dot as a letter or punctuation.
      let neighbors = compact.filter { other in
        let candidate = boxes[other]
        return abs(candidate.midY - box.midY) <= min(box.height, candidate.height) * 0.55
          && candidate.minX >= dot.minX - box.height * 0.5
          && candidate.minX - box.maxX <= box.height * 5
          && line.recognitionContextID == lines[other].recognitionContextID
          && (other == index
            ? line.text[word.endIndex...].contains(where: \.isNumber)
            : lines[other].text.contains(where: \.isNumber) && lines[other].text.count(where: \.isLetter) <= 2)
      }
      if !neighbors.isEmpty {
        lines[index].retainPixels()
        for other in neighbors { lines[other].retainPixels() }
      }
    }
    // A crop may miss a small count altogether. An identical marked label
    // in the same column can still prove the role of that repeated row.
    let confirmed = markedLabels.filter { lines[$0.key].preservesSource }
    for (index, label) in markedLabels where !lines[index].preservesSource {
      if confirmed.contains(where: { other, text in
        label == text && lines[index].recognitionContextID == lines[other].recognitionContextID
          && abs(boxes[other].minX - boxes[index].minX) < boxes[index].height
      }) {
        lines[index].retainPixels()
      }
    }
    let resolved = lines.indices.flatMap { index -> [Line] in
      guard let strip = legends[index] else { return [lines[index]] }
      return separatingLegend(strip, in: lines[index])
    }
    return OCRResult(lines: resolved)
  }

  /// Axis ticks form a regular baseline even when Vision tilts a single
  /// three-letter label or extends its mask into the first row of a plot.
  static func aligningTicks(_ result: OCRResult, imageHeight: Int) -> OCRResult {
    guard imageHeight > 0 else { return result }
    let lines = result.lines
    let indices = lines.indices.filter {
      let line = lines[$0]
      return !line.isVerticalBlock && line.rowCount == 1 && !line.preservesSource
        && line.tableCell == nil && abs(line.rotationRadians) < 0.15
        && (2...6).contains(line.text.count) && line.text.allSatisfy(\.isLetter)
        && line.styleRuns.count == 1 && line.styleRuns[0].inkBox != nil
    }
    guard indices.count >= 5 else { return result }
    var output = result
    var consumed = Set<Int>()
    for index in indices where !consumed.contains(index) {
      let base = lines[index]
      let ink = base.styleRuns[0].inkBox!
      let peers = indices.filter { other in
        let candidate = lines[other].styleRuns[0].inkBox!
        return !consumed.contains(other) && lines[other].recognitionContextID == base.recognitionContextID
          && abs(ink.midY - candidate.midY) <= ink.height * 0.33
          && min(ink.height, candidate.height) > max(ink.height, candidate.height) * 0.65
          && lines[other].appearance.foreground.distance(to: base.appearance.foreground) < 0.16
      }.sorted { lines[$0].boundingBoxNormalized.midX < lines[$1].boundingBoxNormalized.midX }
      guard peers.count >= 5, peers.count(where: { lines[$0].rotationRadians == 0 }) > peers.count / 2 else { continue }
      let centers = peers.map { lines[$0].boundingBoxNormalized.midX }
      let advances = zip(centers, centers.dropFirst()).map { $1 - $0 }.sorted()
      let pitch = advances[advances.count / 2]
      guard
        pitch * base.imageAspectRatio >= ink.height * 2.3,
        advances.count(where: { abs($0 - pitch) < pitch * 0.4 }) >= advances.count - 1
      else { continue }
      let measured = peers.map { lines[$0].appearance.fontSizeScale }.sorted()[peers.count / 2]
      let available = peers.map { lines[$0].boundingBoxNormalized.height }.sorted()
      let size = min(measured, available[peers.count / 5])
      let weight = peers.map { lines[$0].appearance.fontWeight }.sorted { $0.rawValue < $1.rawValue }[peers.count / 2]
      let top = peers.lazy.map { lines[$0].styleRuns[0].inkBox!.minY }.min()!
      let bottom = peers.lazy.map { lines[$0].styleRuns[0].inkBox!.maxY }.max()!
      let padding = max(1 / CGFloat(imageHeight), ink.height * 0.1)
      let band = CGRect(x: 0, y: top - padding, width: 1, height: bottom - top + 2 * padding)
      for peer in peers {
        var line = lines[peer]
        line.rotationRadians = 0
        line.orientedBox = nil
        line.preventsJoining = true
        line.alignment = .leading
        if size > 0 {
          line.appearance.fontSizeScale = size
        }
        line.appearance.fontWeight = weight
        line.styleRuns[0].appearance = line.appearance
        for i in line.replacementPatches.indices {
          let existing = line.replacementPatches[i].clippingBox ?? band
          let clip = existing.intersection(band)
          if !clip.isEmpty {
            line.replacementPatches[i].clippingBox = clip
          }
        }
        output.lines[peer] = line
      }
      consumed.formUnion(peers)
    }
    return output
  }

  // MARK: Private

  /// Compact property panels may have no table metadata. A pair of bold
  /// keys can share one native paragraph, while their right-aligned values
  /// occupy separate rows. Require both columns before splitting the keys.
  private static func pairedFieldLabels(in lines: [Line], candidates: [Int], boxes: [CGRect]) -> Set<Int> {
    var pairs = [(key: Int, value: Int)]()
    for key in candidates {
      let label = lines[key]
      guard
        label.tableCell == nil,
        !label.preservesSource,
        label.recognitionGroupID != nil,
        label.appearance.fontWeight.rawValue >= OverlayFontWeight.semibold.rawValue,
        label.text.count <= 24,
        label.text.allSatisfy(\.isLetter)
      else { continue }
      let box = boxes[key]
      let matches = candidates.filter { index in
        let value = lines[index]
        let other = boxes[index]
        let gap = other.minX - box.maxX
        return value.recognitionContextID == label.recognitionContextID && value.recognitionGroupID != nil
          && value.recognitionGroupID != label.recognitionGroupID && value.tableCell == nil
          && value.appearance.fontWeight.rawValue < label.appearance.fontWeight.rawValue
          && abs(other.midY - box.midY) < min(box.height, other.height) * 0.4
          && gap > box.height && gap < box.height * 10 && other.width < box.height * 10
      }
      if matches.count == 1, let value = matches.first {
        pairs.append((key, value))
      }
    }
    var keys = Set<Int>()
    for pair in pairs {
      let box = boxes[pair.key]
      for peer in pairs where peer.key != pair.key {
        let other = boxes[peer.key]
        let pitch = abs(box.midY - other.midY)
        guard
          lines[peer.key].recognitionGroupID == lines[pair.key].recognitionGroupID,
          lines[peer.key].recognitionContextID == lines[pair.key].recognitionContextID,
          lines[peer.value].recognitionGroupID != lines[pair.value].recognitionGroupID,
          pitch > box.height * 0.7,
          pitch < box.height * 2.2,
          abs(box.minX - other.minX) < box.height * 0.4,
          abs(boxes[peer.value].maxX - boxes[pair.value].maxX) < box.height * 0.4
        else { continue }
        keys.insert(pair.key)
        keys.insert(peer.key)
      }
    }
    return keys
  }

  /// Compare the inclination of the same word's ink, independent of a
  /// fractional-pixel translation introduced by resampling. Equal text and
  /// dimensions alone would also match a genuinely tilted copy.
  private static func hasMatchingBaseline(
    _ first: CGRect,
    _ other: CGRect,
    canvas: CGRect,
    background: OverlayColor,
    sample: (Int, Int) -> OverlayColor?,
  ) -> Bool {
    let width = Int(first.width.rounded())
    let height = Int(first.height.rounded())
    guard
      (8...512).contains(width),
      (7...128).contains(height),
      abs(first.width - other.width) <= 1.01,
      abs(first.height - other.height) <= 1.01,
      canvas.contains(first),
      canvas.contains(other)
    else { return false }
    func profile(_ bounds: CGRect) -> (weight: CGFloat, slope: CGFloat)? {
      let x0 = Int(bounds.minX.rounded())
      let y0 = Int(bounds.minY.rounded())
      guard x0 + width <= Int(canvas.maxX), y0 + height <= Int(canvas.maxY) else { return nil }
      var weight: CGFloat = 0
      var xSum: CGFloat = 0
      var ySum: CGFloat = 0
      var xx: CGFloat = 0
      var xy: CGFloat = 0
      for x in 0..<width {
        for y in 0..<height {
          guard let pixel = sample(x0 + x, y0 + y) else { return nil }
          let ink = pixel.distance(to: background)
          weight += ink
          xSum += CGFloat(x) * ink
          ySum += CGFloat(y) * ink
          xx += CGFloat(x * x) * ink
          xy += CGFloat(x * y) * ink
        }
      }
      let variance = weight * xx - xSum * xSum
      guard weight > 1, variance > 0 else { return nil }
      return (weight, (weight * xy - xSum * ySum) / variance)
    }
    guard let a = profile(first), let b = profile(other) else { return false }
    return abs(a.slope - b.slope) < 0.012 && abs(a.weight / b.weight - 1) < 0.1
  }

  /// A native range can end halfway through a colored bullet. Re-measure
  /// the first word past the blank gap. This constrains both the target's
  /// leading edge and the restoration mask, without moving later words.
  private static func excludeMarker(
    _ marker: CGRect,
    from line: inout Line,
    scale: CGAffineTransform,
    canvas: CGRect,
    sample: (Int, Int) -> OverlayColor?,
  ) {
    guard let index = line.styleRuns.firstIndex(where: { run in
      guard let range = Range(run.range, in: line.text) else { return false }
      return line.text[range].contains(where: \.isLetter)
    }) else { return }
    let word = line.styleRuns[index]
    let ink = (word.inkBox ?? word.box).applying(scale).intersection(canvas)
    guard
      !ink.isEmpty,
      ink.midX > marker.maxX,
      ink.minX < marker.maxX + marker.width,
      let color = sample(Int(marker.midX), Int(marker.midY)),
      color.distance(to: word.appearance.foreground) > 0.18
    else { return }
    let rows = Int(ink.minY)..<Int(ceil(ink.maxY))
    let start = Int(marker.maxX)
    let end = Int(ceil(ink.midX))
    guard
      end > start,
      let gap = (start..<end).first(where: { x in
        rows.allSatisfy { y in
          guard let pixel = sample(x, y) else { return false }
          return pixel.distance(to: word.appearance.background) < 0.1
        }
      }),
      let leading = (gap..<end).first(where: { x in
        rows.contains { y in
          guard let pixel = sample(x, y) else { return false }
          return pixel.distance(to: word.appearance.background) > 0.18
        }
      })
    else { return }
    let x = CGFloat(leading) / scale.a
    let textSide = CGRect(x: x, y: 0, width: 1 - x, height: 1)
    line.styleRuns[index].inkBox = (word.inkBox ?? word.box).intersection(textSide)
    if index == 0 {
      line.boundingBoxNormalized = line.boundingBoxNormalized.intersection(textSide)
    }
    let limit = CGFloat(gap) / scale.a
    let clip = CGRect(x: limit, y: 0, width: 1 - limit, height: 1)
    for i in line.replacementPatches.indices {
      let visible = (line.replacementPatches[i].clippingBox ?? clip).intersection(clip)
      if !visible.isEmpty {
        line.replacementPatches[i].clippingBox = visible
      }
    }
  }

  private static func linkedTitle(in line: Line) -> OverlaySourceStyleRun? {
    guard line.text.count <= 55, line.text.split(whereSeparator: \.isWhitespace).count <= 3 else { return nil }
    return line.styleRuns.first { run in
      let color = run.appearance.foreground
      guard
        max(color.red, color.green, color.blue) - min(color.red, color.green, color.blue) >= 0.22,
        let range = Range(run.range, in: line.text),
        line.text[range].count(where: \.isLetter) >= 2
      else { return false }
      return true
    }
  }

  /// The top and bottom strokes span the label. Also require the left and
  /// right edges, so a link between horizontal rules does not become a tag.
  private static func outlined(
    _ rect: CGRect,
    background: OverlayColor,
    canvas: CGRect,
    sample: (Int, Int) -> OverlayColor?,
  ) -> Bool {
    guard
      rect.height >= 4,
      rect.width >= rect.height,
      rect.width <= rect.height * 14,
      canvas.contains(rect)
    else { return false }
    let h = rect.height
    func stroke(_ x: Int, _ y: Int) -> Bool {
      guard x >= 0, y >= 0, x < Int(canvas.width), y < Int(canvas.height), let pixel = sample(x, y) else { return false }
      return pixel.distance(to: background) >= 0.055
    }
    // A range box may include the curved ends of the outline itself.
    let xs = Int(rect.minX + rect.width * 0.12)...Int(rect.maxX - rect.width * 0.12)
    let ys = Int(rect.midY - h * 0.24)...Int(rect.midY + h * 0.24)
    func horizontal(_ position: CGFloat, sign: Int) -> Bool {
      (0...Int(ceil(h * 0.95))).contains { step in
        let y = Int(position.rounded()) + step * sign
        return xs.count(where: { stroke($0, y) }) * 4 >= xs.count * 3
      }
    }
    func vertical(_ position: CGFloat, sign: Int) -> Bool {
      (0...Int(ceil(h * 1.25))).contains { step in
        let x = Int(position.rounded()) + step * sign
        return ys.count(where: { stroke(x, $0) }) * 3 >= ys.count * 2
      }
    }
    return horizontal(rect.minY + h * 0.10, sign: -1) && horizontal(rect.maxY - h * 0.10, sign: 1)
      && vertical(rect.minX + h * 0.12, sign: -1) && vertical(rect.maxX - h * 0.12, sign: 1)
  }

  private static func joinedFileName(_ line: Line, scale: CGAffineTransform) -> Line? {
    let tokens = line.text.split(whereSeparator: \.isWhitespace)
    guard tokens.count == 2 || (tokens.count == 3 && tokens[0].count == 1
      && !tokens[0].contains(where: { $0.isLetter || $0.isNumber }))
    else { return nil }
    let words = Array(tokens.suffix(2))
    guard
      words[0].last == ".",
      words[1].first?.isLowercase == true,
      OCRTextSemantics.isFileName(words.joined()),
      let suffix = line.styleRuns.last,
      let end = suffix.inkBox,
      suffix.range.length == words[1].utf16.count,
      let previous = line.styleRuns.dropLast().last,
      let start = previous.inkBox,
      suffix.appearance.fontDesign == .monospaced || previous.appearance.fontDesign == .monospaced
      || words[0].first?.isLowercase == true || words[0].contains("/"),
      end.minX >= start.maxX,
      (end.minX - start.maxX) * scale.a < max(start.height, end.height) * scale.d * 0.45
    else { return nil }
    var result = line
    let stem = line.text[..<words[0].endIndex]
    result.text = String(stem) + words[1]
    result.styleRuns[result.styleRuns.count - 1].range.location = stem.utf16.count
    result.spacingAnchors = []
    result.retainPixels()
    return result
  }

  /// Measure solid, nearly square chromatic components across the word's
  /// center. Hollow glyphs and thin text strokes cannot establish a swatch.
  private static func markers(near box: CGRect, canvas: CGRect, sample: (Int, Int) -> OverlayColor?) -> [CGRect] {
    let search = box.insetBy(dx: -box.height * 2, dy: -box.height * 0.4).integral.intersection(canvas)
    guard !search.isEmpty, search.contains(CGPoint(x: box.midX, y: box.midY)) else { return [] }
    let y = Int(box.midY)
    var x = Int(search.minX)
    var result = [CGRect]()
    while x < Int(search.maxX) {
      defer { x += 1 }
      guard let color = sample(x, y), max(color.red, color.green, color.blue) - min(color.red, color.green, color.blue) >= 0.16
      else { continue }
      func same(_ x: Int, _ y: Int) -> Bool {
        guard let pixel = sample(x, y) else { return false }
        return pixel.distance(to: color) < 0.13
      }
      let left = x
      while x + 1 < Int(search.maxX), same(x + 1, y) { x += 1 }
      let w = x - left + 1
      guard CGFloat(w) >= max(3, box.height * 0.36), CGFloat(w) <= box.height * 1.6 else { continue }
      let center = (left + x) / 2
      var top = y
      var bottom = y
      while top > Int(search.minY), same(center, top - 1) { top -= 1 }
      while bottom + 1 < Int(search.maxY), same(center, bottom + 1) { bottom += 1 }
      let h = bottom - top + 1
      guard
        min(w, h) * 10 >= max(w, h) * 7,
        top > Int(search.minY),
        bottom + 1 < Int(search.maxY),
        [left + w / 4, x - w / 4].allSatisfy({ col in [top + h / 4, bottom - h / 4].allSatisfy { same(col, $0) } })
      else { continue }
      result.append(CGRect(x: left, y: top, width: w, height: h))
    }
    return result
  }

  private static func legend(_ markers: [CGRect], near box: CGRect) -> CGRect? {
    var chain = [CGRect]()
    for marker in markers {
      if
        let prior = chain.last,
        marker.minX - prior.maxX > prior.width * 0.9 || abs(marker.midY - prior.midY) > prior.height * 0.2
        || min(marker.width, prior.width) < max(marker.width, prior.width) * 0.7
      {
        if chain.count >= 2 {
          break
        }
        chain.removeAll()
      }
      chain.append(marker)
    }
    guard chain.count >= 2 else { return nil }
    let strip = chain.reduce(CGRect.null) { $0.union($1) }
    return strip.intersects(box) ? strip : nil
  }

  private static func separatingLegend(_ strip: CGRect, in line: Line) -> [Line] {
    let text = line.text as NSString
    let groups = [
      line.styleRuns.filter { ($0.inkBox ?? $0.box).midX < strip.minX },
      line.styleRuns.filter { ($0.inkBox ?? $0.box).midX > strip.maxX },
    ]
    let parts = groups.compactMap { runs -> Line? in
      guard let first = runs.first, let last = runs.last else { return nil }
      let range = NSRange(location: first.range.location, length: NSMaxRange(last.range) - first.range.location)
      guard range.length > 0, NSMaxRange(range) <= text.length else { return nil }
      var fragment = line
      fragment.text = text.substring(with: range)
      fragment.styleRuns = runs.map { run in
        var run = run
        run.range.location -= range.location
        return run
      }
      fragment.boundingBoxNormalized = runs.reduce(CGRect.null) { $0.union($1.inkBox ?? $1.box) }
      fragment.adoptFragmentAppearance(from: fragment.styleRuns)
      fragment.orientedBox = nil
      fragment.surface = nil
      fragment.spacingAnchors = []
      fragment.replacementPatches = [.init(box: fragment.boundingBoxNormalized, appearance: fragment.appearance)]
      fragment.preventsJoining = true
      return fragment
    }
    guard !parts.isEmpty else {
      var retained = line
      retained.retainPixels()
      return [retained]
    }
    return parts
  }

}

extension OCRResult.Line {
  fileprivate mutating func retainPixels() {
    preservesSource = true
    preventsJoining = true
  }
}
