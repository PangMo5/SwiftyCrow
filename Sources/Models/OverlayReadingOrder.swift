// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import Foundation

extension [OverlayLine] {
  /// Vision can deliver separate vertical paragraphs from left to right. Copy in
  /// the source's column progression even when the translation is horizontal.
  /// Keep the original array intact for rendering, restoration and response IDs.
  var inSourceReadingOrder: Self {
    var result = self
    var end = startIndex
    while end < endIndex {
      let start = end
      end += 1
      let first = self[start].source
      guard let progression = first.copyProgression else { continue }
      while end < endIndex, first.sharesColumnBand(with: self[end].source, progression: progression) {
        end += 1
      }
      guard end > start + 1 else { continue }
      result[start..<end].sort { lhs, rhs in
        let a = lhs.source.box
        let b = rhs.source.box
        if a.midX == b.midX {
          return a.minY < b.minY
        }
        return progression == .rightToLeft ? a.midX > b.midX : a.midX < b.midX
      }
    }
    return result
  }
}

extension OverlayLine.Source {
  fileprivate var copyProgression: OverlayColumnProgression? {
    guard
      case .vertical(_, let progression) = layout,
      tableCell == nil,
      !isReconstructedTextRegion,
      !box.isEmpty,
      !box.isInfinite,
      !box.isNull
    else { return nil }
    return progression
  }

  fileprivate func sharesColumnBand(with other: Self, progression: OverlayColumnProgression) -> Bool {
    guard
      other.copyProgression == progression,
      recognitionContextID == other.recognitionContextID,
      surface?.box == other.surface?.box
    else { return false }
    let overlap = min(box.maxY, other.box.maxY) - max(box.minY, other.box.minY)
    return overlap >= min(box.height, other.box.height) * 0.7
  }
}
