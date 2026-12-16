// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import ComposableArchitecture
import DependenciesMacros
import UniformTypeIdentifiers

// MARK: - SavePanelClient

@DependencyClient
struct SavePanelClient {
  var destination: @MainActor @Sendable (_ window: NSWindow, _ suggestedName: String) async -> URL?

  /// A failed or out-of-space write must leave an existing file intact.
  @concurrent
  static func writePNG(_ data: Data, to url: URL) async throws {
    try Task.checkCancellation()
    try data.write(to: url, options: .atomic)
  }
}

// MARK: DependencyKey

extension SavePanelClient: DependencyKey {
  static let liveValue = SavePanelClient(
    destination: { window, suggestedName in
      let panel = NSSavePanel()
      panel.allowedContentTypes = [.png]
      panel.nameFieldStringValue = suggestedName
      guard await panel.beginSheetModal(for: window) == .OK else { return nil }
      return panel.url
    }
  )
}

extension DependencyValues {
  var savePanel: SavePanelClient {
    get { self[SavePanelClient.self] }
    set { self[SavePanelClient.self] = newValue }
  }
}
