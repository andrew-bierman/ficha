import XCTest
import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif
@testable import FichaCore

final class FichaWidgetKitTests: XCTestCase {
    private let referenceDate = Date(timeIntervalSince1970: 1_780_000_000)

    func testResolveDocumentPrefersSavedThenCatalogThenFamilyMatch() {
        let customID = UUID()
        let savedLarge = WidgetDocument(
            id: customID,
            name: "Custom Large",
            family: .large,
            root: WidgetNode(type: .text, text: "Custom")
        )

        // 1. Exact ID match in saved store wins.
        let exactSaved = FichaTimelinePlanner.resolveDocument(
            selectedID: customID,
            family: .small,
            savedDocuments: [savedLarge]
        )
        XCTAssertEqual(exactSaved.id, customID)

        // 2. Exact ID match in catalog resolves even when store is unseeded/empty.
        let exactCatalog = FichaTimelinePlanner.resolveDocument(
            selectedID: FichaPresets.glassWeatherBriefing.id,
            family: .small,
            savedDocuments: []
        )
        XCTAssertEqual(exactCatalog.id, FichaPresets.glassWeatherBriefing.id)

        // 3. Family match prefers saved document supporting target family.
        let savedFamilyMatch = FichaTimelinePlanner.resolveDocument(
            selectedID: nil,
            family: .large,
            savedDocuments: [savedLarge]
        )
        XCTAssertEqual(savedFamilyMatch.id, customID)

        // 4. Family match falls back to catalog for every WidgetFamilyKind when store lacks a match.
        for family in WidgetFamilyKind.allCases {
            let resolved = FichaTimelinePlanner.resolveDocument(
                selectedID: nil,
                family: family,
                savedDocuments: []
            )
            XCTAssertTrue(
                FichaTimelinePlanner.supportsFamily(resolved, family: family),
                "Expected catalog fallback for \(family.rawValue), got \(resolved.name)"
            )
        }

        // 5. Completely empty saved + catalog falls back to minimalClock.
        let ultimateFallback = FichaTimelinePlanner.resolveDocument(
            selectedID: UUID(),
            family: .medium,
            savedDocuments: [],
            fallbackCatalog: []
        )
        XCTAssertEqual(ultimateFallback.id, FichaPresets.minimalClock.id)
    }

    func testSupportedFamiliesAndEntitySubtitleFormatting() {
        XCTAssertEqual(
            FichaTimelinePlanner.supportedFamilies(for: FichaPresets.minimalClock),
            [.small]
        )
        XCTAssertEqual(FichaTimelinePlanner.entitySubtitle(for: FichaPresets.minimalClock), "Small")

        let twoSizeDoc = WidgetDocument(
            name: "Two Sizes",
            family: .small,
            root: WidgetNode(type: .text, text: "S"),
            familyLayouts: [.medium: WidgetNode(type: .text, text: "M")]
        )
        XCTAssertEqual(FichaTimelinePlanner.supportedFamilies(for: twoSizeDoc), [.small, .medium])
        XCTAssertEqual(FichaTimelinePlanner.entitySubtitle(for: twoSizeDoc), "Small · +1 size")

        let multiGlass = FichaPresets.glassSystemPulse
        XCTAssertEqual(
            FichaTimelinePlanner.supportedFamilies(for: multiGlass),
            [.medium, .small, .large, .extraLarge]
        )
        XCTAssertEqual(FichaTimelinePlanner.entitySubtitle(for: multiGlass), "Medium · +3 sizes")
    }

    func testDocumentsLookupAndSearchableFilteringWithEmptyStoreFallback() {
        // Empty store falls back to full built-in preset catalog so WidgetKit picker is never empty.
        let fallbackPool = FichaTimelinePlanner.availableDocuments(savedDocuments: [])
        XCTAssertEqual(fallbackPool.count, FichaPresets.all.count)

        // IDs preserve requested order, resolve across saved + catalog, and deduplicate.
        let custom = WidgetDocument(name: "My Custom Pulse", family: .small, root: WidgetNode(type: .text, text: "Hi"))
        let ids = [FichaPresets.minimalClock.id, custom.id, FichaPresets.minimalClock.id, UUID()]
        let resolved = FichaTimelinePlanner.documents(for: ids, savedDocuments: [custom])
        XCTAssertEqual(resolved.map(\.id), [FichaPresets.minimalClock.id, custom.id])

        // Empty query returns entire pool.
        XCTAssertEqual(
            FichaTimelinePlanner.searchableDocuments(matching: "   ", savedDocuments: []).count,
            FichaPresets.all.count
        )

        // Search by name matches saved widgets.
        let customMatches = FichaTimelinePlanner.searchableDocuments(
            matching: "custom pulse",
            savedDocuments: [custom]
        )
        XCTAssertEqual(customMatches.map(\.id), [custom.id])

        // Search by catalog category/tag matches built-in presets.
        let glassMatches = FichaTimelinePlanner.searchableDocuments(
            matching: "liquid glass",
            savedDocuments: []
        )
        XCTAssertGreaterThanOrEqual(glassMatches.count, 3)

        // Search by family displayName matches Lock Screen presets.
        let lockMatches = FichaTimelinePlanner.searchableDocuments(
            matching: "Lock Circular",
            savedDocuments: []
        )
        XCTAssertFalse(lockMatches.isEmpty)
        XCTAssertTrue(lockMatches.allSatisfy {
            FichaTimelinePlanner.supportsFamily($0, family: .accessoryCircular)
        })

        // Unknown query returns empty.
        XCTAssertTrue(
            FichaTimelinePlanner.searchableDocuments(matching: "zzz-no-such-widget-999", savedDocuments: []).isEmpty
        )
        let sampleData = FichaTimelinePlanner.sampleData(for: FichaPresets.glassWeatherBriefing)
        XCTAssertEqual(sampleData["city"] as? String, "Denver")
        XCTAssertNil(sampleData["state"])
        XCTAssertTrue(FichaTimelinePlanner.sampleData(for: FichaPresets.minimalClock).isEmpty)
    }

    func testPlanTimelineEnforcesMinimumRefreshAnd24HourAnchorHorizon() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        // 1. Sub-minimum refreshMinutes (e.g. 1) is clamped up to 5 minutes.
        let fastDoc = WidgetDocument(
            name: "Fast",
            refreshMinutes: 1,
            root: WidgetNode(type: .text, text: "Now")
        )
        let fastPlan = FichaTimelinePlanner.planTimeline(
            for: fastDoc,
            data: [:],
            now: referenceDate,
            calendar: calendar
        )
        XCTAssertEqual(fastPlan.entries.count, 1)
        XCTAssertEqual(fastPlan.entries[0].date, referenceDate)
        XCTAssertEqual(fastPlan.nextRefresh.timeIntervalSince(referenceDate), 5 * 60, accuracy: 0.5)

        // 2. Far-future timeline entry cannot freeze widget reloads beyond 24h + refreshMinutes.
        let futureDate = referenceDate.addingTimeInterval(10 * 24 * 60 * 60)
        let farFutureDoc = WidgetDocument(
            name: "Future Timeline",
            refreshMinutes: 30,
            root: WidgetNode(type: .text, text: "{{title}}"),
            entriesPath: "slots"
        )
        let farFuturePayload: [String: Any] = [
            "slots": [
                ["date": futureDate.timeIntervalSince1970, "title": "Next Week"]
            ]
        ]
        let clampedPlan = FichaTimelinePlanner.planTimeline(
            for: farFutureDoc,
            data: farFuturePayload,
            now: referenceDate,
            calendar: calendar
        )
        // Future-only timeline prepends an immediate `now` entry plus the scheduled future entry.
        XCTAssertEqual(clampedPlan.entries.count, 2)
        XCTAssertEqual(clampedPlan.entries[0].date, referenceDate)
        XCTAssertEqual(clampedPlan.entries[1].date.timeIntervalSince1970, futureDate.timeIntervalSince1970, accuracy: 0.5)
        let expectedMaxRefresh = FichaTimelinePlanner.maximumRefreshAnchorHorizonSeconds + 30 * 60
        XCTAssertEqual(clampedPlan.nextRefresh.timeIntervalSince(referenceDate), expectedMaxRefresh, accuracy: 0.5)

        // 3. Past-only entries anchor refresh from `now`, not in the past.
        let pastDate = referenceDate.addingTimeInterval(-3 * 3600)
        let pastPayload: [String: Any] = [
            "slots": [
                ["date": pastDate.timeIntervalSince1970, "title": "Earlier"]
            ]
        ]
        let pastPlan = FichaTimelinePlanner.planTimeline(
            for: farFutureDoc,
            data: pastPayload,
            now: referenceDate,
            calendar: calendar
        )
        XCTAssertEqual(pastPlan.nextRefresh.timeIntervalSince(referenceDate), 30 * 60, accuracy: 0.5)
    }

    func testResolveRelevanceGuardsNonFiniteNegativeAndClampsDuration() {
        let valid = WidgetDocument(
            name: "Relevant",
            root: WidgetNode(type: .text, text: "Hi"),
            relevance: WidgetRelevance(score: 85.5, durationMinutes: 45)
        )
        let spec = FichaTimelinePlanner.resolveRelevance(for: valid)
        XCTAssertEqual(spec, FichaRelevanceSpec(score: 85.5, duration: 45 * 60))

        let defaultDuration = WidgetDocument(
            name: "Default Duration",
            root: WidgetNode(type: .text, text: "Hi"),
            relevance: WidgetRelevance(score: 10, durationMinutes: nil)
        )
        XCTAssertEqual(FichaTimelinePlanner.resolveRelevance(for: defaultDuration)?.duration, 60 * 60)

        let negativeDuration = WidgetDocument(
            name: "Neg Duration",
            root: WidgetNode(type: .text, text: "Hi"),
            relevance: WidgetRelevance(score: 10, durationMinutes: -30)
        )
        XCTAssertEqual(FichaTimelinePlanner.resolveRelevance(for: negativeDuration)?.duration, 0)

        let hugeDuration = WidgetDocument(
            name: "Huge Duration",
            root: WidgetNode(type: .text, text: "Hi"),
            relevance: WidgetRelevance(score: 10, durationMinutes: 999_999)
        )
        XCTAssertEqual(
            FichaTimelinePlanner.resolveRelevance(for: hugeDuration)?.duration,
            TimeInterval(FichaRelevanceSpec.maxDurationMinutes * 60)
        )

        for badScore in [Double.nan, Double.infinity, -Double.infinity, -1.0] {
            let invalid = WidgetDocument(
                name: "Bad Score",
                root: WidgetNode(type: .text, text: "Hi"),
                relevance: WidgetRelevance(score: badScore, durationMinutes: 30)
            )
            XCTAssertNil(FichaTimelinePlanner.resolveRelevance(for: invalid), "Score \(badScore) should be rejected")
        }
    }

    #if canImport(WidgetKit)
    func testWidgetKitFamilyMappingCoversSupportedFamilies() {
        XCTAssertEqual(FichaTimelinePlanner.familyKind(for: .systemSmall), .small)
        XCTAssertEqual(FichaTimelinePlanner.familyKind(for: .systemMedium), .medium)
        XCTAssertEqual(FichaTimelinePlanner.familyKind(for: .systemLarge), .large)
        XCTAssertEqual(FichaTimelinePlanner.familyKind(for: .systemExtraLarge), .extraLarge)
        #if os(iOS)
        XCTAssertEqual(FichaTimelinePlanner.familyKind(for: .accessoryCircular), .accessoryCircular)
        XCTAssertEqual(FichaTimelinePlanner.familyKind(for: .accessoryRectangular), .accessoryRectangular)
        XCTAssertEqual(FichaTimelinePlanner.familyKind(for: .accessoryInline), .accessoryInline)
        XCTAssertEqual(FichaTimelinePlanner.supportedWidgetKitFamilies.count, 7)
        #else
        XCTAssertEqual(FichaTimelinePlanner.supportedWidgetKitFamilies.count, 4)
        #endif
    }
    #endif

    @MainActor
    func testImageRendererProducesExactDimensionsAcrossWidgetFamilies() throws {
        let cases: [(WidgetDocument, WidgetFamilyKind)] = [
            (FichaPresets.minimalClock, .small),
            (FichaPresets.retroSplitFlapClock, .medium),
            (FichaPresets.weeklyMetricsChart, .large),
            (FichaPresets.weeklyMetricsChart, .extraLarge),
            (FichaPresets.lockScreenDailyGoal, .accessoryCircular),
            (FichaPresets.lockScreenFocus, .accessoryRectangular),
            (FichaPresets.lockScreenFocus, .accessoryInline)
        ]

        for scheme in [ColorScheme.dark, ColorScheme.light] {
            for (document, family) in cases {
                let size = family.previewSize
                let data = FichaHeroCollageCatalog.sampleData(for: document)
                let view = FichaDocumentView(
                    document: document,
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
                    "ImageRenderer returned nil for \(document.name) [\(family.rawValue), \(scheme)]"
                )
                XCTAssertEqual(cgImage.width, Int(size.width), "\(document.name) [\(family.rawValue)] width mismatch")
                XCTAssertEqual(cgImage.height, Int(size.height), "\(document.name) [\(family.rawValue)] height mismatch")
            }
        }
    }

    @MainActor
    func testImageRendererCoversLiquidGlassGaugesChartsAndInteractiveControls() throws {
        let glassDocs: [(WidgetDocument, WidgetFamilyKind)] = [
            (FichaPresets.glassSystemPulse, .small),
            (FichaPresets.glassSystemPulse, .medium),
            (FichaPresets.glassFocusDashboard, .medium),
            (FichaPresets.glassWeatherBriefing, .medium),
            (FichaPresets.glassRoHealthReadiness, .medium)
        ]

        for (document, family) in glassDocs {
            let size = family.previewSize
            let view = FichaDocumentView(
                document: document,
                family: family,
                data: FichaTimelinePlanner.sampleData(for: document),
                images: [:],
                now: referenceDate
            )
            .frame(width: size.width, height: size.height)

            let renderer = ImageRenderer(content: view)
            renderer.scale = 1.0
            let cgImage = try XCTUnwrap(
                renderer.cgImage,
                "ImageRenderer returned nil for Liquid Glass \(document.name) [\(family.rawValue)]"
            )
            XCTAssertEqual(cgImage.width, Int(size.width))
            XCTAssertEqual(cgImage.height, Int(size.height))
        }
    }
}
