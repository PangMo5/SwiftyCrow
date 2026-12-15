// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import Foundation
import Synchronization
import Testing
@testable import SwiftyCrow

struct CaptureAnalysisExecutorTests {
  @Test
  func `memory pressure bounds simultaneous rasters and vertical requests`() {
    typealias Limits = CaptureAnalysisExecutor.Limits
    let normal = Limits(pressure: .normal, processors: 12)
    #expect(normal.rasterWorkers == 8)
    #expect(normal.columnRequests == 2)
    let warning = Limits(pressure: .warning, processors: 12)
    #expect(warning.rasterWorkers == 2)
    #expect(warning.columnRequests == 1)
    let critical = Limits(pressure: .critical, processors: 12)
    #expect(critical.rasterWorkers == 1)
    #expect(critical.columnRequests == 1)
    #expect(Limits(pressure: [.warning, .critical], processors: 12) == critical)
    #expect(Limits(pressure: .normal, processors: 1) == critical)
  }

  @MainActor
  @Test(arguments: [0, 1, 40])
  func `raster work leaves the main actor even for A single input`(_ count: Int) async {
    let result = await CaptureAnalysisExecutor.map(Array(0..<count)) { _ in Thread.isMainThread }
    #expect(result.count == count)
    #expect(result.allSatisfy { !$0 })
  }

  @Test(arguments: [0, 1, 3, 8])
  func `long capture respects concurrency budget and preserves order`(_ limit: Int) async {
    let counts = Mutex((active: 0, maximum: 0, completed: 0))
    let values = Array(0..<300)
    let result = await CaptureAnalysisExecutor.map(values, maximumConcurrency: limit) { value in
      counts.withLock { $0.active += 1
        $0.maximum = max($0.maximum, $0.active)
      }
      // Vary work across rows so completion order need not equal input order.
      let sum = (0..<(100 + value % 17)).reduce(value) { $0 &+ $1 }
      counts.withLock { $0.active -= 1
        $0.completed += 1
      }
      return (value, sum)
    }
    #expect(result.map(\.0) == values)
    #expect(result.map(\.1) == values.map { value in (0..<(100 + value % 17)).reduce(value, &+) })
    let observed = counts.withLock { $0 }
    #expect(observed.active == 0)
    #expect(observed.completed == 300)
    #expect(observed.maximum <= max(1, limit))
  }

  @Test
  func `empty and single input need no workers`() async {
    #expect(await CaptureAnalysisExecutor.map([Int]()) { $0 * 2 } == [])
    #expect(await CaptureAnalysisExecutor.map([3]) { $0 * 2 } == [6])
  }
}
