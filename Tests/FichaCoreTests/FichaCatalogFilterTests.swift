import XCTest
@testable import FichaCore

final class FichaCatalogFilterTests: XCTestCase {
    func testCatalogIndexPrecomputesCapabilitiesAndCategoryCounts() {
        let index = FichaCatalogIndex.shared
        XCTAssertEqual(index.categoriesWithPresets.count, PresetCategory.allCases.count)
        XCTAssertEqual(index.countByCategory.values.reduce(0, +), FichaPresets.catalog.count)
        XCTAssertGreaterThanOrEqual(index.liquidGlassIDs.count, 15)
        XCTAssertFalse(index.interactiveIDs.isEmpty)
        XCTAssertGreaterThanOrEqual(index.multiFamilyIDs.count, 60)
        XCTAssertEqual(index.familyCountByID.count, FichaPresets.catalog.count)

        XCTAssertTrue(index.liquidGlassIDs.contains(FichaPresets.glassSystemPulse.id))
        XCTAssertTrue(index.interactiveIDs.contains(FichaPresets.glassFocusDashboard.id))
        XCTAssertFalse(index.interactiveIDs.contains(FichaPresets.minimalClock.id))
        XCTAssertTrue(index.multiFamilyIDs.contains(FichaPresets.glassSystemPulse.id))
        XCTAssertFalse(index.multiFamilyIDs.contains(FichaPresets.minimalClock.id))
    }

    func testFamilyFilterCoversAllCasesIncludingExtraLargeAndLockScreen() {
        for familyFilter in FichaFamilyFilter.allCases {
            XCTAssertFalse(familyFilter.title.isEmpty)
            XCTAssertFalse(familyFilter.shortTitle.isEmpty)

            var state = FichaCatalogFilter(selectedFamily: familyFilter)
            let matches = state.filter(FichaPresets.catalog, index: .shared)
            XCTAssertFalse(matches.isEmpty, "Family filter \(familyFilter.rawValue) should match at least one built-in preset")
            XCTAssertTrue(matches.allSatisfy { familyFilter.matches($0.document) })

            if familyFilter == .extraLarge {
                XCTAssertTrue(matches.contains { $0.document.id == FichaPresets.glassSystemPulse.id })
                for match in matches {
                    XCTAssertEqual(familyFilter.preferredFamily(for: match.document), .extraLarge)
                }
            } else if familyFilter == .lockScreen {
                for match in matches {
                    XCTAssertTrue(familyFilter.preferredFamily(for: match.document).isAccessory)
                }
            }

            if familyFilter != .all {
                XCTAssertTrue(state.hasActiveFilters)
                state.reset()
                XCTAssertFalse(state.hasActiveFilters)
                XCTAssertEqual(state.selectedFamily, .all)
            }
        }
    }

    func testCombinedLiquidGlassInteractiveCategoryAndSearchFilters() {
        let glassAndInteractive = FichaCatalogFilter(
            liquidGlassOnly: true,
            interactiveOnly: true
        ).filter(FichaPresets.catalog, index: .shared)
        XCTAssertFalse(glassAndInteractive.isEmpty)
        XCTAssertTrue(glassAndInteractive.allSatisfy {
            FichaCatalogFilter.isLiquidGlass($0.document) && FichaCatalogFilter.isInteractive($0.document)
        })

        let searchGlass = FichaCatalogFilter(
            searchText: "  readiness  ",
            selectedCategory: .interactiveHabits,
            selectedFamily: .medium,
            liquidGlassOnly: true
        ).filter(FichaPresets.catalog, index: .shared)
        XCTAssertEqual(searchGlass.map(\.document.id), [FichaPresets.glassRoHealthReadiness.id])

        // Filter works without a precomputed index too (e.g. for custom user entries).
        let customDoc = WidgetDocument(
            name: "Custom Interactive Glass",
            family: .extraLarge,
            background: .liquidGlass,
            root: WidgetNode(
                type: .button,
                systemName: "sparkles",
                label: "Tap",
                action: WidgetNodeAction(type: .refresh)
            )
        )
        let customEntry = PresetCatalogEntry(
            document: customDoc,
            category: .quickLaunchers,
            subtitle: "Custom studio dock",
            tags: ["studio"]
        )
        let customMatches = FichaCatalogFilter(
            searchText: "studio",
            selectedFamily: .extraLarge,
            liquidGlassOnly: true,
            interactiveOnly: true
        ).filter([customEntry])
        XCTAssertEqual(customMatches.map(\.id), [customDoc.id])
    }

    func testSortOrdersAndQuickStatsAcrossCatalog() {
        let index = FichaCatalogIndex.shared

        // Featured preserves exact catalog ordering.
        let featured = FichaCatalogFilter(sortOrder: .featured).filter(FichaPresets.catalog, index: index)
        XCTAssertEqual(featured.map(\.id), FichaPresets.catalog.map(\.id))

        // Liquid Glass First places every Liquid Glass preset ahead of non-glass presets.
        let glassFirst = FichaCatalogFilter(sortOrder: .liquidGlassFirst).filter(FichaPresets.catalog, index: index)
        XCTAssertEqual(glassFirst.count, FichaPresets.catalog.count)
        let firstNonGlass = glassFirst.firstIndex { !index.liquidGlassIDs.contains($0.id) }
        if let firstNonGlass {
            XCTAssertEqual(firstNonGlass, index.liquidGlassIDs.count)
            XCTAssertTrue(glassFirst[firstNonGlass...].allSatisfy { !index.liquidGlassIDs.contains($0.id) })
        }

        // Most Flexible sorts non-increasing by supported family count.
        var flexibleFilter = FichaCatalogFilter(sortOrder: .mostFlexible)
        XCTAssertTrue(flexibleFilter.hasActiveFilters)
        let mostFlexible = flexibleFilter.filter(FichaPresets.catalog, index: index)
        for i in 1..<mostFlexible.count {
            let prev = index.familyCountByID[mostFlexible[i - 1].id] ?? 1
            let curr = index.familyCountByID[mostFlexible[i].id] ?? 1
            XCTAssertGreaterThanOrEqual(prev, curr)
        }
        flexibleFilter.reset()
        XCTAssertEqual(flexibleFilter.sortOrder, .featured)
        XCTAssertFalse(flexibleFilter.hasActiveFilters)

        // Alphabetical sorts case-insensitively by preset name.
        let alphabetical = FichaCatalogFilter(sortOrder: .alphabetical).filter(FichaPresets.catalog, index: index)
        for i in 1..<alphabetical.count {
            XCTAssertNotEqual(
                alphabetical[i - 1].name.localizedCaseInsensitiveCompare(alphabetical[i].name),
                .orderedDescending
            )
        }

        // Quick stats match catalog counts with and without precomputed index.
        let statsIndexed = FichaCatalogFilter.quickStats(for: FichaPresets.catalog, index: index)
        let statsDirect = FichaCatalogFilter.quickStats(for: FichaPresets.catalog, index: nil)
        XCTAssertEqual(statsIndexed, statsDirect)
        XCTAssertEqual(statsIndexed.total, FichaPresets.catalog.count)
        XCTAssertEqual(statsIndexed.liquidGlass, index.liquidGlassIDs.count)
        XCTAssertEqual(statsIndexed.interactive, index.interactiveIDs.count)
        XCTAssertEqual(statsIndexed.multiFamily, index.multiFamilyIDs.count)
        XCTAssertGreaterThan(statsIndexed.extraLarge, 0)
        XCTAssertGreaterThan(statsIndexed.lockScreen, 0)
    }
}
