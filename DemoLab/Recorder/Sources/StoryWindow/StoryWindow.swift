// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

// SPDX-FileCopyrightText: 2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only
import AppKit
import CryptoKit
import Foundation
import WebKit

// MARK: - Matte

/// Independent demonstration material. No connection to SwiftyCrow or its models.
/// The only path into the notebook is a user-initiated paste in the guest.
final class Matte: NSView {
  override func draw(_: NSRect) {
    let a = NSColor(srgbRed: 0.043, green: 0.115, blue: 0.154, alpha: 1)
    let b = NSColor(srgbRed: 0.135, green: 0.25, blue: 0.29, alpha: 1)
    let c = NSColor(srgbRed: 0.072, green: 0.15, blue: 0.186, alpha: 1)
    NSGradient(colors: [a, b, c])!.draw(in: bounds, angle: 88)
  }
}

// MARK: - Browser

final class Browser: WKWebView {
  override func acceptsFirstMouse(for _: NSEvent?) -> Bool {
    true
  }
}

// MARK: - Stage

@MainActor
final class Stage: NSObject, NSApplicationDelegate, WKNavigationDelegate, WKScriptMessageHandler {
  let dir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
  let film = CommandLine.arguments[1]
  let source = CommandLine.arguments[2]
  let locale = CommandLine.arguments[3]
  var cover: NSWindow!
  var window: NSWindow!
  var browser: Browser!
  var timer: Timer?
  var seen = ""
  var loaded = false
  var pasteAllowed = false
  var monitor: Any?

  func log(_ msg: String) {
    print(DispatchTime.now().uptimeNanoseconds, msg)
    fflush(stdout)
  }

  func applicationDidFinishLaunching(_: Notification) {
    let titles = [
      "tour": "North Harbor",
      "capture": "Field Camera   /   01",
      "layout": "Paper Atlas   /   06",
      "live": "Field Notes   /   03",
      "compare": "The Glass Observatory",
      "work": "Studio   /   Weekly Review",
    ]
    let sources = film == "layout" ? ["ja", "zh-Hant"] : ["en", "ko"]
    guard
      let frame = NSScreen.screens.first?.frame,
      frame.size == CGSize(width: 1920, height: 1200),
      NSScreen.screens.count == 1,
      let title = titles[film],
      ["en", "ko", "ja", "zh-Hans", "zh-Hant"].contains(locale),
      sources.contains(source),
      source != locale
    else {
      log("Invalid scene, language pair or display")
      exit(1)
    }
    NSApp.setActivationPolicy(.regular)
    NSApp.presentationOptions = [.autoHideMenuBar, .autoHideDock]
    cover = NSWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
    cover.backgroundColor = NSColor.black
    cover.hasShadow = false
    cover.contentView = Matte(frame: frame)
    cover.level = NSWindow.Level(rawValue: 1)
    cover.collectionBehavior = [.stationary, .ignoresCycle]
    let content = NSRect(x: 180, y: 137, width: 1560, height: 936)
    window = NSWindow(contentRect: content, styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
    window.title = title
    window.appearance = NSAppearance(named: ["live", "compare", "work"].contains(film) ? .darkAqua : .aqua)
    window.level = NSWindow.Level(rawValue: 2)
    window.collectionBehavior = [.stationary]
    window.isReleasedWhenClosed = false
    window.setContentSize(content.size)
    window.setFrameOrigin(content.origin)
    let cfg = WKWebViewConfiguration()
    cfg.websiteDataStore = .nonPersistent()
    cfg.mediaTypesRequiringUserActionForPlayback = []
    cfg.userContentController.add(self, name: "source")
    let script = """
        window.storyArgs = {locale:'\(locale)',source:'\(source)',film:'\(film)'};
        window.addEventListener('click',e=>window.webkit.messageHandlers.source.postMessage('click '+(e.target.closest('button')?.id??'body')+' trusted='+e.isTrusted),true);
      """
    cfg.userContentController.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    if film == "tour" {
      let notice = """
        function reportDeparture() {
          const rect = id => document.getElementById(id).getBoundingClientRect().toJSON();
          window.webkit.messageHandlers.source.postMessage(JSON.stringify({
            state:document.documentElement.dataset.state, time:performance.now(),
            panel:rect('target'), west:rect('west')
          }));
        }
        new MutationObserver(reportDeparture).observe(document.documentElement,{attributes:true,attributeFilter:['data-state']});
        reportDeparture();
        """
      cfg.userContentController.addUserScript(WKUserScript(source: notice, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
    }
    browser = Browser(frame: NSRect(origin: .zero, size: content.size), configuration: cfg)
    browser.navigationDelegate = self
    window.contentView = browser
    let fixtures = dir.appendingPathComponent("Fixtures")
    let file = film == "tour" ? (source == "ko" ? "harbor-ko" : "harbor") : film
    guard FileManager.default.fileExists(atPath: fixtures.appendingPathComponent("Stories/\(file).html").path) else {
      log("Missing source page for \(film)")
      exit(1)
    }
    browser.loadFileURL(fixtures.appendingPathComponent("Stories/\(file).html"), allowingReadAccessTo: fixtures)
    cover.orderFrontRegardless()
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    log("stage \(window.frame)")
    timer = Timer.scheduledTimer(withTimeInterval: 0.04, repeats: true) { [weak self] _ in
      MainActor.assumeIsolated { self?.commands() }
    }
    monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
      guard
        let self,
        pasteAllowed,
        window.isKeyWindow,
        e.charactersIgnoringModifiers?.lowercased() == "v",
        e.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command
      else { return e }
      do {
        try receivePaste()
      } catch {
        log("Could not record the paste: \(error)")
        exit(1)
      }
      return nil
    }
  }

  func webView(_: WKWebView, didFinish _: WKNavigation!) {
    loaded = true
    log("loaded \(film) \(locale)")
  }

  func receivePaste() throws {
    let board = NSPasteboard.general
    let input: String
    if film == "capture", let data = board.data(forType: .png), NSImage(data: data) != nil {
      input = "data:image/png;base64," + data.base64EncodedString()
      try data.write(to: dir.appendingPathComponent("pasted-image.png"), options: .atomic)
      log("paste image \(board.changeCount) bytes=\(data.count) SHA256=\(SHA256.hash(data: data))")
    } else if film == "layout", let text = board.string(forType: .string), !text.isEmpty {
      input = text
      try text.write(to: dir.appendingPathComponent("pasted-source.txt"), atomically: true, encoding: .utf8)
      log("paste original \(board.changeCount) characters=\(text.count)")
    } else {
      throw CocoaError(.fileReadCorruptFile)
    }
    Task { @MainActor in
      do {
        _ = try await browser.callAsyncJavaScript(
          "return await receivePaste(value)",
          arguments: ["value": input],
          in: nil,
          contentWorld: .page,
        )
      } catch {
        log("Paste failed: \(error)")
        exit(1)
      }
    }
  }

  func userContentController(_: WKUserContentController, didReceive m: WKScriptMessage) {
    guard let text = m.body as? String else { return }
    log(text)
    if text.hasPrefix("{"), let obj = (try? JSONSerialization.jsonObject(with: Data(text.utf8))) as? [String: Any] {
      pasteAllowed = obj["state"] as? String == "notebook"
      do {
        try Data(text.utf8).write(to: dir.appending(path: "source-state.json"), options: .atomic)
      } catch {
        log("Cannot record source state: \(error)")
        exit(1)
      }
    }
  }

  func commands() {
    guard
      loaded,
      let cmd = try? String(contentsOf: dir.appending(path: "cue.txt"), encoding: .utf8)
        .trimmingCharacters(in: .whitespacesAndNewlines),
      cmd != seen
    else { return }
    seen = cmd
    let action = cmd.split(separator: " ").last
    if action == "quit" {
      NSApplication.shared.terminate(nil)
      return
    }
    if action == "focus" {
      NSApp.activate(ignoringOtherApps: true)
      window.makeKeyAndOrderFront(nil)
      return
    }
    switch (film, action) {
    case ("live", "play"): browser.evaluateJavaScript("playSource()")
    case ("tour", "changed"): browser.evaluateJavaScript("show('changed')")
    case ("tour", "start"): browser.evaluateJavaScript("show('start')")
    default: break
    }
  }
}

// MARK: - Main

@main
struct Main {
  @MainActor
  static func main() {
    guard CommandLine.arguments.count == 4 else {
      print("Usage: StoryWindow FILM SOURCE_LOCALE PAGE_LOCALE")
      exit(1)
    }
    let app = NSApplication.shared
    let stage = Stage()
    app.delegate = stage
    withExtendedLifetime(stage) { app.run() }
  }
}
