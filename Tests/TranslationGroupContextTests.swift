// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import Foundation
import Testing
@testable import SwiftyCrow

@Suite("Contextual label ownership")
struct TranslationGroupContextTests {

  // MARK: Internal

  @Test
  func `plain repetitions share one request without confusing context or style ownership`() {
    let first = TranslationLine(id: UUID(), text: "Ready", trailingContext: "Status")
    let second = TranslationLine(id: UUID(), text: "Ready", trailingContext: "Status")
    let otherColumn = TranslationLine(id: UUID(), text: "Ready", trailingContext: "Answer")
    let plain = TranslationLine(id: UUID(), text: "Ready: Status")
    let styled = TranslationLine(id: UUID(), text: "Ready", attributedText: AttributedString("Ready"))
    let group = TranslationGroupContext(topic: "Menu", labels: ["Ready", "Leave"])
    let grouped = TranslationLine(id: UUID(), text: "Ready", groupContext: .init(context: group, index: 0))
    let batch = TranslationLine.Batch([first, otherColumn, second, plain, styled, grouped])
    #expect(batch.requests == [first, otherColumn, plain, styled, grouped])
    #expect(batch.duplicates == [first.id: [second.id]])
    let contextualKey = CaptureFeature.TranslationCacheKey(
      source: "en",
      strategy: .lowLatency,
      target: "ko",
      text: first.text,
      trailingContext: first.trailingContext,
    )
    let plainKey = CaptureFeature.TranslationCacheKey(source: "en", strategy: .lowLatency, target: "ko", text: plain.text)
    #expect(first.requestText == plain.requestText)
    #expect(contextualKey != plainKey)
  }

  @Test
  func `tilted phonetic words use their rhythm without moving their owners`() {
    var sources = ["トン", "カン", "トン", "カン"].enumerated().map { offset, text in
      var source = label(text, x: 0.1 + Double(offset) * 0.012, y: 0.2 + Double(offset) * 0.024, width: 0.04, size: 0.02)
      source.language = .init(identifier: "ja")
      source.rotationRadians = offset == 1 ? -0.1 : 0
      return source
    }
    let boxes = sources.map(\.box)
    #expect(OverlayTranslationPolicy.trailingContext(at: 1, in: sources) == "トン、カン、トン、カン")
    #expect(sources.map(\.box) == boxes)
    sources[1].rotationRadians = 0
    #expect(OverlayTranslationPolicy.trailingContext(at: 1, in: sources) == nil)
  }

  @Test(arguments: [false, true], [false, true])
  func `aligned navigation uses A nearby heading and keeps independent frames`(_ mirrored: Bool, _ nativeTable: Bool) throws {
    var sources = [label("Project Documents", x: 0.27, y: 0.18, width: 0.3, size: 0.035, weight: .bold)]
    sources += ["Overview", "Documents", "Export", "Settings"].enumerated().map {
      label($0.element, x: 0.02, y: 0.18 + Double($0.offset) * 0.055, width: 0.09, size: 0.022)
    }
    if nativeTable {
      for index in sources.indices.dropFirst() {
        sources[index].tableCell = .init(table: 0, row: index - 1, column: 0, box: sources[index].box)
      }
    }
    if mirrored {
      for index in sources.indices { sources[index].box.origin.x = 1 - sources[index].box.maxX }
    }
    let groups = TranslationGroupContext.associations(in: sources)
    #expect(groups.count == 4)
    #expect(groups[0] == nil)
    let group = try #require(groups[1]?.context)
    #expect(group.topic == "Project Documents")
    #expect(group.labels == ["Overview", "Documents", "Export", "Settings"])
    #expect(sources.indices.dropFirst().map { groups[$0]?.index } == [0, 1, 2, 3])
    var foreign = sources
    foreign[0].recognitionContextID = 1
    let local = try #require(TranslationGroupContext.associations(in: foreign)[1]?.context)
    #expect(local.topic == "Overview, Documents, Export, Settings")
  }

  @Test
  func `separate surfaces and script contexts do not become one label group`() {
    var sources = ["First", "Second", "Third"].enumerated().map {
      label($0.element, x: 0.1, y: 0.2 + Double($0.offset) * 0.055, width: 0.1, size: 0.022)
    }
    for index in sources.indices {
      sources[index].surface = .init(box: sources[index].box.insetBy(dx: -0.01, dy: -0.01), confidence: 1)
    }
    #expect(TranslationGroupContext.alignedLabels(in: sources).isEmpty)
    sources = sources.map { var source = $0
      source.surface = nil
      return source
    }
    sources[1].language = .init(identifier: "ja")
    #expect(TranslationGroupContext.alignedLabels(in: sources).isEmpty)
  }

  @Test
  func `column values use their header and retain repeated ownership`() throws {
    var sources = [label("Status", x: 0.7, y: 0.4, width: 0.08, size: 0.022, weight: .bold)]
    sources += (1...3).map { label("Ready", x: 0.7, y: 0.4 + Double($0) * 0.055, width: 0.08, size: 0.022) }
    for index in sources.indices {
      sources[index].tableCell = .init(table: 0, row: index, column: 1, box: sources[index].box)
    }
    let groups = TranslationGroupContext.tableColumnValues(in: sources)
    #expect(groups.count == 3)
    #expect(groups[0] == nil)
    let context = try #require(groups[1]?.context)
    #expect(context.topic == "Status")
    #expect(context.labels == ["Ready", "Ready", "Ready"])
    #expect(try #require(context.attributedRequest).runs.compactMap(\.link).count == 3)
    sources[1].text = "budget.xlsx"
    #expect(TranslationGroupContext.tableColumnValues(in: sources).count == 2)
    sources[2].recognitionContextID = 1
    #expect(TranslationGroupContext.tableColumnValues(in: sources).isEmpty)
  }

  @Test
  func `measured column heading supplies context without A native table`() {
    var sources = [label("Status", x: 0.7, y: 0.4, width: 0.08, size: 0.022, weight: .bold)]
    sources += (1...3).map { label("Ready", x: 0.7, y: 0.4 + Double($0) * 0.055, width: 0.08, size: 0.022) }
    let groups = TranslationGroupContext.associations(in: sources)
    #expect(groups.count == 3)
    #expect(groups[1]?.context.topic == "Status")
    #expect(groups[3]?.index == 2)
    sources[0].appearance.fontWeight = .regular
    #expect(TranslationGroupContext.associations(in: sources).isEmpty)
  }

  @Test
  func `table contexts use only their own caption and complete grid`() {
    func source(_ text: String, x: CGFloat, y: CGFloat, row: Int?, column: Int, context: Int) -> OverlayLine.Source {
      let box = CGRect(x: x, y: y, width: row == nil ? 0.12 : 0.15, height: 0.03)
      let cell = row.map { OCRTableCell(
        table: 0,
        row: $0,
        column: column,
        box: CGRect(x: x - 0.1, y: y, width: 0.25, height: 0.03),
      ) }
      var line = OCRResult.Line(
        boundingBoxNormalized: box,
        text: text,
        appearance: .init(
          background: .white,
          foreground: .black,
          confidence: 1,
          fontWeight: row == 0 ? .bold : .regular,
        ),
        tableCell: cell,
      )
      line.recognitionContextID = context
      return .init(recognized: line, language: .init(identifier: "en"))
    }
    var sources = [source("Integer Types", x: 0.05, y: 0.1, row: nil, column: 0, context: 0)]
    for row in 0...2 { for column in 0...1 {
      sources.append(source(
        row == 0 ? ["Signed", "Unsigned"][column] : "Value",
        x: 0.2 + Double(column) * 0.2,
        y: 0.16 + Double(row) * 0.05,
        row: row,
        column: column,
        context: 0,
      ))
    } }
    let contexts = TranslationGroupContext.tableHeaders(in: sources)
    #expect(contexts.count == 2)
    #expect(contexts[1]?.context.topic == "Integer Types")
    #expect(contexts[1]?.context.labels == ["Signed", "Unsigned"])
    #expect(contexts[2]?.index == 1)
    let dataCell = source("v1.0", x: 0.6, y: 0.16, row: 0, column: 2, context: 0)
    #expect(TranslationGroupContext.tableHeaders(in: sources + [dataCell]).isEmpty)
    sources[0].recognitionContextID = 1
    #expect(TranslationGroupContext.tableHeaders(in: sources).isEmpty)
    sources[0].recognitionContextID = 0
    sources.removeLast(2)
    #expect(TranslationGroupContext.tableHeaders(in: sources).isEmpty)
  }

  @Test
  func `live reuse requires the same semantic group`() {
    let id = UUID()
    let size = CGSize(width: 800, height: 600)
    let source = OverlayLine.Source(
      recognized: .init(boundingBoxNormalized: .init(x: 0.2, y: 0.2, width: 0.1, height: 0.03), text: "Signed"),
      language: .init(identifier: "en"),
    )
    let line = OverlayLine(id: id, source: source)
    let member = TranslationGroupContext.Member(context: .init(topic: "Integer Types", labels: ["Signed", "Unsigned"]), index: 0)
    let context = CaptureFeature.TranslationRequestContext(
      strategy: .lowLatency,
      target: "ko",
      imageSize: size,
      sources: [id: source],
      groupContexts: [id: member],
    )
    #expect(context.matches([source], previous: [line], imageSize: size, groupContexts: [0: member]))
    var changed = member
    changed.context.topic = "Document status"
    #expect(!context.matches([source], previous: [line], imageSize: size, groupContexts: [0: changed]))
    #expect(!context.matches([source], previous: [line], imageSize: size, groupContexts: [:]))
  }

  @Test
  func `duplicate source labels have independent owners`() throws {
    let group = TranslationGroupContext(topic: "Table: Measurements", labels: ["Value", "Value"])
    let request = try #require(group.attributedRequest)
    #expect(String(request.characters) == "Table: Measurements: Value; Value")
    #expect(request.runs.compactMap(\.link).map(\.lastPathComponent) == ["0", "1"])
  }

  @Test(arguments: [";", "；", "؛"])
  func `translated labels return by ownership rather than output order`(_ separator: String) throws {
    let group = TranslationGroupContext(topic: "Integer Types", labels: ["Signed", "Unsigned"])
    var response = AttributedString("정수형: 부호 없음" + separator + " 부호")
    response[try #require(response.range(of: "부호 없음"))].link = try #require(URL(string: "swiftycrow-context://item/1"))
    let last = response.characters.index(response.endIndex, offsetBy: -2)
    response[last...].link = try #require(URL(string: "swiftycrow-context://item/0"))
    #expect(group.targets(from: response) == ["부호", "부호 없음"])
  }

  @Test
  func `missing or partial ownership cannot publish A group`() throws {
    let group = TranslationGroupContext(topic: "Types", labels: ["Signed", "Unsigned"])
    #expect(group.targets(from: nil) == nil)
    #expect(group.targets(from: AttributedString("종류: 부호; 부호 없음")) == nil)
    var response = AttributedString("종류: 부호; 부호 없음")
    response[try #require(response.range(of: "부호"))].link = try #require(URL(string: "swiftycrow-context://item/0"))
    response[try #require(response.range(of: "없음"))].link = try #require(URL(string: "swiftycrow-context://item/1"))
    #expect(group.targets(from: response) == nil)
  }

  @Test
  func `merged labels and duplicate I ds are rejected`() throws {
    let group = TranslationGroupContext(topic: "Types", labels: ["Signed", "Unsigned"])
    var response = AttributedString("종류: 부호; 부호 없음")
    response[try #require(response.range(of: "부호; 부호 없음"))].link = try #require(URL(string: "swiftycrow-context://item/0"))
    #expect(group.targets(from: response) == nil)
    #expect(group.targets(from: group.attributedRequest.map { _ in AttributedString("종류: 부호 부호 없음") }) == nil)
  }

  @Test
  func `invalid source structure cannot create an ambiguous request`() {
    #expect(TranslationGroupContext(topic: "Topic", labels: ["one"]).attributedRequest == nil)
    #expect(TranslationGroupContext(topic: "Topic", labels: ["one; two", "three"]).attributedRequest == nil)
    #expect(TranslationGroupContext(topic: "Topic\nOther", labels: ["one", "two"]).attributedRequest == nil)
  }

  @Test(arguments: [true, false])
  func `a changed first value cannot become the column heading`(_ native: Bool) {
    var rows = [
      label("Status", x: 0.55, y: 0.2, width: 0.07, size: 0.022, weight: .semibold),
      label("Ready", x: 0.55, y: 0.26, width: 0.06, size: 0.022),
      label("Ready", x: 0.55, y: 0.32, width: 0.06, size: 0.022),
      label("Ready", x: 0.55, y: 0.38, width: 0.06, size: 0.022),
    ]
    if native {
      for index in rows.indices {
        rows[index].tableCell = .init(table: 5, row: index, column: 1, box: rows[index].box)
      }
    }
    rows.append(label("Name", x: 0.15, y: 0.2, width: 0.1, size: 0.022, weight: .semibold))
    for changed in [1, 2, 3] {
      var sources = rows
      sources[changed].text = "Waiting"
      let groups = TranslationGroupContext.associations(in: sources)
      for index in 1...3 {
        let id = UUID()
        let request = TranslationLine.request(id: id, at: index, in: sources, member: groups[index])
        #expect(request.requestText == (index == changed ? "Waiting: Status" : "Ready: Status"))
        #expect(request.id == id)
        #expect(request.groupContext == nil)
      }
      sources[0].text = "Availability"
      let updated = TranslationGroupContext.associations(in: sources)
      #expect(updated[changed]?.context.topic == "Availability")
    }
  }

  @Test
  func `independent tables and unheaded lists cannot share status context`() {
    var rows = ["Market", "Open", "Open", "Door", "Open", "Open"].enumerated().map { index, name in
      label(name, x: 0.1, y: 0.05 + CGFloat(index) * 0.06, width: 0.08, size: 0.025)
    }
    #expect(!TranslationGroupContext.associations(in: rows).values.contains { $0.isRepeatedColumn })
    for index in rows.indices {
      rows[index].tableCell = .init(table: index / 3, row: index % 3, column: 1, box: rows[index].box)
    }
    let groups = TranslationGroupContext.associations(in: rows)
    #expect(groups[1]?.context.topic == "Market")
    #expect(groups[4]?.context.topic == "Door")
    rows[1].recognitionContextID = 2
    rows[4].preservesSource = true
    #expect(!TranslationGroupContext.associations(in: rows).values.contains { $0.isRepeatedColumn })
  }

  @Test
  func `a single button uses its setting and never a neighboring document or command`() {
    var button = label("Enable", x: 0.75, y: 0.3, width: 0.08, size: 0.025)
    let caption = label("Automatic cleanup", x: 0.1, y: 0.3, width: 0.28, size: 0.025)
    #expect(OverlayTranslationPolicy.trailingContext(at: 0, in: [button, caption]) == nil)
    button.surface = .init(box: button.box.insetBy(dx: -0.01, dy: -0.006), confidence: 0.9)
    #expect(OverlayTranslationPolicy.trailingContext(at: 0, in: [button, caption]) == caption.text)
    var other = caption
    other.recognitionContextID = 1
    #expect(OverlayTranslationPolicy.trailingContext(at: 0, in: [button, other]) == nil)
    other = caption
    other.text = "swift build"
    #expect(OverlayTranslationPolicy.trailingContext(at: 0, in: [button, other]) == nil)
  }

  // MARK: Private

  private func label(
    _ text: String,
    x: CGFloat,
    y: CGFloat,
    width: CGFloat,
    size: CGFloat,
    weight: OverlayFontWeight = .regular,
  ) -> OverlayLine.Source {
    var line = OCRResult.Line(
      boundingBoxNormalized: CGRect(x: x, y: y, width: width, height: 0.02),
      text: text,
      imageAspectRatio: 1.2,
      appearance: .init(
        background: .white,
        foreground: .black,
        confidence: 1,
        fontSizeScale: size,
        fontWeight: weight,
      ),
    )
    line.recognitionContextID = 0
    return .init(recognized: line, language: .init(identifier: "en"))
  }

}
