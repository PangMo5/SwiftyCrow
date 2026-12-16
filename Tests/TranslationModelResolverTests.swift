// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import Foundation
import FoundationModels
import Testing
import Translation
@testable import SwiftyCrow

struct TranslationModelResolverTests {
  @Test(arguments: [
    SystemLanguageModel.Availability.UnavailableReason.deviceNotEligible,
    .appleIntelligenceNotEnabled,
    .modelNotReady,
  ])
  func `installed traditional models cannot authorize high fidelity`(_ reason: SystemLanguageModel.Availability
    .UnavailableReason)
  {
    #expect(throws: TranslationModelResolver.ModelError.self) {
      try TranslationModelResolver.validateAppleIntelligence(.unavailable(reason))
    }
  }

  @Test
  func `ready apple intelligence passes the device preflight`() throws {
    try TranslationModelResolver.validateAppleIntelligence(.available)
  }

  @Test
  func `a missing model suggests downloads only for low latency`() throws {
    let source = Locale.Language(identifier: "ko")
    let target = Locale.Language(identifier: "en")
    func message(_ strategy: TranslationStrategy) throws -> String {
      let error = TranslationModelResolver.explaining(
        TranslationError.notInstalled,
        source: source,
        target: target,
        strategy: strategy,
      )
      return try #require(error as? TranslationModelResolver.ModelError).message
    }
    let lowLatency = try message(.lowLatency)
    let highFidelity = try message(.highFidelity)
    #expect(!lowLatency.contains("Apple Intelligence"))
    #expect(highFidelity.contains("Apple Intelligence"))
    #expect(!LanguageReadiness.unavailable(highFidelity).needsLanguageDownload)
  }

  @Test(arguments: [TranslationStrategy.lowLatency, .highFidelity])
  func `only model errors become translation guidance`(_ strategy: TranslationStrategy) {
    let source = Locale.Language(identifier: "ko")
    let target = Locale.Language(identifier: "en")
    func explain(_ error: any Error) -> any Error {
      TranslationModelResolver.explaining(error, source: source, target: target, strategy: strategy)
    }
    #expect(explain(TranslationError.unsupportedLanguagePairing) is TranslationModelResolver.ModelError)
    let unrelated = NSError(domain: "CaptureAudit", code: 41)
    let preserved = explain(unrelated) as NSError
    #expect(preserved.domain == unrelated.domain && preserved.code == unrelated.code)
    #expect(explain(CancellationError()) is CancellationError)
  }
}
