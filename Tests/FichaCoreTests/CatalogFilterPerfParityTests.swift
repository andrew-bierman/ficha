import XCTest
@testable import FichaCore

final class CatalogFilterPerfParityTests: XCTestCase {
    func testFamilyFilterMatchesAndPreferredFamilyParityAcrossFullCatalog() {
        for entry in FichaPresets.catalog {
            let doc = entry.document
            let expectedFamilies = FichaTimelinePlanner.supportedFamilies(for: doc)

            XCTAssertEqual(FichaCatalogFilter.supportedFamilyCount(for: doc), expectedFamilies.count)

            for filter in FichaFamilyFilter.allCases {
                let expectedMatch: Bool
                let expectedPreferred: WidgetFamilyKind
                switch filter {
                case .all:
                    expectedMatch = true
                    expectedPreferred = doc.family
                case .small:
                    expectedMatch = expectedFamilies.contains(.small)
                    expectedPreferred = expectedMatch ? .small : doc.family
                case .medium:
                    expectedMatch = expectedFamilies.contains(.medium)
                    expectedPreferred = expectedMatch ? .medium : doc.family
                case .large:
                    expectedMatch = expectedFamilies.contains(.large)
                    expectedPreferred = expectedMatch ? .large : doc.family
                case .extraLarge:
                    expectedMatch = expectedFamilies.contains(.extraLarge)
                    expectedPreferred = expectedMatch ? .extraLarge : doc.family
                case .lockScreen:
                    expectedMatch = expectedFamilies.contains(where: \.isAccessory)
                    expectedPreferred = expectedFamilies.first(where: \.isAccessory) ?? doc.family
                }

                XCTAssertEqual(
                    filter.matches(doc),
                    expectedMatch,
                    "matches mismatch for \(doc.name) / \(filter)"
                )
                XCTAssertEqual(
                    filter.preferredFamily(for: doc),
                    expectedPreferred,
                    "preferredFamily mismatch for \(doc.name) / \(filter)"
                )
            }
        }
    }

    func testLiquidGlassFirstPartitionPreservesRelativeOrder() {
        let index = FichaCatalogIndex.shared
        let filter = FichaCatalogFilter(sortOrder: .liquidGlassFirst)
        let sorted = filter.filter(FichaPresets.catalog, index: index)

        let expectedGlass = FichaPresets.catalog.filter { index.liquidGlassIDs.contains($0.document.id) }
        let expectedOther = FichaPresets.catalog.filter { !index.liquidGlassIDs.contains($0.document.id) }

        XCTAssertEqual(sorted.map(\.document.id), (expectedGlass + expectedOther).map(\.document.id))
    }

    func testSmartStackAdvisorCatalogParityWithSupportedFamilyCount() {
        let summary = FichaSmartStackAdvisor.analyzeCatalog(FichaPresets.all)
        XCTAssertEqual(summary.totalDocuments, FichaPresets.all.count)
        XCTAssertEqual(
            summary.optimalBudgetCount + summary.moderateBudgetCount + summary.aggressiveBudgetCount,
            summary.totalDocuments
        )
        for (doc, advice) in zip(FichaPresets.all, summary.advices) {
            XCTAssertEqual(advice.supportedFamilyCount, FichaTimelinePlanner.supportedFamilies(for: doc).count)
        }
    }
}
