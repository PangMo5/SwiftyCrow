// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import Foundation
import Synchronization

/// Bounds concurrent raster analysis for long captures while retaining source
/// order. Queued inputs are values, not hundreds of already-created child tasks.
enum CaptureAnalysisExecutor {

  // MARK: Internal

  /// Limit simultaneous buffers, never the number of rows or their resolution.
  /// A second native recognizer is more expensive than another raster worker.
  struct Limits: Equatable, Sendable {
    init(pressure: DispatchSource.MemoryPressureEvent, processors: Int) {
      let available = max(1, processors)
      if pressure.contains(.critical) {
        rasterWorkers = 1
        columnRequests = 1
      } else if pressure.contains(.warning) {
        rasterWorkers = min(2, available)
        columnRequests = 1
      } else {
        rasterWorkers = min(8, available)
        columnRequests = min(2, available)
      }
    }

    let rasterWorkers: Int
    let columnRequests: Int
  }

  static var limits: Limits {
    Limits(pressure: pressure.current, processors: ProcessInfo.processInfo.activeProcessorCount)
  }

  static var isUnderMemoryPressure: Bool {
    !pressure.current.isDisjoint(with: [.warning, .critical])
  }

  @concurrent
  static func map<Element: Sendable, Output: Sendable>(
    _ elements: [Element],
    maximumConcurrency: Int = limits.rasterWorkers,
    transform: @escaping @Sendable (Element) -> Output,
  ) async -> [Output] {
    guard elements.count > 1 else { return elements.map(transform) }
    return await withTaskGroup(of: (Int, Output).self) { group in
      let limit = min(elements.count, max(1, maximumConcurrency))
      var next = limit
      for index in 0..<limit {
        group.addTask { (index, transform(elements[index])) }
      }
      var ordered = [Output?](repeating: nil, count: elements.count)
      while let (index, output) = await group.next() {
        ordered[index] = output
        if next < elements.count {
          let queued = next
          next += 1
          group.addTask { (queued, transform(elements[queued])) }
        }
      }
      // Each input is scheduled exactly once and all tasks are drained above.
      return ordered.map { $0! }
    }
  }

  // MARK: Private

  private final class PressureMonitor: Sendable {

    // MARK: Lifecycle

    init() {
      source.setEventHandler { [weak self] in
        guard let self else { return }
        let event = source.data
        level.withLock { $0 = event }
      }
      source.activate()
    }

    // MARK: Internal

    var current: DispatchSource.MemoryPressureEvent {
      level.withLock { $0 }
    }

    // MARK: Private

    private let level = Mutex<DispatchSource.MemoryPressureEvent>(.normal)
    private let source = DispatchSource.makeMemoryPressureSource(
      eventMask: [.normal, .warning, .critical],
      queue: .global(qos: .utility),
    )

  }

  private static let pressure = PressureMonitor()

}
