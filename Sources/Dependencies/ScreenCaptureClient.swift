// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import ComposableArchitecture
import CoreGraphics
import DependenciesMacros
import Foundation
import ScreenCaptureKit

// MARK: - ScreenCaptureClient

@DependencyClient
struct ScreenCaptureClient {
  /// Captures a region of a display.
  ///
  /// `overlayFrame` is in global AppKit screen coordinates (points, bottom-left origin).
  /// Pass `nil` to capture the whole display.
  var captureImage: @Sendable (
    _ overlayFrame: CGRect?,
    _ displayID: CGDirectDisplayID?,
    _ excludingProcessID: pid_t?,
  ) async throws -> CGImage

  /// Captures a single window by id, independent of what's stacked on top of it
  /// (matches the macOS screenshot window mode).
  var captureWindow: @Sendable (_ windowID: CGWindowID) async throws -> CGImage

  /// Window pixels and AppKit geometry from the same shareable-content snapshot.
  var captureWindowSnapshot: @Sendable (_ windowID: CGWindowID) async throws -> CapturedWindow
}

// MARK: - CapturedWindow

/// CGImage provides immutable pixel storage across the capture and main actors.
struct CapturedWindow: @unchecked Sendable {
  let image: CGImage
  let frame: CGRect
}

// MARK: - ScreenCaptureError

enum ScreenCaptureError: Error, LocalizedError, Equatable {
  case emptyRegion
  case noDisplay
  case permissionRequired
  case unreadableImage
  case windowUnavailable

  // MARK: Internal

  var errorDescription: String? {
    switch self {
    case .emptyRegion:
      String(localized: "The capture region is empty.")
    case .noDisplay:
      String(localized: "No display available for capture.")
    case .permissionRequired:
      String(localized: "Screen Recording permission is required. Allow it in System Settings and restart the app.")
    case .windowUnavailable:
      String(localized: "That window is no longer available to capture.")
    case .unreadableImage:
      String(localized: "The captured image has no readable pixel data.")
    }
  }
}

// MARK: - ScreenCaptureClient + DependencyKey

extension ScreenCaptureClient: DependencyKey {

  // MARK: Internal

  static let liveValue = ScreenCaptureClient(
    captureImage: { overlayFrame, displayID, excludingProcessID in
      do {
        try await ScreenRecordingPermissionTracker.shared.requestIfNeeded()
        let content = try await SCShareableContent.excludingDesktopWindows(
          false,
          onScreenWindowsOnly: true,
        )

        let display = content.displays.first { display in
          if let displayID {
            return display.displayID == displayID
          }
          return display.displayID == CGMainDisplayID()
        }

        guard let display else {
          throw ScreenCaptureError.noDisplay
        }

        let screen = await displayGeometry(for: display.displayID)
        let scale = screen.scale ?? 1

        // Resolve exclusions from the current ScreenCaptureKit snapshot on every
        // capture. Passing a window id that was read before the overlay panel was
        // created made the live loop capture its own previous frame forever. A
        // process id is stable for this launch and excludes every SwiftyCrow
        // surface, including panels created after Live starts.
        let excludedApplications = excludingProcessID.map { processID in
          content.applications.filter { $0.processID == processID }
        } ?? []
        let filter: SCContentFilter
        if !excludedApplications.isEmpty {
          filter = SCContentFilter(
            display: display,
            excludingApplications: excludedApplications,
            exceptingWindows: [],
          )
        } else {
          // Some system states omit an application entry while still reporting
          // its windows. Keep the same process-based contract in that case.
          let excludedWindows = excludingProcessID.map { processID in
            content.windows.filter { $0.owningApplication?.processID == processID }
          } ?? []
          filter = SCContentFilter(display: display, excludingWindows: excludedWindows)
        }

        guard let overlayFrame else {
          // One-shot selection waits for this frame before taking key focus.
          let configuration = SCScreenshotConfiguration()
          configuration.showsCursor = false
          configuration.dynamicRange = .sdr
          configuration.width = Int(Double(display.width) * scale)
          configuration.height = Int(Double(display.height) * scale)
          let output = try await SCScreenshotManager.captureScreenshot(contentFilter: filter, configuration: configuration)
          guard let image = output.sdrImage else { throw ScreenCaptureError.unreadableImage }
          return image
        }

        let configuration = SCStreamConfiguration()
        configuration.pixelFormat = kCVPixelFormatType_32BGRA
        configuration.showsCursor = false

        guard let frame = screen.frame else { throw ScreenCaptureError.noDisplay }
        let geometry = try ScreenCaptureRegionGeometry(requested: overlayFrame, display: frame)
        let capturedFrame = geometry.intersection
        configuration.sourceRect = geometry.sourceRect
        configuration.width = max(1, Int((capturedFrame.width * scale).rounded(.up)))
        configuration.height = max(1, Int((capturedFrame.height * scale).rounded(.up)))
        let image = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration)
        guard overlayFrame != capturedFrame else { return image }
        // A partially off-screen panel still renders over its full frame. Keep
        // that canvas extent instead of stretching a clipped screenshot across it.
        let width = max(1, Int((overlayFrame.width * scale).rounded(.up)))
        let height = max(1, Int((overlayFrame.height * scale).rounded(.up)))
        guard
          let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
          )
        else { throw ScreenCaptureError.unreadableImage }
        context.clear(CGRect(x: 0, y: 0, width: width, height: height))
        context.draw(image, in: CGRect(
          x: (capturedFrame.minX - overlayFrame.minX) * scale,
          y: (capturedFrame.minY - overlayFrame.minY) * scale,
          width: capturedFrame.width * scale,
          height: capturedFrame.height * scale,
        ))
        guard let composed = context.makeImage() else { throw ScreenCaptureError.unreadableImage }
        return composed
      } catch {
        await ScreenRecordingAccessState.shared.captureFailed(error)
        if !(await ScreenRecordingAccessState.shared.isGranted()) {
          throw ScreenCaptureError.permissionRequired
        }
        throw error
      }
    },
    captureWindow: { try await captureSingleWindow($0).image },
    captureWindowSnapshot: { try await captureSingleWindow($0) },
  )

  // MARK: Private

  private static func captureSingleWindow(_ windowID: CGWindowID) async throws -> CapturedWindow {
    do {
      try await ScreenRecordingPermissionTracker.shared.requestIfNeeded()
      let content = try await SCShareableContent.excludingDesktopWindows(
        false,
        onScreenWindowsOnly: true,
      )
      guard let window = content.windows.first(where: { $0.windowID == windowID }) else {
        throw ScreenCaptureError.windowUnavailable
      }

      // The window may live on a non-main display; match its display's backing
      // scale so the screenshot keeps native resolution.
      let display = content.displays.first { $0.frame.intersects(window.frame) }
      let screen = await displayGeometry(for: display?.displayID)
      let scale = screen.scale ?? screen.mainScale

      let configuration = SCStreamConfiguration()
      configuration.pixelFormat = kCVPixelFormatType_32BGRA
      configuration.showsCursor = false
      configuration.width = max(1, Int(window.frame.width * scale))
      configuration.height = max(1, Int(window.frame.height * scale))

      let filter = SCContentFilter(desktopIndependentWindow: window)
      let image = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration)
      return CapturedWindow(image: image, frame: CGRect(
        x: window.frame.minX,
        y: screen.flipHeight - window.frame.maxY,
        width: window.frame.width,
        height: window.frame.height,
      ))
    } catch {
      await ScreenRecordingAccessState.shared.captureFailed(error)
      if !(await ScreenRecordingAccessState.shared.isGranted()) {
        throw ScreenCaptureError.permissionRequired
      }
      throw error
    }
  }

  /// Read AppKit display state on the main actor and transfer only values to
  /// the screen-acquisition worker. NSScreen instances never cross that boundary.
  @MainActor
  private static func displayGeometry(
    for displayID: CGDirectDisplayID?
  ) -> (frame: CGRect?, scale: CGFloat?, mainScale: CGFloat, flipHeight: CGFloat) {
    let screens = NSScreen.screens
    let screen = screens.first {
      let number = $0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
      return number?.uint32Value == displayID
    }
    return (
      screen?.frame,
      screen?.backingScaleFactor,
      NSScreen.main?.backingScaleFactor ?? 2,
      screens.first(where: { $0.frame.origin == .zero })?.frame.height ?? NSScreen.main?.frame.height ?? 0,
    )
  }

}

extension DependencyValues {
  var screenCapture: ScreenCaptureClient {
    get { self[ScreenCaptureClient.self] }
    set { self[ScreenCaptureClient.self] = newValue }
  }
}

// MARK: - ScreenCaptureRegionGeometry

/// The requested canvas and captured intersection are distinct coordinate
/// spaces. A crop outside a display must never become a full-display capture.
struct ScreenCaptureRegionGeometry: Equatable {
  init(requested: CGRect, display: CGRect) throws {
    intersection = requested.intersection(display)
    guard !intersection.isNull, !intersection.isEmpty else { throw ScreenCaptureError.emptyRegion }
    sourceRect = CGRect(
      x: intersection.minX - display.minX,
      y: display.maxY - intersection.maxY,
      width: intersection.width,
      height: intersection.height,
    )
  }

  let intersection: CGRect
  let sourceRect: CGRect
}

// MARK: - ScreenRecordingPermissionTracker

private actor ScreenRecordingPermissionTracker {

  // MARK: Internal

  static let shared = ScreenRecordingPermissionTracker()

  func requestIfNeeded() async throws {
    if await ScreenRecordingAccessState.shared.isGranted() {
      return
    }

    if hasRequested {
      throw ScreenCaptureError.permissionRequired
    }
    hasRequested = true

    _ = await MainActor.run { CGRequestScreenCaptureAccess() }
    if !(await ScreenRecordingAccessState.shared.isGranted()) {
      throw ScreenCaptureError.permissionRequired
    }
  }

  // MARK: Private

  private var hasRequested = false

}
