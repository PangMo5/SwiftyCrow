// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import Accessibility
import AppKit
import SwiftUI

// MARK: - TranslationOverlayLayer

/// Draws locale-aware translated text over its OCR source region. Geometry is
/// resolved as one scene so every translation stays inside its original visual
/// container. Vision's word/line regions are restored before replacement text
/// is drawn, preserving nearby borders and artwork.
struct TranslationOverlayLayer: View {

  // MARK: Internal

  let model: OverlayWindowModel

  var body: some View {
    GeometryReader { proxy in
      let viewport = OverlayWindowModel.Viewport(
        size: proxy.size,
        scale: displayScale,
        prefersHorizontalTextLayout: prefersHorizontalTextLayout,
      )
      canvas(viewport)
        .onChange(of: viewport, initial: true) { _, viewport in model.viewport = viewport }
    }
    .onReceive(
      NotificationCenter.default.publisher(
        for: AccessibilitySettings.prefersHorizontalTextLayoutDidChangeNotification
      )
    ) { _ in
      prefersHorizontalTextLayout = AccessibilitySettings.prefersHorizontalTextLayout
    }
  }

  // MARK: Private

  @State private var prefersHorizontalTextLayout = AccessibilitySettings.prefersHorizontalTextLayout
  @Environment(\.displayScale) private var displayScale

  private func canvas(_ viewport: OverlayWindowModel.Viewport) -> some View {
    let size = viewport.size
    let input = viewport.input(for: model.lines)
    let visible = model.preview.visibleFrame(for: input)
    return ZStack(alignment: .topLeading) {
      if let visible {
        Image(decorative: visible.image, scale: displayScale)
          .resizable()
          .frame(width: size.width, height: size.height)
      } else if model.preview.failedInput == input {
        Text("Could not render the capture image. Please try again.")
      }
      ForEach(visible?.placements ?? []) { placement in
        Color.clear
          .frame(width: placement.frame.width, height: placement.frame.height)
          .rotationEffect(.radians(placement.rotationRadians))
          .position(x: placement.frame.midX, y: placement.frame.midY)
          .help(Text(verbatim: placement.line.source.text))
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(Text(verbatim: placement.line.displayedText))
      }
    }
    .frame(width: size.width, height: size.height, alignment: .topLeading)
    .clipped()
  }

}
