// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import AppKit
import Foundation
import NaturalLanguage

enum OCRQualityAssessment {

  // MARK: Internal

  /// This is a review hint, never a spelling correction. Domain terms and
  /// identifiers must not be silently rewritten to dictionary words.
  @concurrent
  static func markingUncertainText(in result: OCRResult, language: Language = .auto) async -> OCRResult {
    guard !result.lines.isEmpty, !Task.isCancelled else { return result }
    var result = result
    let languages = LanguageDetectionClient.liveValue.resolveSources(for: result.lines.map(\.text), configured: language)
    let available = await MainActor.run { NSSpellChecker.shared.availableLanguages }
    var spellingLanguages = [String: String]()
    for language in available {
      if let code = Locale.Language(identifier: language).languageCode?.identifier, spellingLanguages[code] == nil {
        spellingLanguages[code] = language
      }
    }
    var dictionary = [String: [String: Bool]]()
    for i in result.lines.indices {
      guard !Task.isCancelled else { break }
      let text = result.lines[i].text
      if text.contains("\u{FFFD}") {
        result.lines[i].needsReview = true
        result.lines[i].preservesSource = true
        continue
      }
      guard
        !OCRTextSemantics.isCode(text),
        !OCRTextSemantics.isIdentifier(text),
        !result.lines[i].preservesSource,
        !result.lines[i].needsReview,
        let code = languages[i].localeLanguage.languageCode?.identifier,
        let spellingLanguage = spellingLanguages[code]
      else { continue }
      let tokenizer = NLTokenizer(unit: .word)
      tokenizer.string = text
      tokenizer.setLanguage(NLLanguage(rawValue: code))
      let words = tokenizer.tokens(for: text.startIndex..<text.endIndex).map { String(text[$0]) }
        .filter { $0.count >= 3 && $0.unicodeScalars.allSatisfy(CharacterSet.letters.contains) }
      guard words.count >= 3 else { continue }
      let locale = Locale(identifier: spellingLanguage)
      let normalized = words.map { ($0 as NSString).lowercased(with: locale) }
      var pending = Set<String>()
      let missing = normalized.filter { dictionary[spellingLanguage]?[$0] == nil && pending.insert($0).inserted }
      if !missing.isEmpty {
        let checked = await checkSpelling(missing, language: spellingLanguage)
        dictionary[spellingLanguage, default: [:]].merge(checked) { _, value in value }
      }
      let unknown = normalized.indices.filter { dictionary[spellingLanguage]?[normalized[$0]] == true }
      let uncertainShortLabel = words.count <= 5 && result.lines[i].recognitionConfidence < 0.55
        && unknown.count(where: { words[$0].first?.isLowercase == true }) >= 2
      let damagedTranscript = unknown.count >= 3 && unknown.count * 4 >= words.count
      result.lines[i].needsReview = damagedTranscript || uncertainShortLabel
      // Names and borrowed words may be unfamiliar. Keep this diagnostic
      // separate from pixel and translation ownership.
    }
    return result
  }

  // MARK: Private

  /// Only AppKit dictionary lookups need the main actor. Give input events a
  /// chance to run between chunks even when OCR produced one long paragraph.
  @MainActor
  private static func checkSpelling(_ words: [String], language: String) async -> [String: Bool] {
    var checked = [String: Bool]()
    let checker = NSSpellChecker.shared
    var started = ContinuousClock.now
    for word in words {
      guard !Task.isCancelled else { break }
      checked[word] = checker.checkSpelling(
        of: word,
        startingAt: 0,
        language: language,
        wrap: false,
        inSpellDocumentWithTag: 0,
        wordCount: nil,
      ).location != NSNotFound
      if started.duration(to: .now) >= .milliseconds(4) {
        await Task.yield()
        started = .now
      }
    }
    return checked
  }

}
