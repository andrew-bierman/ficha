import XCTest
@testable import FichaCore

final class FichaPresetsTests: XCTestCase {
    private let expectedPresetCount = 33

    func testAllPresetsValidateAndRoundTripJSON() throws {
        XCTAssertEqual(FichaPresets.all.count, expectedPresetCount)
        let validator = FichaValidator()
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        for preset in FichaPresets.all {
            let errors = validator.validate(preset)
            XCTAssertTrue(errors.isEmpty, "Preset \(preset.name) had errors: \(errors)")

            let data = try encoder.encode(preset)
            let json = String(decoding: data, as: UTF8.self)
            let result = validator.validateJSON(json)
            switch result {
            case .success(let decoded):
                XCTAssertEqual(decoded.id, preset.id)
                XCTAssertEqual(decoded.name, preset.name)
                XCTAssertEqual(decoded.family, preset.family)
                XCTAssertEqual(decoded.refreshMinutes, preset.refreshMinutes)
                XCTAssertEqual(decoded.accentHex, preset.accentHex)
                XCTAssertEqual(decoded.background, preset.background)
                XCTAssertEqual(decoded.dataSource, preset.dataSource)
                XCTAssertEqual(decoded.root, preset.root)
                XCTAssertEqual(decoded.familyLayouts, preset.familyLayouts)
                XCTAssertEqual(decoded.widgetURL, preset.widgetURL)
                XCTAssertEqual(decoded.entriesPath, preset.entriesPath)
                XCTAssertEqual(decoded.relevance, preset.relevance)
            case .failure(let failure):
                XCTFail("Preset \(preset.name) failed JSON round-trip: \(failure.errors)")
            }

            let decoded = try decoder.decode(WidgetDocument.self, from: data)
            XCTAssertEqual(decoded.root, preset.root, "Preset \(preset.name) root node changed after JSON round-trip")
            XCTAssertEqual(decoded.familyLayouts, preset.familyLayouts, "Preset \(preset.name) familyLayouts changed after JSON round-trip")
        }
    }

    func testCatalogCountUniqueIdentifiersAndCategoryMetadata() {
        XCTAssertEqual(FichaPresets.catalog.count, expectedPresetCount)
        XCTAssertEqual(FichaPresets.all.count, expectedPresetCount)

        let documentIDs = FichaPresets.all.map(\.id)
        XCTAssertEqual(Set(documentIDs).count, documentIDs.count, "Preset UUIDs must be unique")
        let catalogIDs = FichaPresets.catalog.map(\.id)
        XCTAssertEqual(Set(catalogIDs).count, catalogIDs.count, "Catalog entry IDs must be unique")
        XCTAssertEqual(Set(catalogIDs), Set(documentIDs))
        XCTAssertEqual(FichaPresets.catalog.map(\.document), FichaPresets.all)

        let names = FichaPresets.all.map(\.name)
        XCTAssertEqual(Set(names).count, names.count, "Preset names must be unique")

        for entry in FichaPresets.catalog {
            XCTAssertFalse(entry.subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(entry.name) needs a subtitle")
            XCTAssertFalse(entry.tags.isEmpty, "\(entry.name) needs search tags")
            XCTAssertTrue(entry.searchableText.contains(entry.name.lowercased()), "\(entry.name) should be searchable by name")
            XCTAssertTrue(entry.searchableText.contains(entry.category.title.lowercased()))
        }
    }

    func testEveryCategoryIsPopulatedWithExpectedDistribution() {
        XCTAssertEqual(PresetCategory.allCases.count, 9)
        let expected: [PresetCategory: Int] = [
            .clocksTime: 4,
            .countdownsProgress: 4,
            .interactiveHabits: 5,
            .quickLaunchers: 4,
            .developerDashboards: 5,
            .weatherEnvironment: 3,
            .financeMarkets: 3,
            .quotesNotesPhotos: 3,
            .lockScreenStandBy: 2
        ]

        for category in PresetCategory.allCases {
            let entries = FichaPresets.entries(for: category)
            XCTAssertFalse(entries.isEmpty, "\(category.rawValue) should not be empty")
            XCTAssertEqual(entries.count, expected[category, default: 0], "\(category.rawValue) count mismatch")
            XCTAssertTrue(entries.allSatisfy { $0.category == category })
            XCTAssertFalse(category.title.isEmpty)
            XCTAssertFalse(category.systemImage.isEmpty)
            XCTAssertEqual(category.displayName, category.title)
        }

        let catalogByCategory = Dictionary(grouping: FichaPresets.catalog, by: \.category)
        XCTAssertEqual(catalogByCategory.count, PresetCategory.allCases.count)
        for category in PresetCategory.allCases {
            XCTAssertEqual(catalogByCategory[category]?.count ?? 0, expected[category, default: 0], "Catalog \(category.rawValue) count mismatch")
        }
    }

    func testLegacyPresetUUIDsRemainStable() {
        let legacy: [(String, String)] = [
            ("11111111-1111-1111-1111-111111111101", "Minimal Clock"),
            ("11111111-1111-1111-1111-111111111102", "API Metric Card"),
            ("11111111-1111-1111-1111-111111111103", "Launch Countdown"),
            ("11111111-1111-1111-1111-111111111104", "Sparkline Monitor"),
            ("11111111-1111-1111-1111-111111111105", "Daily Focus"),
            ("11111111-1111-1111-1111-111111111106", "Interactive Habit Counter (Hydration)"),
            ("11111111-1111-1111-1111-111111111107", "Lock Screen Focus"),
            ("11111111-1111-1111-1111-111111111108", "Live Launch Timer"),
            ("11111111-1111-1111-1111-111111111109", "Weekly Metrics & Grid")
        ]
        let byID = Dictionary(uniqueKeysWithValues: FichaPresets.all.map { ($0.id, $0) })
        for (rawID, expectedName) in legacy {
            let id = UUID(uuidString: rawID)!
            XCTAssertEqual(byID[id]?.name, expectedName, "Legacy preset \(rawID) should remain stable")
        }
    }

    func testDataBackedPresetsCarryOfflineSampleJSON() throws {
        var remoteBackedCount = 0
        for preset in FichaPresets.all {
            guard let source = preset.dataSource else { continue }
            let sample = try XCTUnwrap(source.sampleJSON, "Preset \(preset.name) must include offline sampleJSON")
            XCTAssertFalse(sample.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "Preset \(preset.name) sampleJSON is empty")
            let data = try XCTUnwrap(sample.data(using: .utf8))
            XCTAssertNoThrow(try JSONSerialization.jsonObject(with: data), "Preset \(preset.name) sampleJSON must be valid JSON")
            if let url = source.url, !url.isEmpty {
                remoteBackedCount += 1
                XCTAssertTrue(url.hasPrefix("https://"), "Preset \(preset.name) remote URL must be HTTPS")
            }
        }
        XCTAssertGreaterThanOrEqual(remoteBackedCount, 6, "Catalog should include remote-backed presets with offline samples")
    }

    func testCatalogMetadataDoesNotEnterWidgetDocumentJSON() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let allowedKeys: Set<String> = [
            "id", "name", "family", "refreshMinutes", "accentHex", "background", "dataSource",
            "root", "familyLayouts", "widgetURL", "entriesPath", "relevance", "updatedAt"
        ]

        for entry in FichaPresets.catalog {
            let data = try encoder.encode(entry.document)
            let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
            XCTAssertTrue(Set(object.keys).isSubset(of: allowedKeys), "\(entry.name) encoded unexpected top-level keys: \(object.keys)")
            XCTAssertNil(object["category"])
            XCTAssertNil(object["subtitle"])
            XCTAssertNil(object["tags"])
            XCTAssertNotNil(object["id"])
            XCTAssertNotNil(object["root"])
        }
    }

    func testGaugeStyleCodableRoundTripAndAllStylesAppearInPresets() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        for style in WidgetGaugeStyle.allCases {
            let data = try encoder.encode(style)
            XCTAssertEqual(try decoder.decode(WidgetGaugeStyle.self, from: data), style)
        }

        for style in WidgetGaugeStyle.allCases {
            let gauge = WidgetNode(
                type: .gauge,
                label: "Test Gauge",
                value: 0.5,
                minValue: 0,
                maxValue: 1,
                gaugeStyle: style
            )
            let document = WidgetDocument(
                name: "Gauge \(style.rawValue)",
                root: WidgetNode(type: .vstack, children: [gauge])
            )
            let data = try encoder.encode(document)
            let json = String(decoding: data, as: UTF8.self)
            XCTAssertTrue(json.contains("\"gaugeStyle\":\"\(style.rawValue)\""), "gaugeStyle key should encode as \(style.rawValue)")
            let decoded = try decoder.decode(WidgetDocument.self, from: data)
            XCTAssertEqual(decoded.root.children?.first?.gaugeStyle, style)
        }

        var stylesUsed = Set<WidgetGaugeStyle>()
        for preset in FichaPresets.all {
            for node in allNodes(in: preset) where node.type == .gauge {
                let style = try XCTUnwrap(node.gaugeStyle, "Gauge in \(preset.name) must declare gaugeStyle")
                stylesUsed.insert(style)
            }
        }
        XCTAssertEqual(stylesUsed, Set(WidgetGaugeStyle.allCases), "Presets should exercise linear, circular and circularCapacity gauges")
    }

    func testDateProgressTokensAreUsedWhereRelevantAndResolveInRange() throws {
        func progressTokens(in preset: WidgetDocument) -> Set<String> {
            let candidates = ["date.dayProgress", "date.monthProgress", "date.yearProgress"]
            var found = Set<String>()
            for node in allNodes(in: preset) {
                let texts = [node.text, node.label, node.valueTemplate, node.targetDate].compactMap { $0 }
                for text in texts {
                    for token in candidates where text.contains("{{\(token)}}") {
                        found.insert(token)
                    }
                }
            }
            return found
        }

        let expectations: [(WidgetDocument, Set<String>)] = [
            (FichaPresets.yearQuarterMonthProgress, ["date.dayProgress", "date.monthProgress", "date.yearProgress"]),
            (FichaPresets.retroSplitFlapClock, []),
            (FichaPresets.lockScreenDailyGoal, [])
        ]
        for (preset, required) in expectations {
            let actual = progressTokens(in: preset)
            for token in required {
                XCTAssertTrue(actual.contains(token), "\(preset.name) should use {{\(token)}}")
            }
        }

        // Countdown tokens should be exercised by the countdown-themed presets.
        let countdownPresets = [
            FichaPresets.tripCountdownHero,
            FichaPresets.lockScreenDailyGoal
        ]
        for preset in countdownPresets {
            let hasCountdown = allNodes(in: preset).contains { node in
                [node.text, node.label, node.valueTemplate, node.targetDate]
                    .compactMap { $0 }
                    .contains { $0.contains("{{countdown.") }
            }
            XCTAssertTrue(hasCountdown, "\(preset.name) should use a countdown token")
        }

        let engine = FichaTemplateEngine()
        var components = DateComponents()
        components.year = 2026
        components.month = 7
        components.day = 2
        components.hour = 12
        components.minute = 0
        components.second = 0
        components.timeZone = TimeZone(secondsFromGMT: 0)
        let date = try XCTUnwrap(Calendar(identifier: .gregorian).date(from: components))
        for token in ["date.dayProgress", "date.monthProgress", "date.yearProgress"] {
            let rendered = engine.render("{{\(token)}}", data: [:], now: date)
            let value = try XCTUnwrap(Double(rendered), "\(token) should render a numeric progress value, got \(rendered)")
            XCTAssertGreaterThanOrEqual(value, 0, "\(token) should be >= 0")
            XCTAssertLessThanOrEqual(value, 1, "\(token) should be <= 1")
        }
    }

    func testLockScreenAndStandByPresetsAreMultiFamilyAndAccentable() {
        let entries = FichaPresets.entries(for: .lockScreenStandBy)
        XCTAssertGreaterThanOrEqual(entries.count, 2)
        for entry in entries {
            let layouts = entry.document.familyLayouts ?? [:]
            XCTAssertFalse(layouts.isEmpty, "\(entry.name) must define familyLayouts")
            XCTAssertTrue(
                layouts.keys.contains(.accessoryRectangular) || layouts.keys.contains(.accessoryCircular) || layouts.keys.contains(.accessoryInline),
                "\(entry.name) familyLayouts should cover Lock Screen families"
            )
            let nodes = allNodes(in: entry.document)
            XCTAssertTrue(
                nodes.contains { $0.modifiers?.accentable == true },
                "\(entry.name) must mark accentable styling"
            )
        }

        XCTAssertEqual(FichaPresets.lockScreenDailyGoal.family, .accessoryCircular)
        XCTAssertNotNil(FichaPresets.lockScreenDailyGoal.familyLayouts?[.accessoryRectangular])
        XCTAssertNotNil(FichaPresets.lockScreenDailyGoal.familyLayouts?[.accessoryInline])

        let goalTexts = allNodes(in: FichaPresets.lockScreenDailyGoal).compactMap(\.text)
        XCTAssertTrue(goalTexts.contains { $0.contains("{{state.water_cups") }, "Lock Screen goal should use live water count state")
        XCTAssertTrue(goalTexts.contains { $0.contains("{{countdown.") }, "Lock Screen goal should include a countdown")
    }

    func testMultiFamilyFamilyLayoutsAndEditorialRotation() {
        XCTAssertEqual(FichaPresets.interactiveDailyChecklist.family, .medium)
        XCTAssertNotNil(FichaPresets.interactiveDailyChecklist.familyLayouts?[.large])

        for preset in [
            FichaPresets.moodEnergyCheckIn,
            FichaPresets.appShortcutDock,
            FichaPresets.liveWeatherCard,
            FichaPresets.marketTickerSparkline,
            FichaPresets.editorialQuoteCard,
            FichaPresets.pinnedStickyNote,
            FichaPresets.framedPhotoCaption
        ] {
            XCTAssertEqual(preset.family, .small, "\(preset.name) should root in small")
            XCTAssertNotNil(preset.familyLayouts?[.medium], "\(preset.name) should provide a medium familyLayout")
        }

        XCTAssertEqual(FichaPresets.editorialQuoteCard.entriesPath, "entries")
        XCTAssertTrue(FichaPresets.entries(for: .quotesNotesPhotos).allSatisfy { $0.document.familyLayouts?[.medium] != nil })
    }

    private func allNodes(in preset: WidgetDocument) -> [WidgetNode] {
        var nodes: [WidgetNode] = []
        func visit(_ node: WidgetNode) {
            nodes.append(node)
            for child in node.children ?? [] {
                visit(child)
            }
        }
        visit(preset.root)
        for layout in (preset.familyLayouts ?? [:]).values {
            visit(layout)
        }
        return nodes
    }
}
