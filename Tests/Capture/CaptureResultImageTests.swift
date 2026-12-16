// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import Testing
@testable import SwiftyCrow

@Suite("Capture image export")
@MainActor
struct CaptureResultImageTests {
  @Test(arguments: [1, 2, 3])
  func `an overlapping restoration cannot erase preserved source pixels`(_ duplicates: Int) async throws {
    let size = CGSize(width: 200, height: 120)
    let context = try #require(CGContext(
      data: nil,
      width: 200,
      height: 120,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(CGRect(origin: .zero, size: size))
    context.setFillColor(CGColor(red: 0, green: 0.2, blue: 1, alpha: 1))
    context.fill(CGRect(x: 20, y: 60, width: 40, height: 20))
    let box = CGRect(x: 0.1, y: 1.0 / 3, width: 0.2, height: 1.0 / 6)
    let literal = OverlayLine(
      id: UUID(),
      source: .init(
        recognized: .init(
          boundingBoxNormalized: box,
          text: "i8",
          preservesSource: true,
          replacementPatches: Array(repeating: .init(box: box), count: duplicates),
        ),
        language: .init(identifier: "en"),
      ),
    )
    var neighbor = OverlayLine(
      id: UUID(),
      source: .init(
        recognized: .init(
          boundingBoxNormalized: .init(x: 0.6, y: 1.0 / 3, width: 0.3, height: 1.0 / 6),
          text: "Ready",
          replacementPatches: [.init(box: .init(
            x: 0,
            y: 1.0 / 3,
            width: 1,
            height: 1.0 / 6,
          ))],
        ),
        language: .init(identifier: "en"),
      ),
    )
    neighbor.showTranslation("준비됨", language: .init(identifier: "ko"))
    let source = try #require(context.makeImage())
    let input = OverlayRasterWorker.Input(
      source: .init(image: source),
      lines: [literal, neighbor],
      size: size,
      prefersHorizontalTextLayout: false,
    )
    let output = try #require(await OverlayRasterWorker().png(input))
    let bitmap = try #require(NSBitmapImageRep(data: output))
    let color = try #require(bitmap.colorAt(x: 40, y: 50)?.usingColorSpace(.deviceRGB))
    #expect(color.blueComponent > 0.9)
    #expect(color.redComponent < 0.1)
  }

  @Test
  func `exports all corners at source resolution without A window`() async throws {
    let size = CGSize(width: 1800, height: 1200)
    let context = try #require(CGContext(
      data: nil,
      width: 1800,
      height: 1200,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    for (rect, color) in [
      (CGRect(x: 0, y: 600, width: 900, height: 600), CGColor(red: 1, green: 0, blue: 0, alpha: 1)),
      (CGRect(x: 900, y: 600, width: 900, height: 600), CGColor(red: 0, green: 1, blue: 0, alpha: 1)),
      (CGRect(x: 0, y: 0, width: 900, height: 600), CGColor(red: 0, green: 0, blue: 1, alpha: 1)),
      (CGRect(x: 900, y: 0, width: 900, height: 600), CGColor(red: 1, green: 1, blue: 0, alpha: 1)),
    ] {
      context.setFillColor(color)
      context.fill(rect)
    }
    let source = try #require(context.makeImage())
    let input = OverlayRasterWorker.Input(source: .init(image: source), lines: [], size: size, prefersHorizontalTextLayout: false)
    let output = try #require(await OverlayRasterWorker().png(input))
    let sourcePNG = try #require(source.pngData)
    let original = try #require(NSBitmapImageRep(data: sourcePNG))
    let rendered = try #require(NSBitmapImageRep(data: output))
    #expect(rendered.pixelsWide == 1800)
    #expect(rendered.pixelsHigh == 1200)
    for (x, y) in [(10, 10), (1790, 10), (10, 1190), (1790, 1190)] {
      let expected = try #require(original.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB))
      let actual = try #require(rendered.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB))
      #expect(abs(actual.redComponent - expected.redComponent) < 0.03)
      #expect(abs(actual.greenComponent - expected.greenComponent) < 0.03)
      #expect(abs(actual.blueComponent - expected.blueComponent) < 0.03)
    }
  }

  @Test(arguments: [false, true])
  func `export includes translated glyphs`(horizontal: Bool) async throws {
    let size = CGSize(width: 600, height: 400)
    let context = try #require(CGContext(
      data: nil,
      width: 600,
      height: 400,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(CGRect(origin: .zero, size: size))
    let data = try #require(context.makeImage())
    var line = OverlayLine(id: UUID(), source: .init(
      recognized: .init(boundingBoxNormalized: CGRect(x: 0.2, y: 0.2, width: 0.6, height: 0.6), text: "Source text"),
      language: Locale.Language(identifier: "en"),
    ))
    if !horizontal {
      line.source.layout = .vertical(characterScale: 0.05, progression: .rightToLeft)
    }
    line.showTranslation(horizontal ? "Complete translated text" : "日本語の翻訳", language: Locale.Language(identifier: horizontal
        ? "en"
        : "ja"))
    let input = OverlayRasterWorker.Input(
      source: .init(image: data),
      lines: [line],
      size: size,
      prefersHorizontalTextLayout: false,
    )
    let output = try #require(await OverlayRasterWorker().png(input))
    let rendered = try #require(NSBitmapImageRep(data: output))
    var darkPixels = 0
    for y in stride(from: 85, to: 315, by: 2) {
      for x in stride(from: 125, to: 475, by: 2) {
        let color = try #require(rendered.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB))
        if color.redComponent < 0.5 {
          darkPixels += 1
        }
      }
    }
    #expect(darkPixels > 20)
    let corner = try #require(rendered.colorAt(x: 10, y: 10)?.usingColorSpace(.deviceRGB))
    #expect(corner.redComponent > 0.98)
  }

  @Test(arguments: [0.1, 0.65, 1.0, 1.41])
  func `scaling the composited preview cannot reveal source pixels`(scale: Double) async throws {
    let size = CGSize(width: 400, height: 240)
    let context = try #require(CGContext(
      data: nil,
      width: 400,
      height: 240,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(CGRect(origin: .zero, size: size))
    // Magenta represents original glyph pixels that must be completely erased.
    context.setFillColor(CGColor(red: 1, green: 0, blue: 1, alpha: 1))
    context.fill(CGRect(x: 80, y: 96, width: 240, height: 48))
    let source = try #require(context.makeImage())
    var line = OverlayLine(id: UUID(), source: .init(
      recognized: .init(boundingBoxNormalized: CGRect(x: 0.2, y: 0.4, width: 0.6, height: 0.2), text: "Original text"),
      language: Locale.Language(identifier: "en"),
    ))
    line.showTranslation("번역된 내용", language: Locale.Language(identifier: "ko"))
    let input = OverlayRasterWorker.Input(
      source: .init(image: source),
      lines: [line],
      size: size,
      prefersHorizontalTextLayout: false,
    )
    let composite = try #require(await OverlayRasterWorker().render(input)?.image)
    let width = Int((size.width * scale).rounded())
    let height = Int((size.height * scale).rounded())
    let scaled = try #require(CGContext(
      data: nil,
      width: width,
      height: height,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    scaled.interpolationQuality = .high
    scaled.draw(composite, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bitmap = NSBitmapImageRep(cgImage: try #require(scaled.makeImage()))
    var sourcePixels = 0
    for y in 0..<height {
      for x in 0..<width {
        let color = try #require(bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB))
        if color.redComponent > 0.6, color.blueComponent > 0.6, color.greenComponent < 0.4 {
          sourcePixels += 1
        }
      }
    }
    #expect(sourcePixels == 0)
  }

  @Test
  func `refuses invalid geometry and corrupt bitmap data`() async {
    let input = OverlayRasterWorker.Input(lines: [], size: .zero, prefersHorizontalTextLayout: false)
    #expect(await OverlayRasterWorker().png(input) == nil)
    #expect(OverlayRasterRenderer.image(Data()) == nil)
  }
}
