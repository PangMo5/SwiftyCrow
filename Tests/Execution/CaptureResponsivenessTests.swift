// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import Synchronization
import Testing
@testable import SwiftyCrow

struct CaptureResponsivenessTests {

  // MARK: Internal

  @MainActor
  @Test(arguments: [true, false])
  func `language guesses run once per unique line off the main thread`(_ detected: Bool) async {
    let line = OCRResult.Line(boundingBoxNormalized: .zero, text: "Open a new document and continue reading")
    let calls = Mutex(0)
    let client = LanguageDetectionClient { _, confidence in
      #expect(!Thread.isMainThread)
      if confidence == 0.65 {
        calls.withLock { $0 += 1 }
      }
      return detected ? Language(code: "en") : nil
    }
    let sources = await client.overlaySources(for: Array(repeating: line, count: 18), configured: .auto)
    #expect(sources.count == 18)
    #expect(calls.withLock { $0 } == 1)
  }

  @Test
  func `capture shares pixels until translation and exports exactly the completed preview`() async throws {
    let source = try makeSource()
    let worker = OverlayRasterWorker()
    var line = pending()
    let original = input([line], source: source)
    let preview = await worker.render(original)
    #expect(preview?.image === source.image)
    line.showTranslation("다음 단계", language: .init(identifier: "ko"))
    let translated = input([line], source: source)
    let result = try #require(await worker.render(translated))
    #expect(result.image !== source.image)
    #expect(result.placements.map(\.id) == [line.id])
    let png = try #require(await worker.png(translated))
    #expect(result.image.pngData == png)
    let reused = await worker.render(translated)
    #expect(result.image === reused?.image)
    let newSource = try makeSource()
    let replaced = await worker.render(input([line], source: newSource))
    #expect(replaced?.image !== result.image)
    #expect(await worker.render(original)?.image === source.image)
  }

  @Test
  func `progress keeps completed ink but movement stale pixels and scale invalidate it`() {
    var first = pending()
    var second = pending()
    second.source.box.origin.y += 0.4
    first.showTranslation("시작", language: .init(identifier: "ko"))
    let original = input([first, second])
    second.showTranslation("계속", language: .init(identifier: "ko"))
    #expect(input([first, second]).canDisplay(original))
    var scaled = original
    scaled.scale = 2
    #expect(!scaled.canDisplay(original))
    first.sourcePixelsAreCurrent = false
    #expect(!input([first, second]).canDisplay(original))
    first.sourcePixelsAreCurrent = true
    second.source.box.origin.x += 0.01
    #expect(!input([first, second]).canDisplay(original))
    #expect(!input([]).canDisplay(original))
  }

  @MainActor
  @Test
  func `copy publishes lossless PNG data readable by AppKit without touching the general pasteboard`() throws {
    let pasteboard = NSPasteboard.withUniqueName()
    defer { pasteboard.releaseGlobally() }
    let data = try #require(makeSource().image.pngData)
    #expect(PasteboardClient.writePNG(data, to: pasteboard))
    #expect(pasteboard.data(forType: .png) == data)
    let image = try #require(NSImage(pasteboard: pasteboard))
    #expect(image.representations.first?.pixelsWide == 420)
    #expect(image.representations.first?.pixelsHigh == 180)
  }

  @Test
  func `a write failure is reported and a retry writes the original data`() async throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    let target = directory.appending(path: "capture.png")
    let png = try #require(makeSource().image.pngData)
    await #expect(throws: (any Error).self) { try await SavePanelClient.writePNG(png, to: target) }
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: directory) }
    try await SavePanelClient.writePNG(png, to: target)
    #expect(try Data(contentsOf: target) == png)
  }

  @MainActor
  @Test
  func `a burst of translations reaches the last line and cancellation clears stale ink`() async throws {
    let model = OverlayWindowModel()
    let preview = model.preview
    model.viewport = .init(size: CGSize(width: 420, height: 180), scale: 1, prefersHorizontalTextLayout: false)
    var lines = (0..<6).map { index in
      var line = pending()
      line.source.box = CGRect(x: 0.1, y: CGFloat(index) / 6, width: 0.8, height: 0.14)
      line.source.replacementPatches = [.init(box: line.source.box)]
      return line
    }
    for index in lines.indices {
      lines[index].showTranslation("다음 단계", language: .init(identifier: "ko"))
      model.lines = lines
      await Task.yield()
    }
    let final = input(lines)
    let deadline = ContinuousClock.now + .seconds(3)
    while preview.visibleFrame(for: final)?.input != final, .now < deadline {
      try await Task.sleep(for: .milliseconds(5))
    }
    let frame = try #require(preview.visibleFrame(for: final))
    #expect(frame.input == final)
    #expect(frame.placements.map(\.id) == lines.map(\.id))
    let independent = try #require(OverlayRasterRenderer.render(lines: lines, size: final.size))
    #expect(frame.image.dataProvider?.data as Data? == independent.dataProvider?.data as Data?)
    model.lines = []
    #expect(preview.visibleFrame(for: final) == nil)
    model.lines = lines
    model.isInteracting = true
    await Task.yield()
    #expect(preview.visibleFrame(for: final) == nil)
  }

  // MARK: Private

  private func input(_ lines: [OverlayLine], source: OverlayBackdrop? = nil) -> OverlayRasterWorker.Input {
    .init(source: source, lines: lines, size: .init(width: 420, height: 180), prefersHorizontalTextLayout: false)
  }

  private func pending() -> OverlayLine {
    .init(id: UUID(), source: .init(
      recognized: .init(boundingBoxNormalized: .init(x: 0.1, y: 0.1, width: 0.7, height: 0.3), text: "Next step"),
      language: .init(identifier: "en"),
    ), initialContent: .pending)
  }

  private func makeSource() throws -> OverlayBackdrop {
    let context = try #require(CGContext(
      data: nil,
      width: 420,
      height: 180,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpace(name: CGColorSpace.sRGB)!,
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(.init(x: 0, y: 0, width: 420, height: 180))
    return .init(image: try #require(context.makeImage()))
  }

}
