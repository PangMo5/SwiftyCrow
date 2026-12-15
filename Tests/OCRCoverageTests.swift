// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import CoreGraphics
import Foundation
import Testing
@testable import SwiftyCrow

struct OCRCoverageTests {
  @Test
  func `a supplemental union crop cannot adopt a paragraph between detections`() {
    let upper = CGRect(x: 0.1, y: 0.12, width: 0.5, height: 0.04)
    let lower = upper.offsetBy(dx: 0, dy: 0.32)
    let holes = [upper, lower]
    let nearby = OCRResult.Line(boundingBoxNormalized: upper.offsetBy(dx: 0, dy: 0.15), text: "away, or keep it awake w")
    let missing = OCRResult.Line(
      boundingBoxNormalized: CGRect(x: 0.44, y: 0.117, width: 0.12, height: 0.046),
      text: "31",
    )
    #expect(!OCRCoverage.fillsGap(nearby, in: holes))
    #expect(OCRCoverage.fillsGap(missing, in: holes))
    var parent = nearby
    parent.boundingBoxNormalized = upper.union(lower)
    parent.styleRuns = [.init(range: NSRange(location: 0, length: 4), box: nearby.boundingBoxNormalized)]
    #expect(!OCRCoverage.fillsGap(parent, in: holes))
  }

  @Test
  func `only observed blank gutters can complete a row of spaced measurements`() throws {
    let canvas = CGRect(x: 0, y: 0, width: 300, height: 100)
    let context = try #require(CGContext(
      data: nil,
      width: 300,
      height: 100,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(canvas)
    context.setFillColor(CGColor(gray: 0, alpha: 1))
    let left = CGRect(x: 20, y: 32, width: 92, height: 32)
    let right = CGRect(x: 188, y: 32, width: 92, height: 32)
    context.fill([left, right])
    let transform = CGAffineTransform(scaleX: 1 / canvas.width, y: 1 / canvas.height)
    let row = CGRect(x: 20, y: 30, width: 260, height: 40).applying(transform)
    let evidence = [left, right].map { $0.applying(transform) }
    #expect(OCRCoverage.uncovered([row], by: evidence) == [row])
    let blank = try #require(context.makeImage())
    #expect(OCRCoverage.missingRows([row], by: evidence, image: blank).isEmpty)
    #expect(OCRCoverage.missingRows([row], by: Array(evidence.dropLast()), image: blank) == [row])
    context.fill(CGRect(x: 145, y: 39, width: 5, height: 15))
    let marked = try #require(context.makeImage())
    #expect(OCRCoverage.missingRows([row], by: evidence, image: marked) == [row])
  }

  @Test
  func `nonempty document still requires coverage for missing body and code`() {
    let title = CGRect(x: 0.3, y: 0.1, width: 0.4, height: 0.1)
    let code = CGRect(x: 0.2, y: 0.45, width: 0.5, height: 0.03)
    let body = CGRect(x: 0.05, y: 0.8, width: 0.9, height: 0.04)
    #expect(OCRCoverage.uncovered([title, code, body], by: [title]) == [code, body])
    #expect(OCRCoverage.uncovered([title, code, body], by: [title, code, body]).isEmpty)
    let crop = OCRCoverage.cropBounds(for: [code, body], imageSize: CGSize(width: 1000, height: 1000))
    #expect(crop?.contains(CGPoint(x: 300, y: 150)) == false)
    #expect(crop?.contains(CGPoint(x: 220, y: 460)) == true)
    #expect(crop?.contains(CGPoint(x: 900, y: 820)) == true)
  }

  @Test
  func `neighboring controls jointly cover detection but duplicates do not`() {
    let row = CGRect(x: 0, y: 0, width: 1, height: 0.1)
    let left = CGRect(x: 0, y: 0, width: 0.4, height: 0.1)
    let right = CGRect(x: 0.6, y: 0, width: 0.4, height: 0.1)
    #expect(OCRCoverage.uncovered([row], by: [left, right]).isEmpty)
    #expect(OCRCoverage.uncovered([row], by: [left, left]) == [row])
  }

  @Test
  func `no missing text does not create another recognition crop`() {
    #expect(OCRCoverage.cropBounds(for: [], imageSize: CGSize(width: 2220, height: 1256)) == nil)
    let edge = CGRect(x: 0, y: 0, width: 0.1, height: 0.1)
    #expect(OCRCoverage.cropBounds(for: [edge], imageSize: CGSize(width: 100, height: 100)) == CGRect(
      x: 0,
      y: 0,
      width: 13,
      height: 13,
    ))
  }
}
