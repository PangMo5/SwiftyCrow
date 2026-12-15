// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import ComposableArchitecture
import DependenciesMacros

// MARK: - PasteboardClient

@DependencyClient
struct PasteboardClient {
  var copyImage: @Sendable (_ pngData: Data) async -> Bool = { _ in false }
  var copyString: @Sendable (_ text: String) async -> Void
}

// MARK: DependencyKey

extension PasteboardClient: DependencyKey {
  static var liveValue: PasteboardClient {
    PasteboardClient(
      copyImage: { data in
        await MainActor.run {
          Self.writePNG(data, to: .general)
        }
      },
      copyString: { text in
        await MainActor.run {
          NSPasteboard.general.clearContents()
          NSPasteboard.general.setString(text, forType: .string)
        }
      },
    )
  }

  @MainActor
  static func writePNG(_ data: Data, to pasteboard: NSPasteboard) -> Bool {
    pasteboard.clearContents()
    return pasteboard.setData(data, forType: .png)
  }
}

extension DependencyValues {
  var pasteboard: PasteboardClient {
    get { self[PasteboardClient.self] }
    set { self[PasteboardClient.self] = newValue }
  }
}
