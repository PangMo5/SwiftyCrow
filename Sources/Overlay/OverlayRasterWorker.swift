// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import CoreGraphics
import Foundation
import Observation

// MARK: - OverlayRasterWorker

/// Per-window serialization bounds the number of full-size bitmaps even when
/// translations stream faster than Core Text can fit and draw them.
actor OverlayRasterWorker {

  // MARK: Internal

  struct Input: Equatable, Sendable {
    var source: OverlayBackdrop?
    let lines: [OverlayLine]
    let size: CGSize
    var scale: CGFloat = 1
    let prefersHorizontalTextLayout: Bool

    /// A previously painted line can stay visible while more translations
    /// arrive, but never after source pixels, geometry or preferences change.
    func canDisplay(_ previous: Self) -> Bool {
      guard
        source == previous.source,
        size == previous.size,
        scale == previous.scale,
        prefersHorizontalTextLayout == previous.prefersHorizontalTextLayout,
        lines.count == previous.lines.count
      else { return false }
      if lines == previous.lines {
        return true
      }
      return zip(previous.lines, lines).allSatisfy { old, new in
        old == new || (old.isPending && old.id == new.id && old.source == new.source)
      }
    }
  }

  final class Frame: Sendable {

    // MARK: Lifecycle

    init(input: Input, image: CGImage, placements: [OverlayPlacement]) {
      self.input = input
      self.image = image
      self.placements = placements
    }

    // MARK: Internal

    let input: Input
    let image: CGImage
    let placements: [OverlayPlacement]

  }

  func render(_ input: Input) -> Frame? {
    guard !Task.isCancelled else { return nil }
    if let cached, cached.input == input {
      return cached
    }
    // New translations for the same sources do not change previously
    // fitted lines. Protection paths still use the complete new set.
    let reusable = cached.flatMap { input.canDisplay($0.input) ? $0.placements : nil } ?? []
    cached = nil
    let frame: Frame? = autoreleasepool {
      let placements = OverlayLayoutEngine.placements(
        for: input.lines,
        in: input.size,
        prefersHorizontalTextLayout: input.prefersHorizontalTextLayout,
        reusing: reusable,
      )
      guard !Task.isCancelled else { return nil }
      #if DEBUG
      if let source = input.source {
        NativeCaptureTrace.renderInput(source: source.image, lines: input.lines, size: input.size, placements: placements)
      }
      #endif
      if let source = input.source, placements.isEmpty {
        return Frame(input: input, image: source.image, placements: [])
      }
      guard let image = OverlayRasterRenderer.render(
        source: input.source?.image,
        lines: input.lines,
        size: input.size,
        scale: input.scale,
        placements: placements,
      ) else { return nil }
      return Frame(input: input, image: image, placements: placements)
    }
    if !Task.isCancelled {
      cached = frame
    }
    return frame
  }

  func png(_ input: Input) -> Data? {
    guard let frame = render(input), !Task.isCancelled else { return nil }
    return autoreleasepool { frame.image.pngData }
  }

  // MARK: Private

  /// The displayed frame owns the pixels. Hiding a live overlay releases
  /// the bitmap immediately, even while its window controller stays alive.
  private weak var cached: Frame?

}

// MARK: - OverlayPreview

/// One active render and one replaceable request per window. SwiftUI can
/// deliver many line changes in one update cycle. Always drain the latest
/// request after publishing any still-valid intermediate image.
@MainActor
@Observable
final class OverlayPreview {

  // MARK: Internal

  private(set) var failedInput: OverlayRasterWorker.Input?

  func visibleFrame(for input: OverlayRasterWorker.Input) -> OverlayRasterWorker.Frame? {
    guard let frame, input.canDisplay(frame.input) else { return nil }
    return frame
  }

  func update(_ input: OverlayRasterWorker.Input) {
    guard latest != input else { return }
    guard input.size.width > 0, input.size.height > 0, input.lines.contains(where: \.shouldReplaceSourcePixels) else {
      cancel()
      return
    }
    if let latest, !input.canDisplay(latest) {
      cancel()
    }
    latest = input
    guard task == nil else { return }
    task = Task { [weak self, worker] in
      while let request = self?.latest {
        let rendered = await worker.render(request)
        guard let self, !Task.isCancelled else { return }
        if let rendered {
          frame = rendered
        }
        if latest == request {
          failedInput = rendered == nil ? request : nil
          task = nil
          return
        }
      }
    }
  }

  func cancel() {
    task?.cancel()
    task = nil
    latest = nil
    frame = nil
    failedInput = nil
  }

  func png(_ input: OverlayRasterWorker.Input) async -> Data? {
    await worker.png(input)
  }

  // MARK: Private

  private var frame: OverlayRasterWorker.Frame?
  private let worker = OverlayRasterWorker()
  @ObservationIgnored private var latest: OverlayRasterWorker.Input?
  @ObservationIgnored private var task: Task<Void, Never>?

}
