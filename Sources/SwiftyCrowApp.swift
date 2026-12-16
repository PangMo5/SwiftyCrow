// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import ComposableArchitecture
import SwiftUI

/// Scene id of the settings window, shared by every `openWindow(id:)` call site.
let settingsWindowID = "settings"

extension Notification.Name {
  /// Posted to ask the app to open the settings window from a context without a
  /// scene environment (e.g. the overlay's detached AppKit hosting view). The
  /// always-mounted menu-bar label observes it and calls `openWindow`.
  static let openSettingsWindow = Notification.Name("dev.PangMo5.SwiftyCrow.openSettingsWindow")
}

// MARK: - SwiftyCrowApp

/// The bundle launcher and quality tools share this package's compiled module.
@MainActor
public func runSwiftyCrow() {
  SwiftyCrowApp.main()
}

// MARK: - SwiftyCrowApp

struct SwiftyCrowApp: App {

  // MARK: Internal

  var body: some Scene {
    // The App owns the store; the delegate handles menu-bar-app lifetime
    // (keyboard listener + overlay sync), so we hand the store to it here.
    let _ = appDelegate.bind(store)

    MenuBarExtra {
      MenuBarContent(store: store)
    } label: {
      // The label is always mounted (unlike the on-demand popover), so it's the
      // reliable place to receive "open settings" requests posted from detached
      // AppKit surfaces (e.g. the overlay's ⌘, affordance) and turn them into a
      // scene-level openWindow.
      MenuBarLabel { store.send(.settingsScreen(.paneSelected($0))) }
    }
    .menuBarExtraStyle(.window)

    // A real Window scene (not the `Settings` scene) so open/close reliably
    // drives the view lifecycle — `.regularWhileOpen()` depends on onAppear/
    // onDisappear firing, which the `Settings` scene doesn't guarantee (its
    // content is cached/hidden on close). Mirrors the sibling Tatami/Amado apps.
    Window("SwiftyCrow Settings", id: settingsWindowID) {
      SettingsView(store: store.scope(state: \.settingsScreen, action: \.settingsScreen))
        .regularWhileOpen()
    }
    .windowResizability(.contentSize)
    .commands {
      // Restore the standard ⌘, / "Settings…" app-menu item (the `Settings`
      // scene used to provide it) now that a plain Window backs settings.
      CommandGroup(replacing: .appSettings) {
        OpenSettingsCommandButton()
      }
      CaptureCommands(store: store.scope(state: \.capture, action: \.capture))
    }
  }

  // MARK: Private

  @State private var store = Store(initialState: AppFeature
    .State(hasExistingConfiguration: FileManager.default.fileExists(atPath: ConfigPath.url.path)))
  {
    AppFeature()
  }

  @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

}

// MARK: - CaptureCommands

/// Session controls stay reachable by keyboard and assistive technologies even
/// while the overlay's pointer-driven chrome is hidden.
private struct CaptureCommands: Commands {
  let store: StoreOf<CaptureFeature>

  var body: some Commands {
    CommandGroup(after: .newItem) {
      Button("Capture translation") { store.send(.selectRegionRequested) }
      Button("Live translation") { store.send(.liveSelectRequested) }
      Divider()
      Button { store.send(.toggleLiveRequested) } label: {
        if store.isLive {
          Text("Pause translation")
        } else {
          Text("Resume translation")
        }
      }
      .disabled(!store.overlayActive)
      Button("Close overlay") { store.send(.dismissOverlay) }
        .disabled(!store.overlayActive)
    }
  }
}

// MARK: - AppDelegate

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

  // MARK: Internal

  func applicationDidFinishLaunching(_: Notification) {
    guard !ProcessInfo.processInfo.isRunningUnitTests else { return }

    didFinishLaunching = true
    Task { await OCRPreparation.shared.start() }
    NSWorkspace.shared.notificationCenter.addObserver(
      self,
      selector: #selector(screensDidWake),
      name: NSWorkspace.screensDidWakeNotification,
      object: nil,
    )
    startOnboardingIfReady()

    // Start Sparkle's background check schedule by reading the dependency.
    _ = updater
  }

  func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows: Bool) -> Bool {
    guard !hasVisibleWindows else { return true }
    // Reopening a menu-bar app from Finder/Spotlight must expose a usable
    // surface even when the status item is hidden by other menu-bar items.
    NotificationCenter.default.post(name: .openSettingsWindow, object: nil)
    return false
  }

  func applicationWillTerminate(_: Notification) {
    NSWorkspace.shared.notificationCenter.removeObserver(self, name: NSWorkspace.screensDidWakeNotification, object: nil)
    preparationSettingsTask?.cancel()
    Task { await OCRPreparation.shared.cancel() }
    UserDefaults.standard.synchronize()
    lifetimeTask?.cancel()
    overlayObservation = nil
    onboardingObservation = nil
    renderStates?.finish()
    renderTask?.cancel()
  }

  /// Receives the App-owned store once and wires up app-lifetime work.
  func bind(_ store: StoreOf<AppFeature>) {
    guard self.store == nil, !ProcessInfo.processInfo.isRunningUnitTests else { return }
    self.store = store
    preparationSettingsTask = Task {
      for await enabled in Observations({ store.settings.translation.keepOCRReady }) {
        await OCRPreparation.shared.setKeepReady(enabled)
      }
    }
    onboardingObservation = observe { [weak self] in
      let presented = store.onboarding.isPresented
      self?.onboardingWindow.render(store.scope(state: \.onboarding, action: \.onboarding), isPresented: presented)
    }

    startOnboardingIfReady()

    // Run the keyboard-shortcut listener for the entire app lifetime.
    lifetimeTask = Task { @MainActor in
      await store.send(.task).finish()
    }

    // Drive the overlay from capture/translation state + settings. `observe`
    // re-runs whenever anything the snapshot reads changes — no polling.
    //
    // Snapshots go through a single serial consumer. Spawning a Task per
    // observation instead let two renders race: `syncOverlay` suspends twice, so
    // an older snapshot could land after a newer one and stick. That latched
    // `isTranslating` on with `lines` empty — a spinner that never stops and no
    // translation, until the next state change happened to re-render. Snapshots
    // are whole states, not deltas, so dropping superseded ones is correct.
    let (states, continuation) = AsyncStream<OverlayRenderState>.makeStream(
      bufferingPolicy: .bufferingNewest(1)
    )
    renderStates = continuation
    renderTask = Task { @MainActor [weak self] in
      for await state in states {
        await self?.syncOverlay(state)
      }
    }
    overlayObservation = observe { [weak self] in
      guard let self, let state = overlaySnapshot() else { return }
      renderStates?.yield(state)
    }
  }

  // MARK: Private

  @Dependency(\.overlay) private var overlay
  @Dependency(\.updater) private var updater

  private var didFinishLaunching = false
  private var store: StoreOf<AppFeature>?
  private var lifetimeTask: Task<Void, Never>?
  private var preparationSettingsTask: Task<Void, Never>?
  private var onboardingObservation: ObserveToken?
  private let onboardingWindow = OnboardingWindowController()
  private var overlayObservation: ObserveToken?
  private var renderStates: AsyncStream<OverlayRenderState>.Continuation?
  private var renderTask: Task<Void, Never>?

  @objc
  private func screensDidWake(_: Notification) {
    guard store?.settings.translation.keepOCRReady == true else { return }
    Task { await OCRPreparation.shared.refreshIfNeeded() }
  }

  private func startOnboardingIfReady() {
    guard didFinishLaunching, let store else { return }
    store.send(.onboarding(.launchChecked(hasExistingConfiguration: store.hasExistingConfiguration)))
  }

  private func overlaySnapshot() -> OverlayRenderState? {
    guard let store else { return nil }
    return OverlayRenderState(
      lines: store.capture.overlayLines,
      isVisible: store.capture.overlayActive,
      hideOnHover: store.settings.overlay.hideOnHover,
      // Drive the overlay spinner off "busy" (capture/OCR in flight OR
      // translating), not just the translation phase — otherwise it only
      // appears after OCR (feels late) and is skipped entirely when a capture
      // has nothing to translate or resolves instantly. isCapturing is the
      // initial capture and is cleared on both success and failure.
      isTranslating: store.capture.isTranslating || store.capture.isCapturing,
      isLive: store.capture.isLive,
      liveMode: store.settings.overlay.liveMode,
      backdrop: store.capture.backdrop,
      imageSize: store.capture.imageSize,
      placementID: store.capture.overlayPlacementID,
      translationUnavailable: store.capture.translationUnavailable,
      isPreparingRecognition: store.capture.isPreparingRecognition,
      lastError: store.capture.lastError,
      sourceWindowID: store.capture.sourceWindowID,
      sourceWindowFrame: store.capture.sourceWindowID == nil ? nil : store.capture.overlayFrame.rect,
      captureGeneration: store.capture.captureGeneration,
    )
  }

  private func syncOverlay(_ state: OverlayRenderState) async {
    await overlay.render(state)
  }

}

extension ProcessInfo {
  fileprivate var isRunningUnitTests: Bool {
    environment["XCTestConfigurationFilePath"] != nil
      || environment["XCTestBundlePath"] != nil
  }
}

// MARK: - MenuBarLabel

/// The always-mounted menu-bar item. Besides drawing the icon, it hosts the
/// bridge that turns an `.openSettingsWindow` notification into a scene-level
/// `openWindow` (see `Notification.Name.openSettingsWindow`).
private struct MenuBarLabel: View {

  // MARK: Internal

  let selectPane: (SettingsPane) -> Void

  var body: some View {
    Image(nsImage: SwiftyCrowIcon.menuBarImage)
      .accessibilityLabel("SwiftyCrow")
      .onReceive(NotificationCenter.default.publisher(for: .openSettingsWindow)) { request in
        if let pane = request.object as? SettingsPane {
          selectPane(pane)
        }
        openWindow(id: settingsWindowID)
        NSApp.activate(ignoringOtherApps: true)
      }
  }

  // MARK: Private

  @Environment(\.openWindow) private var openWindow

}

// MARK: - OpenSettingsCommandButton

/// Backs the ⌘, / "Settings…" app-menu item. A dedicated view so it can read
/// the `openWindow` environment action from inside `.commands`.
private struct OpenSettingsCommandButton: View {
  var body: some View {
    Button("Settings…") {
      openWindow(id: settingsWindowID)
      NSApp.activate(ignoringOtherApps: true)
    }
    .keyboardShortcut(",", modifiers: .command)
  }

  @Environment(\.openWindow) private var openWindow
}

// MARK: - Regular-while-open

extension View {
  /// Promote the `LSUIElement` menu-bar agent to a regular app (Dock icon,
  /// normal front-most focus, standard window chrome) while this window is
  /// open, dropping back to accessory once the last such window closes.
  fileprivate func regularWhileOpen() -> some View {
    onAppear { WindowActivation.opened() }
      .onDisappear { WindowActivation.closed() }
  }
}

// MARK: - WindowActivation

/// Reference-counts the windows that need a regular activation policy — the
/// Settings window and capture-result windows — so opening several at once and
/// closing one doesn't prematurely drop the whole app back to accessory
/// (menu-bar-only). The app is otherwise an `LSUIElement` agent with no Dock
/// icon; these are the only surfaces that promote it.
@MainActor
enum WindowActivation {

  // MARK: Internal

  static func opened() {
    openCount += 1
    NSApp.setActivationPolicy(.regular)
    NSApp.activate(ignoringOtherApps: true)
  }

  static func closed() {
    openCount = max(0, openCount - 1)
    if openCount == 0 {
      NSApp.setActivationPolicy(.accessory)
    }
  }

  // MARK: Private

  private static var openCount = 0

}
