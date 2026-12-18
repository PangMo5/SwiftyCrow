// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import SwiftUI

// MARK: - WhatsNewView

struct WhatsNewView: View {

  // MARK: Internal

  static let size = CGSize(width: 540, height: 420)

  let version: String
  let onDone: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      ScrollView {
        VStack(alignment: .leading, spacing: 24) {
          VStack(alignment: .leading, spacing: 8) {
            Text("What's New in SwiftyCrow \(version)").font(.title.weight(.semibold))
            Text("Capture menus and search results before they disappear.")
              .font(.subheadline).foregroundStyle(.secondary)
          }
          Label("Highlights", systemImage: "sparkles").font(.headline)
          item(
            "Freeze screen during area selection",
            icon: "camera.viewfinder",
            detail: "Turn this on in Settings → General to take a snapshot of each display before you select an area. It’s off by default.",
          )
          item(
            "Try it with a menu",
            icon: "menubar.rectangle",
            detail: "Press your capture shortcut while the menu is open, then drag over the text. You can still press Space to select a window on the current screen.",
          )
        }
      }
      HStack {
        Button("View Full Changelog…") { showsChangelog = true }
        Spacer()
        Button("Done", action: onDone).keyboardShortcut(.defaultAction)
      }
    }
    .padding(24)
    .padding(.top, 16)
    .frame(width: Self.size.width, height: Self.size.height)
    .sheet(isPresented: $showsChangelog) { BundledDocumentView(document: .changelog) }
  }

  // MARK: Private

  @State private var showsChangelog = false

  private func item(_ title: LocalizedStringResource, icon: String, detail: LocalizedStringResource) -> some View {
    HStack(alignment: .top, spacing: 14) {
      Image(systemName: icon).font(.title3).foregroundStyle(.tint).frame(width: 24)
      VStack(alignment: .leading, spacing: 5) {
        Text(title).font(.headline)
        Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      }
    }
  }

}
