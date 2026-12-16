// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import Foundation

/// A real, silent source movie with captions in the source language. This is separate
/// from the camera recorder: no SwiftyCrow output is generated here.
func option(_ name: String) -> String? {
  guard let index = CommandLine.arguments.firstIndex(of: name), index + 1 < CommandLine.arguments.count else { return nil }
  return CommandLine.arguments[index + 1]
}

guard
  let destination = option("--output"),
  let language = option("--source-language"),
  ["en", "ko"].contains(language)
else {
  print("Usage: swift Daylight.swift --output FILE --source-language en|ko")
  exit(1)
}

let output = URL(fileURLWithPath: destination)
precondition(!FileManager.default.fileExists(atPath: output.path), "Choose a new output")
let korean = language == "ko"

let width = 1560
let height = 936
let fps: Int32 = 30
let seconds = 17
// Keep the educational source at a fixed intraframe quality. Its subtitles are
// rasterized into the same 30 fps video as the diagram, never overlaid in playback.
let channel = Pipe()
let encoder = Process()
encoder.executableURL = URL(fileURLWithPath: "/usr/bin/env")
encoder.arguments = [
  "ffmpeg",
  "-nostdin",
  "-n",
  "-v",
  "error",
  "-f",
  "rawvideo",
  "-pixel_format",
  "bgra",
  "-video_size",
  "\(width)x\(height)",
  "-framerate",
  String(fps),
  "-i",
  "pipe:0",
  "-an",
  "-c:v",
  "libx264",
  "-threads",
  "4",
  "-g",
  "1",
  "-qp",
  "16",
  "-preset",
  "veryfast",
  "-pix_fmt",
  "yuv420p",
  "-movflags",
  "+faststart",
  output.path,
]
encoder.standardInput = channel
try encoder.run()
func ink(_ hex: UInt32) -> NSColor {
  NSColor(
    red: CGFloat(hex >> 16 & 255) / 255,
    green: CGFloat(hex >> 8 & 255) / 255,
    blue: CGFloat(hex & 255) / 255,
    alpha: 1,
  )
}

func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ hex: UInt32, _ r: CGFloat = 0) {
  ink(hex).setFill()
  NSBezierPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r).fill()
}

func ellipse(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ hex: UInt32) {
  ink(hex).setFill()
  NSBezierPath(ovalIn: CGRect(x: x, y: y, width: w, height: h)).fill()
}

func type(
  _ str: String,
  _ x: CGFloat,
  _ y: CGFloat,
  _ size: CGFloat,
  _ hex: UInt32,
  centered: Bool = false,
  weight: NSFont.Weight = .medium,
) {
  let line = NSAttributedString(
    string: str,
    attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: ink(hex), .kern: -size * 0.013],
  )
  let measured = line.size()
  line.draw(at: NSPoint(x: centered ? x - measured.width / 2 : x, y: y - measured.height / 2))
}

func polygon(_ points: [CGPoint], _ paint: NSColor) {
  let path = NSBezierPath()
  path.move(to: points[0])
  for p in points.dropFirst() { path.line(to: p) }
  path.close()
  paint.setFill()
  path.fill()
}

func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
  .init(x: x, y: y)
}

func pine(x: CGFloat, y: CGFloat, height h: CGFloat, _ color: NSColor) {
  let shape = [
    point(x, y - h),
    point(x - h * 0.15, y - h * 0.6),
    point(x - h * 0.09, y - h * 0.635),
    point(x - h * 0.22, y - h * 0.36),
    point(x - h * 0.13, y - h * 0.4),
    point(x - h * 0.275, y - h * 0.12),
    point(x - h * 0.03, y - h * 0.2),
    point(x - h * 0.03, y),
    point(x + h * 0.03, y),
    point(x + h * 0.03, y - h * 0.18),
    point(x + h * 0.25, y - h * 0.12),
    point(x + h * 0.13, y - h * 0.40),
    point(x + h * 0.21, y - h * 0.36),
    point(x + h * 0.08, y - h * 0.64),
    point(x + h * 0.15, y - h * 0.6),
  ]
  polygon(shape, color)
}

let captions = korean
  ? ["정오에는 그림자가 가장 짧습니다.", "오후가 되면 해가 낮아집니다.", "그림자가 점점 길어집니다."]
  : ["Shadows are shortest at noon.", "The sun moves toward the horizon.", "The shadow gets longer as the sun sets."]
for n in 0..<(seconds * Int(fps)) {
  try autoreleasepool {
    var pixels = Data(count: width * 4 * height)
    pixels.withUnsafeMutableBytes { bytes in
      let context = CGContext(
        data: bytes.baseAddress,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue,
      )!
      context.translateBy(x: 0, y: CGFloat(height))
      context.scaleBy(x: 1, y: -1)
      NSGraphicsContext.saveGraphicsState()
      NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: true)
      let time = Double(n) / Double(fps)
      let stage = time < 5.7 ? 0 : (time < 10.4 ? 1 : 2)
      let t = CGFloat(time / Double(seconds))
      let phase = t * t * (3 - 2 * t)
      let sky = ink(0x24799A).blended(withFraction: phase, of: ink(0x543865))!
      let orange = ink(0xDCE9CC).blended(withFraction: phase, of: ink(0xFD8F52))!
      NSGradient(starting: sky, ending: orange)!.draw(in: NSRect(x: 0, y: 0, width: 1560, height: 575), angle: 90)
      let sx = 880 + 491 * t
      let sy = 104 + 375 * phase
      for i in (1...4).reversed() {
        let radius = CGFloat(i) * 18 + 65
        ink(0xFFF5AB).withAlphaComponent(0.087).setFill()
        NSBezierPath(ovalIn: .init(x: sx - radius, y: sy - radius, width: radius * 2, height: radius * 2)).fill()
      }
      ellipse(sx - 59, sy - 59, 118, 118, 0xFFF4BD)
      for i in 0...5 {
        let dx = CGFloat(i * 310) - 205 + t * 170
        let dy = 195.0 + 42.0 * sin(CGFloat(i * 3) + 1.1)
        let cloud = ink(0xFFEDC8).withAlphaComponent(0.26)
        cloud.setFill()
        for (ox, oy, w, h) in [(0, 0, 187, 6), (49, 16, 115, 5), (144, 30, 95, 4)] {
          NSBezierPath(
            roundedRect: .init(x: dx + CGFloat(ox), y: dy + CGFloat(oy), width: CGFloat(w), height: CGFloat(h)),
            xRadius: 4,
            yRadius: 4,
          ).fill()
        }
      }
      polygon(
        [
          point(0, 460),
          point(164, 316),
          point(230, 371),
          point(365, 281),
          point(462, 360),
          point(493, 352),
          point(612, 423),
          point(
            920,
            429,
          ),
          point(1070, 341),
          point(1125, 394),
          point(1210, 378),
          point(1355, 492),
          point(1542, 339),
          point(1560, 349),
          point(
            1560,
            600,
          ),
          point(0, 600),
        ],
        ink(0x386573).blended(withFraction: phase, of: ink(0x573A5B))!.withAlphaComponent(0.76),
      )
      polygon(
        [
          point(0, 436),
          point(92, 440),
          point(372, 501),
          point(674, 424),
          point(810, 472),
          point(955, 460),
          point(1281, 522),
          point(
            1560,
            420,
          ),
          point(1560, 605),
          point(0, 605),
        ],
        ink(0x205368),
      )
      box(0, 540, 1560, 123, 0x408996)
      for i in 0..<24 {
        let j = CGFloat(i)
        let w = 36 + 71 * (0.5 + 0.5 * cos(j * 51.63 + time * 1.37))
        let center = sx + 70 * sin(85 * j + time)
        box(center - w / 2, 542 + j * 4.2, w, 2, 0xFFD487)
      }
      for i in 0...53 {
        let x = CGFloat(i) * 31
        let h = 65 + 40 * cos(CGFloat(i * 2))
        if x < 462 || x > 1430 {
          pine(x: x, y: 612, height: h + 64, ink(0x143F4C))
        }
      }
      polygon([point(0, 556), point(520, 616), point(930, 601), point(1560, 653), point(1560, 788), point(0, 788)], ink(0x519579))
      polygon(
        [point(0, 685), point(521, 647), point(951, 677), point(1560, 589), point(1560, 780), point(0, 780)],
        ink(0xB3C476).blended(withFraction: phase, of: ink(0xCC8953))!,
      )
      for i in 0...60 {
        let x = CGFloat((i * 337) % 1548)
        let y = CGFloat(694 + (i * 127) % 74)
        box(x, y, 14 + CGFloat(i % 7) * 8, 3, 0xC6B968, 1)
      }
      // Project the trunk and crown onto the ground in the direction opposite the light.
      let x: CGFloat = 812
      let y: CGFloat = 686
      let h: CGFloat = 345
      let reach = min(720, h * (sx - x) / (y - sy))
      let end = point(x - reach, y + reach * 0.102)
      polygon(
        [point(x + 8, y - 9), point(x + 9, y + 8), point(x - reach * 0.24, y + 28 + reach * 0.025), point(
          x - reach * 0.23,
          y + 12 + reach * 0.025,
        ), point(x - reach * 0.52, y + 21 + reach * 0.052), point(x - reach * 0.47, y + 9 + reach * 0.05), end, point(
          x - reach * 0.22,
          y - 11,
        )],
        ink(0x355145).withAlphaComponent(0.83),
      )
      pine(x: x, y: y, height: h, ink(0x0F3741))
      polygon(
        [point(x, y - h), point(x + 48, y - 208), point(x + 25, y - 221), point(x + 70, y - 128), point(x + 44, y - 138), point(
          x + 82,
          y - 45,
        ), point(x, y - 69)],
        ink(0x266555),
      )
      type("FIELD NOTES   /   03", 65, 68, 23, 0xF5E3B3, weight: .bold)
      type(korean ? "빛과 그림자" : "Light and shadow", 63, 131, 54, 0xFFFCEE, weight: .bold)
      box(0, 780, 1560, 156, 0x102334)
      type(captions[stage], 780, 842, korean ? 50 : 43, 0xFCFDF8, centered: true, weight: .medium)
      box(65, 905, 1430, 4, 0x426474, 2)
      box(65, 905, 1430 * t, 4, 0xFFCC7C, 2)
      ellipse(60 + 1430 * t, 900, 13, 13, 0xFFCC7C)
      NSGraphicsContext.restoreGraphicsState()
    }
    try channel.fileHandleForWriting.write(contentsOf: pixels)
  }
}

try channel.fileHandleForWriting.close()
encoder.waitUntilExit()
guard encoder.terminationStatus == 0 else { throw CocoaError(.fileWriteUnknown) }
print("Wrote original lesson: \(output.path)")
