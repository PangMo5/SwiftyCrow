// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import CoreGraphics

// MARK: - SelectionDisplay

/// Geometry is captured alongside the pixels. A selection must never migrate
/// to another display or scale during a screen configuration change.
struct SelectionDisplay: Equatable, Sendable {
  let id: CGDirectDisplayID
  let frame: CGRect
  let scale: CGFloat

  @MainActor
  static func current() throws -> [Self] {
    let screens = NSScreen.screens
    guard !screens.isEmpty else { throw ScreenCaptureError.noDisplay }
    return try screens.map { screen in
      guard let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
        throw ScreenCaptureError.noDisplay
      }
      return Self(id: id.uint32Value, frame: screen.frame, scale: screen.backingScaleFactor)
    }
  }
}

// MARK: - SelectionSnapshot

struct SelectionSnapshot: Sendable {
  let display: SelectionDisplay
  let backdrop: OverlayBackdrop

  static func capture(_ displays: [SelectionDisplay], using client: ScreenCaptureClient) async throws -> [Self] {
    try await withThrowingTaskGroup(of: Self.self) { group in
      for display in displays {
        group.addTask {
          let image = try await client.captureImage(nil, display.id, ProcessInfo.processInfo.processIdentifier)
          guard
            image.width == Int((display.frame.width * display.scale).rounded()),
            image.height == Int((display.frame.height * display.scale).rounded())
          else { throw ScreenCaptureError.noDisplay }
          return Self(display: display, backdrop: OverlayBackdrop(image: image))
        }
      }
      var snapshots = [Self]()
      for try await snapshot in group { snapshots.append(snapshot) }
      return snapshots
    }
  }

  /// SelectionView aligns the drag to backing pixels. CGImage uses a top-left
  /// origin, whereas the selection is in global, bottom-left AppKit points.
  @concurrent
  func crop(_ region: CGRect) async throws -> CGImage {
    let geometry = try ScreenCaptureRegionGeometry(requested: region, display: display.frame)
    let rect = geometry.sourceRect.applying(.init(scaleX: display.scale, y: display.scale))
    let image = backdrop.image
    guard
      let crop = image.cropping(to: rect),
      let space = image.colorSpace,
      let context = CGContext(
        data: nil,
        width: crop.width,
        height: crop.height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: space,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
      )
    else { throw ScreenCaptureError.unreadableImage }
    // CGImage.cropping retains the entire screen. Only the selected pixels
    // should live on in OCR, preview and export.
    context.setBlendMode(.copy)
    context.draw(crop, in: CGRect(x: 0, y: 0, width: crop.width, height: crop.height))
    guard let result = context.makeImage() else { throw ScreenCaptureError.unreadableImage }
    return result
  }
}
