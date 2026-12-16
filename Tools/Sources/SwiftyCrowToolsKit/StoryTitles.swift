// SPDX-FileCopyrightText: 2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only
import Foundation
#if canImport(AppKit)
import AppKit
#endif

// MARK: - StoryTitles

/// The guest reserves space above and below the active window. All type, including
/// the shortcut badges, stays in those margins. Times come from the camera clock.
struct StoryTitles {

  // MARK: Internal

  struct Card {

    // MARK: Lifecycle

    init(event: JSON, locale: String, strings: JSON) throws {
      let id = event["id"].str
      start = event["start"].double
      end = event["end"].double
      track = event["track"].str
      let highlight = event["highlight"].string
      let value = try track == "keys" ? FilmNarration.displayChord(event["chord"].str) : strings[id][locale].str
      try require(!value.isEmpty && !value.contains(" | "), "Expected one complete story line for \(id)/\(locale)")
      if let highlight {
        try require(!highlight.isEmpty && value.contains(highlight), "Highlight missing from \(id)/\(locale)")
      }
      title = value
      accent = highlight
      switch track {
      case "chapter": (x, y, width, height) = (148, 0, 476, 94)
      case "keys": (x, y, width, height) = (1546, 0, 232, 94)
      case "caption" where id.hasSuffix(".intro"): (x, y, width, height) = (632, 0, 904, 94)
      case "caption": (x, y, width, height) = (160, 1072, 1600, 118)
      default: throw ToolError("Unknown story layer: \(track)")
      }
    }

    // MARK: Internal

    let x: Int
    let y: Int
    let width: Int
    let height: Int
    let title: String
    let accent: String?
    let track: String
    let start: Double
    let end: Double

    /// The editable text track follows the native title geometry. The logo
    /// and individual key backgrounds are decoration in the final movie.
    var dialogue: String {
      let name: String
      let size: Int
      let value: String
      switch track {
      case "chapter": (name, size, value) = ("Chapter", 26, "SwiftyCrow   ·   " + FilmNarration.escape(title))
      case "keys": (name, size, value) = ("Keys", 34, FilmNarration.escape(title))
      default:
        name = "Caption"
        size = y == 0 ? 35 : 40
        if let accent, let range = title.range(of: accent) {
          value = FilmNarration.escape(String(title[..<range.lowerBound]))
            + "{\\1c&H82D1FF&}" + FilmNarration.escape(accent) + "{\\1c&HF8FEFE&}"
            + FilmNarration.escape(String(title[range.upperBound...]))
        } else {
          value = FilmNarration.escape(title)
        }
      }
      let center = "\(x + width / 2),\(y + height / 2)"
      let tags = "{\\an5\\pos(\(center))\\fs\(size)\\bord0\\shad0\\1c&HF8FEFE&\\fad(120,140)}"
      return "Dialogue: 1,\(FilmNarration.timestamp(start)),\(FilmNarration.timestamp(end)),\(name),,0,0,0,,\(tags)\(value)"
    }

  }

  let workspace: Workspace
  let timeline: JSON
  let locale: String

  @MainActor
  func inputs(in directory: URL) throws -> [String] {
    #if canImport(AppKit)
    let strings = try FilmNarration(workspace: workspace).catalog()
    let icon = workspace.root.at("Resources/Marketing/app-icon.png")
    guard let logo = NSImage(contentsOf: icon) else { throw ToolError("Missing app icon") }
    let total = timeline["durationSeconds"].double
    var arguments = [String]()
    var filters = [String]()
    let events = timeline["events"].array
    for (index, event) in events.enumerated() {
      let card = try Card(event: event, locale: locale, strings: strings)
      let file = directory.at("card-\(index).png")
      try draw(card, logo: logo, to: file)
      let layer = index + 1
      arguments += ["-loop", "1", "-framerate", "30", "-t", String(total + 0.12), "-i", file.path]
      let fade = card.track == "chapter"
        ? ""
        : ",fade=t=in:st=\(card.start):d=0.12:alpha=1,fade=t=out:st=\(card.end - 0.14):d=0.14:alpha=1"
      filters.append("[\(layer):v]format=rgba\(fade),scale=out_color_matrix=bt709,format=yuva420p[B\(layer)]")
      let input = index == 0 ? "0:v" : "V\(index)"
      filters.append("[\(input)][B\(layer)]overlay=x=\(card.x):y=\(card.y):shortest=1:format=yuv420[V\(layer)]")
    }
    return arguments + [
      "-filter_complex_threads",
      "2",
      "-filter_complex",
      filters.joined(separator: ";"),
      "-map",
      "[V\(events.count)]",
    ]
    #else
    throw ToolError("Export the story titles on macOS. The published movies are portable.")
    #endif
  }

  // MARK: Private

  #if canImport(AppKit)
  @MainActor
  private func draw(_ card: Card, logo: NSImage, to file: URL) throws {
    guard
      let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: card.width,
        pixelsHigh: card.height,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 32,
      ),
      let context = NSGraphicsContext(bitmapImageRep: bitmap)
    else { throw ToolError("Could not allocate a caption layer") }
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    context.cgContext.clear(CGRect(x: 0, y: 0, width: card.width, height: card.height))
    let white = NSColor(srgbRed: 0.996, green: 0.995, blue: 0.973, alpha: 1)
    let dim = NSColor(srgbRed: 0.71, green: 0.824, blue: 0.851, alpha: 1)
    let gold = NSColor(srgbRed: 1, green: 0.82, blue: 0.51, alpha: 1)
    func drawText(
      _ value: String,
      size: CGFloat,
      weight: NSFont.Weight,
      area: CGRect,
      color: NSColor,
      kern: CGFloat,
      centered: Bool = true,
      highlight: String? = nil,
    ) throws {
      let label = NSMutableAttributedString(string: value, attributes: [.foregroundColor: color, .kern: kern])
      if let highlight {
        label.addAttribute(.foregroundColor, value: gold, range: (value as NSString).range(of: highlight))
      }
      for step in 0...Int(size * 0.25) {
        label.addAttribute(
          .font,
          value: NSFont.systemFont(ofSize: size - CGFloat(step), weight: weight),
          range: NSRange(location: 0, length: label.length),
        )
        let measure = label.boundingRect(
          with: NSSize(width: 5000, height: 200),
          options: [.usesLineFragmentOrigin, .usesFontLeading],
        )
        if measure.width <= area.width, measure.height <= area.height {
          let x = centered ? area.midX - measure.width / 2 : area.minX
          label.draw(at: CGPoint(x: round(x), y: round(area.midY - measure.height / 2)))
          return
        }
      }
      throw ToolError("Story text too long: \(locale) \(value)")
    }
    switch card.track {
    case "chapter":
      let icon = CGRect(x: 0, y: 17, width: 60, height: 60)
      NSGraphicsContext.saveGraphicsState()
      NSBezierPath(roundedRect: icon, xRadius: 14, yRadius: 14).addClip()
      logo.draw(in: icon, from: .zero, operation: .sourceOver, fraction: 1)
      NSGraphicsContext.restoreGraphicsState()
      try drawText(
        "SwiftyCrow",
        size: 34,
        weight: .bold,
        area: CGRect(x: 70, y: 0, width: 192, height: 94),
        color: white,
        kern: -1.1,
        centered: false,
      )
      dim.withAlphaComponent(0.4).setFill()
      NSBezierPath(rect: CGRect(x: 270, y: 31, width: 1.6, height: 31)).fill()
      try drawText(
        card.title,
        size: 27,
        weight: .semibold,
        area: CGRect(x: 292, y: 0, width: 182, height: 94),
        color: dim,
        kern: -0.55,
        centered: false,
      )

    case "keys":
      try require(card.title.count <= 3, "Unexpected gesture for a three-key badge")
      for (index, key) in card.title.enumerated() {
        let x = CGFloat(165 - (card.title.count - index - 1) * 65)
        let area = CGRect(x: x, y: 21, width: 55, height: 52)
        let outline = NSBezierPath(roundedRect: area, xRadius: 12, yRadius: 12)
        white.withAlphaComponent(0.13).setFill()
        outline.fill()
        white.withAlphaComponent(0.48).setStroke()
        outline.lineWidth = 1.45
        outline.stroke()
        try drawText(String(key), size: 32, weight: .medium, area: area, color: white, kern: 0)
      }

    default:
      try drawText(
        card.title,
        size: card.y == 0 ? 43 : 48,
        weight: card.y == 0 ? .bold : .semibold,
        area: CGRect(x: 6, y: 0, width: card.width - 12, height: card.height),
        color: white,
        kern: -0.85,
        highlight: card.accent,
      )
    }
    context.flushGraphics()
    guard let data = bitmap.representation(using: .png, properties: [:])
    else { throw ToolError("Could not encode story caption") }
    try data.write(to: file)
  }
  #endif

}
