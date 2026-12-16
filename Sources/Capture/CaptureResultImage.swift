// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import SwiftUI

/// Magnify a single composited image so minification never reveals the original
/// glyphs under translated text. The original needs no offscreen bitmap.
struct CaptureResultImage: View, Equatable {

  let input: OverlayRasterWorker.Input
  let preview: OverlayPreview

  var body: some View {
    Group {
      if preview.failedInput == input {
        Label("Could not render the capture image.", systemImage: "exclamationmark.triangle")
      } else if let image = preview.visibleFrame(for: input)?.image ?? input.source?.image {
        Image(decorative: image, scale: 1)
          .resizable()
          .overlay {
            ForEach(input.lines) { line in
              Color.clear
                .frame(width: line.source.box.width * input.size.width, height: line.source.box.height * input.size.height)
                .contentShape(Rectangle())
                .help(Text(verbatim: line.source.text))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: line.displayedText))
                .position(x: line.source.box.midX * input.size.width, y: line.source.box.midY * input.size.height)
            }
          }
      }
    }
    .frame(width: input.size.width, height: input.size.height)
  }

  static func ==(lhs: Self, rhs: Self) -> Bool {
    lhs.preview === rhs.preview && lhs.input == rhs.input
  }

}
