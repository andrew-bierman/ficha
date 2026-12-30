import XCTest
import SwiftUI
@testable import FichaCore

final class FichaWidgetKitEndToEndTests: XCTestCase {
    private let referenceDate = FichaScreenshotConfig.fixedReferenceDate

    func testEveryEntriesPathPresetProducesOrderedMultiEntryTimeline() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        let rotatingPresets = FichaPresets.all.filter {
            !($0.entriesPath ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        XCTAssertGreaterThanOrEqual(rotatingPresets.count, 2, "Catalog should ship multiple rotating multi-entry presets")

        for preset in rotatingPresets {
            let data = FichaTimelinePlanner.sampleData(for: preset)
            let plan = FichaTimelinePlanner.planTimeline(
                for: preset,
                data: data,
                now: referenceDate,
                calendar: calendar
            )
            XCTAssertGreaterThan(
                plan.entries.count,
                1,
                "Multi-entry preset \(preset.name) should produce > 1 timeline entry"
            )
            for idx in 1..<plan.entries.count {
                XCTAssertGreaterThanOrEqual(
                    plan.entries[idx].date,
                    plan.entries[idx - 1].date,
                    "Timeline dates for \(preset.name) must be monotonic"
                )
            }
        }
    }

    @MainActor
    func testEveryInteractivePresetHasValidStateKeysAndRendersMutatedState() throws {
        let interactivePresets = FichaPresets.all.filter(FichaCatalogFilter.isInteractive)
        XCTAssertGreaterThanOrEqual(interactivePresets.count, 10)

        var allKeys = Set<String>()
        for preset in interactivePresets {
            let keys = collectStateKeys(in: preset)
            for key in keys {
                XCTAssertNotNil(
                    FichaStateStore.sanitizedKey(key),
                    "Preset \(preset.name) uses invalid stateKey '\(key)'"
                )
                allKeys.insert(key)
            }
        }
        XCTAssertFalse(allKeys.isEmpty)

        var mutatedState: [String: Any] = [:]
        for key in allKeys {
            mutatedState[key] = 7
        }

        // Render representative interactive Liquid Glass & standard presets with mutated live state.
        let renderTargets: [(WidgetDocument, WidgetFamilyKind)] = [
            (FichaPresets.interactiveHabitCounter, .small),
            (FichaPresets.glassFocusDashboard, .medium),
            (FichaPresets.glassHydrationMedication, .medium),
            (FichaPresets.glassSmartHomeControl, .medium),
            (FichaPresets.glassHabitStreakMatrix, .medium)
        ]
        for (doc, family) in renderTargets {
            var data = FichaTimelinePlanner.sampleData(for: doc)
            data["state"] = mutatedState
            let size = family.previewSize
            let view = FichaDocumentView(
                document: doc,
                family: family,
                data: data,
                images: [:],
                now: referenceDate
            )
            .frame(width: size.width, height: size.height)

            let renderer = ImageRenderer(content: view)
            renderer.scale = 1.0
            let cgImage = try XCTUnwrap(
                renderer.cgImage,
                "Failed to render interactive preset \(doc.name) with mutated state"
            )
            XCTAssertEqual(cgImage.width, Int(size.width))
            XCTAssertEqual(cgImage.height, Int(size.height))
        }
    }

    func testWidgetKitEntityQueryWorkflowCoversSavedFallbackSearchAndFamilyResolution() {
        // Fresh install fallback (empty saved store) exposes the entire built-in catalog.
        let fallbackDocs = FichaTimelinePlanner.availableDocuments(savedDocuments: [])
        XCTAssertEqual(fallbackDocs.count, FichaPresets.all.count)

        // Entity lookup preserves requested order, deduplicates IDs, and prefers saved documents.
        var customized = FichaPresets.glassSystemPulse
        customized.name = "My Custom Pulse"
        let requestedIDs = [
            FichaPresets.glassSystemPulse.id,
            FichaPresets.glassWeatherBriefing.id,
            FichaPresets.glassSystemPulse.id
        ]
        let fetched = FichaTimelinePlanner.documents(
            for: requestedIDs,
            savedDocuments: [customized]
        )
        XCTAssertEqual(fetched.map(\.id), [FichaPresets.glassSystemPulse.id, FichaPresets.glassWeatherBriefing.id])
        XCTAssertEqual(fetched.first?.name, "My Custom Pulse")

        // EntityStringQuery searches across names, family display names, categories, and tags.
        for query in ["Liquid Glass", "Extra Large", "Lock Screen", "Weather"] {
            let matches = FichaTimelinePlanner.searchableDocuments(matching: query, savedDocuments: [])
            XCTAssertFalse(matches.isEmpty, "WidgetKit search query '\(query)' should match presets")
        }

        // Every WidgetKit family resolves to a valid preset that natively supports that family.
        for family in WidgetFamilyKind.allCases {
            let resolved = FichaTimelinePlanner.resolveDocument(
                selectedID: nil,
                family: family,
                savedDocuments: []
            )
            XCTAssertTrue(
                FichaTimelinePlanner.supportsFamily(resolved, family: family),
                "resolveDocument(family: .\(family.rawValue)) returned \(resolved.name) which does not support \(family.rawValue)"
            )
            XCTAssertFalse(FichaTimelinePlanner.entitySubtitle(for: resolved).isEmpty)
        }
    }

    private func collectStateKeys(in document: WidgetDocument) -> [String] {
        var keys: [String] = []
        func visit(_ node: WidgetNode) {
            if let k = node.stateKey { keys.append(k) }
            if let k = node.action?.stateKey { keys.append(k) }
            for child in node.children ?? [] {
                visit(child)
            }
        }
        visit(document.root)
        for layout in (document.familyLayouts ?? [:]).values {
            visit(layout)
        }
        return keys
    }
}
