import XCTest
import SwiftUI
@testable import FichaCore

final class FichaWidgetKitRenderMatrixTests: XCTestCase {
    private let referenceDate = Date(timeIntervalSince1970: 1_780_000_000)

    func testCatalogQualitySummaryMeetsWidgetKitProductionGates() throws {
        let summary = FichaCatalogQualityAnalyzer.summarize(FichaPresets.all)

        XCTAssertEqual(summary.totalPresets, FichaPresets.all.count)
        XCTAssertEqual(
            summary.productionReadyPresets,
            summary.totalPresets,
            "Every built-in preset must pass FichaValidator and FichaLayoutAuditor cleanly"
        )
        XCTAssertGreaterThanOrEqual(summary.liquidGlassPresets, 15)
        XCTAssertGreaterThanOrEqual(summary.multiFamilyPresets, 30)
        XCTAssertGreaterThanOrEqual(summary.interactivePresets, 10)
        XCTAssertLessThanOrEqual(summary.maxTreeDepthObserved, FichaValidator.maxDepth)
        XCTAssertLessThanOrEqual(summary.maxNodeCountObserved, FichaValidator.maxNodeCount)

        // Every WidgetKit family must have multiple curated presets ready out of the box.
        for family in WidgetFamilyKind.allCases {
            let count = summary.presetsPerFamily[family.rawValue] ?? 0
            XCTAssertGreaterThanOrEqual(
                count,
                3,
                "WidgetFamilyKind.\(family.rawValue) should have >= 3 presets (got \(count))"
            )
        }

        // Verify the quality summary round-trips cleanly as JSON for CI/tooling export.
        let data = try JSONEncoder().encode(summary)
        let decoded = try JSONDecoder().decode(FichaCatalogQualitySummary.self, from: data)
        XCTAssertEqual(decoded, summary)
    }

    func testAllPremadeThemesResolveAndValidateCleanlyAcrossRepresentativePresets() {
        let validator = FichaValidator()
        let samplePresets = [
            FichaPresets.minimalClock,
            FichaPresets.glassSystemPulse,
            FichaPresets.glassWeatherBriefing,
            FichaPresets.glassRoHealthReadiness,
            FichaPresets.lockScreenFocus,
            FichaPresets.weeklyMetricsChart
        ]

        for preset in samplePresets {
            for theme in FichaThemes.all {
                var themed = preset
                themed.theme = theme
                let resolved = WidgetThemeResolver.resolve(themed)

                XCTAssertEqual(resolved.background, theme.background)
                XCTAssertEqual(resolved.accentHex, theme.accentHex)
                let errors = validator.validate(resolved)
                XCTAssertTrue(
                    errors.isEmpty,
                    "Preset '\(preset.name)' with theme '\(theme.name)' failed validation: \(errors)"
                )
            }
        }
    }

    func testWidgetKitTimelinePlannerProducesValidMonotonicTimelinesForEveryPreset() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        for preset in FichaPresets.all {
            let data = FichaTimelinePlanner.sampleData(for: preset)
            let plan = FichaTimelinePlanner.planTimeline(
                for: preset,
                data: data,
                now: referenceDate,
                calendar: calendar
            )

            XCTAssertFalse(plan.entries.isEmpty, "Timeline for \(preset.name) must contain at least one entry")
            for index in 1..<plan.entries.count {
                XCTAssertGreaterThanOrEqual(
                    plan.entries[index].date,
                    plan.entries[index - 1].date,
                    "Timeline entries for \(preset.name) must be sorted chronologically"
                )
            }

            let minDelta = TimeInterval(FichaTimelinePlanner.minimumRefreshMinutes * 60)
            let maxDelta = FichaTimelinePlanner.maximumRefreshAnchorHorizonSeconds
                + TimeInterval(max(FichaTimelinePlanner.minimumRefreshMinutes, preset.refreshMinutes) * 60)
            let actualDelta = plan.nextRefresh.timeIntervalSince(referenceDate)

            XCTAssertGreaterThanOrEqual(
                actualDelta,
                minDelta - 1,
                "nextRefresh for \(preset.name) must respect 5-minute WidgetKit minimum"
            )
            XCTAssertLessThanOrEqual(
                actualDelta,
                maxDelta + 1,
                "nextRefresh for \(preset.name) must stay bounded within 24h anchor horizon"
            )
        }

        // Clock presets using {{date.time}} should emit calendar-aligned minute entries so clocks tick automatically.
        let clockPlan = FichaTimelinePlanner.planTimeline(
            for: FichaPresets.minimalClock,
            data: [:],
            now: referenceDate,
            calendar: calendar
        )
        XCTAssertGreaterThan(clockPlan.entries.count, 1, "Clock preset should pre-generate ticking minute entries")
    }

    @MainActor
    func testImageRendererMatrixCoversAllSevenFamiliesAndLiquidGlassThemes() throws {
        let matrix: [(WidgetDocument, WidgetFamilyKind, WidgetTheme?)] = [
            (FichaPresets.minimalClock, .small, FichaThemes.auroraGlass),
            (FichaPresets.retroSplitFlapClock, .medium, FichaThemes.obsidianMonoGlass),
            (FichaPresets.weeklyMetricsChart, .large, FichaThemes.swissEditorial),
            (FichaPresets.weeklyMetricsChart, .extraLarge, FichaThemes.clinicalCalm),
            (FichaPresets.lockScreenDailyGoal, .accessoryCircular, nil),
            (FichaPresets.lockScreenFocus, .accessoryRectangular, nil),
            (FichaPresets.lockScreenFocus, .accessoryInline, nil),
            (FichaPresets.glassWeatherBriefing, .medium, FichaThemes.amberGlass),
            (FichaPresets.glassYearHorizonRings, .medium, FichaThemes.roseQuartzGlass)
        ]

        for scheme in [ColorScheme.dark, ColorScheme.light] {
            for (baseDoc, family, theme) in matrix {
                var doc = baseDoc
                doc.theme = theme
                let size = family.previewSize
                let data = FichaTimelinePlanner.sampleData(for: doc)
                let view = FichaDocumentView(
                    document: doc,
                    family: family,
                    data: data,
                    images: [:],
                    now: FichaScreenshotConfig.fixedReferenceDate
                )
                .frame(width: size.width, height: size.height)
                .environment(\.colorScheme, scheme)

                let renderer = ImageRenderer(content: view)
                renderer.scale = 1.0
                let cgImage = try XCTUnwrap(
                    renderer.cgImage,
                    "ImageRenderer returned nil for \(doc.name) [\(family.rawValue), \(scheme)]"
                )
                XCTAssertEqual(cgImage.width, Int(size.width), "\(doc.name) width mismatch")
                XCTAssertEqual(cgImage.height, Int(size.height), "\(doc.name) height mismatch")
                XCTAssertGreaterThan(cgImage.bytesPerRow, 0)
            }
        }
    }
}
