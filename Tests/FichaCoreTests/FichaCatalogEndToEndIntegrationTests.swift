import XCTest
@testable import FichaCore

final class FichaCatalogEndToEndIntegrationTests: XCTestCase {
    func testCentennialCatalogPassesFullCrossModuleQualityPipeline() throws {
        // 1. Catalog scale & Liquid Glass milestones
        XCTAssertGreaterThanOrEqual(FichaPresets.all.count, 100)
        XCTAssertGreaterThanOrEqual(FichaCatalogIndex.shared.liquidGlassIDs.count, 50)
        XCTAssertGreaterThanOrEqual(FichaThemes.all.count, 24)

        // 2. Quality matrix & sizing auditor (100% production ready)
        let quality = FichaCatalogQualityAnalyzer.summarize(FichaPresets.all)
        XCTAssertEqual(quality.totalPresets, FichaPresets.all.count)
        XCTAssertEqual(quality.productionReadyPresets, quality.totalPresets)
        XCTAssertGreaterThanOrEqual(quality.liquidGlassPresets, 50)

        // 3. Theme contrast coverage
        let contrast = FichaThemeContrastAuditor.auditAll(FichaThemes.all)
        XCTAssertEqual(contrast.totalThemes, FichaThemes.all.count)
        XCTAssertGreaterThanOrEqual(contrast.dynamicThemes, 9)
        XCTAssertGreaterThanOrEqual(contrast.aaCompliantStaticThemes, 10)

        // 4. Autofixer strict no-op on every built-in preset
        for preset in FichaPresets.all {
            let fixResult = FichaLayoutAutofixer.fix(preset)
            XCTAssertTrue(fixResult.appliedFixes.isEmpty, "Preset '\(preset.name)' should require 0 autofixes")
            XCTAssertTrue(fixResult.isClean, "Preset '\(preset.name)' should remain audit-clean")
        }

        // 5. Portable .ficha-pack.json round-trip & preflight on all Liquid Glass widgets
        let codec = FichaCatalogPackCodec()
        let fixedDate = Date(timeIntervalSince1970: 1_735_000_000)
        let starterPack = FichaCatalogPackCodec.starterPack(
            name: "Centennial Liquid Glass Pack",
            liquidGlassOnly: true,
            exportedAt: fixedDate
        )
        XCTAssertGreaterThanOrEqual(starterPack.documents.count, 50)
        let encoded = try codec.encode(starterPack)
        let decoded = try codec.decode(encoded)
        let preflight = codec.preflight(decoded)
        XCTAssertTrue(preflight.isProductionReady)
        XCTAssertEqual(preflight.documentCount, starterPack.documents.count)
        XCTAssertEqual(preflight.liquidGlassDocumentCount, starterPack.documents.count)

        // 6. Family adapter + autofixer composition across single-family & Liquid Glass presets
        for sample in [FichaPresets.minimalClock, FichaPresets.glassRoHealthReadiness, FichaPresets.glassCentennialStandBySuite] {
            let expanded = FichaFamilyLayoutAdapter.expanding(sample)
            XCTAssertEqual(Set(FichaTimelinePlanner.supportedFamilies(for: expanded)), Set(WidgetFamilyKind.allCases))
            let afterFix = FichaLayoutAutofixer.fix(expanded)
            XCTAssertTrue(afterFix.appliedFixes.isEmpty, "Adapted '\(sample.name)' should need 0 autofixes")
            XCTAssertTrue(afterFix.isClean)
        }

        // 7. Smart Stack & reload-budget catalog analysis
        let budgetSummary = FichaSmartStackAdvisor.analyzeCatalog(FichaPresets.all)
        XCTAssertEqual(budgetSummary.totalDocuments, FichaPresets.all.count)
        XCTAssertEqual(
            budgetSummary.optimalBudgetCount + budgetSummary.moderateBudgetCount + budgetSummary.aggressiveBudgetCount,
            FichaPresets.all.count
        )
    }
}
