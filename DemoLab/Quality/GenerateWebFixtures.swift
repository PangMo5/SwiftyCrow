// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import Foundation
import ImageIO
import WebKit

// MARK: - FixturePage

/// Independent WebKit pixels and authored expectations; no SwiftyCrow import.
@MainActor
final class FixturePage: NSObject, WKNavigationDelegate {

  // MARK: Lifecycle

  init(size: CGSize) {
    view = WKWebView(frame: CGRect(origin: .zero, size: size))
    super.init()
    view.navigationDelegate = self
  }

  // MARK: Internal

  let view: WKWebView

  func load(_ html: String) async throws {
    try await withCheckedThrowingContinuation { continuation in
      self.continuation = continuation
      view.loadHTMLString(html, baseURL: nil)
    }
  }

  func webView(_: WKWebView, didFinish _: WKNavigation!) {
    continuation?.resume()
    continuation = nil
  }

  func webView(_: WKWebView, didFail _: WKNavigation!, withError error: Error) {
    continuation?.resume(throwing: error)
    continuation = nil
  }

  func webView(_: WKWebView, didFailProvisionalNavigation _: WKNavigation!, withError error: Error) {
    continuation?.resume(throwing: error)
    continuation = nil
  }

  // MARK: Private

  private var continuation: CheckedContinuation<Void, Error>?

}

// MARK: - GenerateWebFixtures

@main
struct GenerateWebFixtures {
  @MainActor
  static func main() {
    let app = NSApplication.shared
    app.setActivationPolicy(CommandLine.arguments.last == "--scenes" ? .accessory : .regular)
    Task { @MainActor in
      do {
        try await generate()
        exit(0)
      } catch {
        fputs("Fixture generation failed: \(error)\n", stderr)
        exit(1)
      }
    }
    app.run()
  }

  @MainActor
  static func generate() async throws {
    let scenes = CommandLine.arguments.count == 4 && CommandLine.arguments.last == "--scenes"
    guard CommandLine.arguments.count == 3 || scenes else {
      print("Usage: GenerateWebFixtures source.html new-output-directory [--scenes]")
      exit(2)
    }
    let input = URL(fileURLWithPath: CommandLine.arguments[1])
    let output = URL(fileURLWithPath: CommandLine.arguments[2])
    guard !FileManager.default.fileExists(atPath: output.path) else { throw CocoaError(.fileWriteFileExists) }
    let template = try String(contentsOf: input, encoding: .utf8)
    try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
    if scenes {
      try await generateScenes(template, in: output)
      try template.write(to: output.appendingPathComponent("source.html"), atomically: true, encoding: .utf8)
      return
    }
    var cases = [[String: Any]]()
    for width in [1_080, 640] {
      for theme in ["light", "dark"] {
        let size = CGSize(width: width, height: width == 640 ? 1_650 : 1_050)
        let page = FixturePage(size: size)
        let window = NSWindow(contentRect: page.view.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = page.view
        window.orderFrontRegardless()
        try await page.load(template.replacing("{{THEME}}", with: theme))
        let documentHeight = try await page.view.callAsyncJavaScript("""
          await document.fonts.ready;
          return Math.ceil(document.documentElement.scrollHeight);
          """, arguments: [:], in: nil, contentWorld: .page) as! Double
        page.view.setFrameSize(CGSize(width: CGFloat(width), height: max(size.height, documentHeight)))
        window.setContentSize(page.view.frame.size)
        let geometry = try await page.view.callAsyncJavaScript("""
            await document.fonts.ready;
            await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
            if (document.documentElement.scrollHeight > innerHeight) throw Error(`Fixture is clipped: ${document.documentElement.scrollHeight}/${innerHeight}`);
            return [...document.querySelectorAll('[data-protected]')].map(e => {
              const b = e.getBoundingClientRect();
              return [b.x / innerWidth, b.y / innerHeight, b.width / innerWidth, b.height / innerHeight];
            });
          """, arguments: [:], in: nil, contentWorld: .page) as! [[Double]]
        let snapshot = WKSnapshotConfiguration()
        snapshot.rect = page.view.bounds
        snapshot.afterScreenUpdates = true
        let bitmap = try await page.view.takeSnapshot(configuration: snapshot)
        guard let image = bitmap.cgImage(forProposedRect: nil, context: nil, hints: nil)
        else { throw CocoaError(.coderInvalidValue) }
        let name = "reading-\(width)-\(theme)"
        guard
          let destination = CGImageDestinationCreateWithURL(
            output.appendingPathComponent(name + ".png") as CFURL,
            "public.png" as CFString,
            1,
            nil,
          )
        else { throw CocoaError(.fileWriteUnknown) }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
        for target in ["ko", "ar", "de"] {
          cases.append([
            "id": name + "-to-" + target,
            "source": name + ".png",
            "sourceLanguage": "auto",
            "targetLanguage": target,
            "structure": "authored-web-mixed-reading",
            "requiredText": [
              "Workspace overview",
              "Project documents",
              "Integer reference",
              "Reading direction",
              "Vertical reading",
            ],
            "requiredParagraphs": [
              "The report shows each project and its remaining budget. Select a document to review the details."
            ],
            "requiredLiteralText": [
              "proposal.pdf",
              "budget.xlsx",
              "photo.JPEG",
              "i8",
              "u32",
              "isize",
              "usize",
              "scripts/export.sh",
              "report.v2.pdf",
            ],
            "requiredTranslatedText": ["Workspace overview", "Project documents", "Important instructions"],
            "requiredAlignments": [
              ["source": "Workspace overview", "alignment": "center"],
              ["source": "Print", "alignment": "center"],
              ["source": "Share", "alignment": "center"],
              ["source": "Length", "alignment": "leading"],
              ["source": "Signed", "alignment": "leading"],
              ["source": "Unsigned", "alignment": "leading"],
            ],
            "protectedRectangles": geometry,
            "maximumReviewLines": 0,
            "minimumFontRatio": 0.5,
          ])
        }
        window.orderOut(nil)
        print("\(name): \(image.width) × \(image.height)")
      }
    }
    try JSONSerialization.data(withJSONObject: cases, options: [.prettyPrinted, .sortedKeys])
      .write(to: output.appendingPathComponent("corpus.json"))
    try template.write(to: output.appendingPathComponent("source.html"), atomically: true, encoding: .utf8)
  }

  /// Generate independent source images and expectations from a collection of
  /// HTML templates. Geometry is measured before SwiftyCrow sees any pixels.
  @MainActor
  static func generateScenes(_ template: String, in output: URL) async throws {
    let page = FixturePage(size: CGSize(width: 1080, height: 900))
    try await page.load(template)
    let scenes = try await page.view
      .evaluateJavaScript("Array.from(document.querySelectorAll('template'), t => t.id)") as! [String]
    guard !scenes.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
    var cases = [[String: Any]]()
    // Intermediate widths change the wrap points in justified news columns
    // and the spacing of adjacent labels even without a CSS breakpoint.
    let variants = [
      (1080, "light", 1),
      (1080, "dark", 2),
      (760, "light", 2),
      (760, "dark", 1),
      (916, "light", 1),
      (844, "dark", 2),
    ]
    for scene in scenes {
      for (width, theme, scale) in variants {
        let page = FixturePage(size: CGSize(width: width, height: 100))
        try await page.load(template)
        let height = try await page.view.callAsyncJavaScript("""
          document.documentElement.dataset.theme = theme;
          document.querySelector('main').append(document.getElementById(scene).content.cloneNode(true));
          await document.fonts.ready;
          return Math.ceil(document.body.getBoundingClientRect().height);
          """, arguments: ["scene": scene, "theme": theme], in: nil, contentWorld: .page) as! Double
        let size = CGSize(width: CGFloat(width), height: height)
        page.view.setFrameSize(size)
        let name = "\(scene)-\(width)-\(theme)"
        var record = try await page.view.callAsyncJavaScript("""
          await document.fonts.ready;
          if (document.documentElement.scrollWidth > innerWidth || document.documentElement.scrollHeight > innerHeight + 1)
            throw Error("Fixture content overflowed");
          const all = sel => Array.from(document.querySelectorAll('main '+sel));
          const text = e => e.innerText.trim().replace(/\\s+/g, ' ');
          const rects = all('[data-protect]').map(e => {
            const b = e.getBoundingClientRect();
            return [b.x / innerWidth, b.y / innerHeight, b.width / innerWidth, b.height / innerHeight];
          });
          const check = all('[data-translate]').map(e => e.dataset.translate || text(e));
          const blocks = all('[data-paragraph]').map(text);
          if (!check.length && !blocks.length) throw Error("No text expectations");
          return {
            requiredTranslatedText: check,
            requiredParagraphs: blocks,
            requiredLiteralText: all('[data-literal]').map(text),
            requiredSourceFragments: all('[data-fragment]').map(e => {
              const b = e.getBoundingClientRect();
              return {
                sourcePrefix: e.dataset.fragment,
                region: [(b.x + b.width * 0.4) / innerWidth, (b.y + b.height * 0.45) / innerHeight,
                         b.width * 0.2 / innerWidth, b.height * 0.1 / innerHeight],
              };
            }),
            requiredUniformLabels: all('[data-uniform]').map(text),
            requiredFontScales: all('[data-font]').map(e => {
              const scale = parseFloat(getComputedStyle(e).fontSize) / innerHeight;
              return {source:text(e), minimum:scale * 0.85, maximum:scale * 1.15};
            }),
            requiredLineCounts: all('[data-lines]').map(e => ({source:text(e), maximum:Number(e.dataset.lines)})),
            requiredAlignments: all('[data-alignment]').map(e => ({source:text(e), alignment:e.dataset.alignment})),
            requiredIndependentLabels: all('[data-label]').map(text),
            protectedRectangles: rects,
            originalLanguage: document.querySelector('main [lang]')?.lang || 'en',
          };
          """, arguments: [:], in: nil, contentWorld: .page) as! [String: Any]
        let snapshot = WKSnapshotConfiguration()
        snapshot.rect = page.view.bounds
        snapshot.afterScreenUpdates = true
        let bitmap = try await page.view.takeSnapshot(configuration: snapshot)
        guard
          let image = bitmap.cgImage(forProposedRect: nil, context: nil, hints: nil),
          let raster = CGContext(
            data: nil,
            width: width * scale,
            height: Int(height) * scale,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
          )
        else { throw CocoaError(.coderInvalidValue) }
        raster.interpolationQuality = .high
        raster.draw(image, in: CGRect(x: 0, y: 0, width: raster.width, height: raster.height))
        guard
          let rendered = raster.makeImage(),
          let destination = CGImageDestinationCreateWithURL(
            output.appendingPathComponent(name + ".png") as CFURL,
            "public.png" as CFString,
            1,
            nil,
          )
        else { throw CocoaError(.fileWriteUnknown) }
        CGImageDestinationAddImage(destination, rendered, nil)
        guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
        record["id"] = name
        record["source"] = name + ".png"
        record["sourceLanguage"] = "auto"
        record["targetLanguage"] = "ko"
        record["structure"] = scene
        cases.append(record)
        print("\(name): \(rendered.width) × \(rendered.height)")
      }
    }
    try JSONSerialization.data(withJSONObject: cases, options: [.prettyPrinted, .sortedKeys])
      .write(to: output.appendingPathComponent("corpus.json"))
  }
}
