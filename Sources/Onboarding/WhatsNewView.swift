// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import SwiftUI

// MARK: - WhatsNewView

struct WhatsNewView: View {

  // MARK: Internal

  static let size = CGSize(width: 580, height: 650)

  let version: String
  let onDone: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          VStack(alignment: .leading, spacing: 8) {
            Text("What's New in SwiftyCrow \(version)").font(.title.weight(.semibold))
            Text("Capture menus and search results before they disappear.")
              .font(.subheadline).foregroundStyle(.secondary)
          }
          item(
            "Freeze screen during area selection",
            icon: "camera.viewfinder",
            detail: "Turn this on in Settings → General. Press your capture shortcut while a menu is open, then drag over the text in the snapshot. The option is off by default.",
          )
          Divider()
          VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: "SwiftyCrow 2.11.0").font(.title2.weight(.semibold))
            Text("Clearer captures and steadier live translations.")
              .font(.subheadline).foregroundStyle(.secondary)
          }
          item(
            "Read dense pages more easily",
            icon: "text.alignleft",
            detail: "Labels stay beside their icons. Lines in the same paragraph or speech bubble are translated together, while equations and footnotes keep their place.",
          )
          item(
            "Follow live updates as you scroll",
            icon: "waveform",
            detail: "Repeated values in tables use the column heading for context. Text size and placement stay steadier as rows move or change.",
          )
          item(
            "Less waiting after a break",
            icon: "clock",
            detail: "Turn on “Keep text recognition ready” in Settings → Translation. It reads sample text without capturing your screen. It’s off by default and may use more power.",
          )
          item(
            "Check what your translation mode needs",
            icon: "slider.horizontal.3",
            detail: "Quick Setup checks your downloaded languages for Low latency. For High fidelity, it checks whether Apple Intelligence is ready.",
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
