import XCTest
@testable import FichaCore

final class FichaPresetsTests: XCTestCase {
    private let expectedPresetCount = 100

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
            .clocksTime: 12,
            .countdownsProgress: 12,
            .interactiveHabits: 17,
            .quickLaunchers: 9,
            .developerDashboards: 13,
            .weatherEnvironment: 11,
            .financeMarkets: 9,
            .quotesNotesPhotos: 9,
            .lockScreenStandBy: 8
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

    func testLiquidGlassPresetsHaveGlassSurfacesAndFamilyLayouts() {
        let glassPresets = FichaPresets.all.filter { $0.background.type == .liquidGlass }
        XCTAssertEqual(glassPresets.count, 50, "Catalog should ship 50 multi-family Liquid Glass presets")

        // Every category in the gallery should have at least one Liquid Glass preset.
        let glassCategories = Set(
            FichaPresets.catalog
                .filter { $0.document.background.type == .liquidGlass }
                .map(\.category)
        )
        XCTAssertEqual(glassCategories, Set(PresetCategory.allCases), "Every PresetCategory should include a Liquid Glass preset")

        for preset in glassPresets {
            XCTAssertEqual(preset.background.type, .liquidGlass, "\(preset.name) should use .liquidGlass background")
            XCTAssertGreaterThanOrEqual(preset.familyLayouts?.count ?? 0, 3, "\(preset.name) should provide at least 3 family layouts")

            for node in allNodes(in: preset) {
                if node.type == .badge {
                    XCTAssertFalse(
                        (node.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                        "\(preset.name) badge must specify non-empty `text` (FichaNodeRenderer renders `text`, not `label`)"
                    )
                }
                if node.modifiers?.surface == .liquidGlass {
                    XCTAssertGreaterThan(node.modifiers?.padding ?? 0, 0, "\(preset.name) Liquid Glass surface must define padding > 0")
                    XCTAssertGreaterThan(node.modifiers?.cornerRadius ?? 0, 0, "\(preset.name) Liquid Glass surface must define cornerRadius > 0")
                }
                if node.type == .button, (node.children ?? []).isEmpty, !(node.systemName ?? "").isEmpty {
                    XCTAssertTrue(
                        node.label != nil || node.text != nil,
                        "\(preset.name) icon button must set `label: \"\"` or explicit text to avoid literal \"Action\" fallback"
                    )
                }
            }
        }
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

    func testEveryCatalogLayoutFitsTargetFamilySizingBounds() {
        for entry in FichaPresets.catalog {
            let doc = entry.document
            var targets: [(WidgetFamilyKind, WidgetNode)] = [(doc.family, doc.root)]
            for (family, layout) in doc.familyLayouts ?? [:] {
                targets.append((family, layout))
            }

            for (family, root) in targets {
                let bounds = family.previewSize
                let rootPadding = root.modifiers?.padding ?? 0

                if family.isAccessory {
                    XCTAssertLessThanOrEqual(
                        rootPadding,
                        4,
                        "\(doc.name) [\(family.rawValue)] should not apply large root padding (\(rootPadding)) in Lock Screen family"
                    )
                } else {
                    let hasInnerPadding = root.type == .zstack && (root.children ?? []).contains { ($0.modifiers?.padding ?? 0) >= 8 }
                    XCTAssertTrue(
                        rootPadding >= 8 || hasInnerPadding,
                        "\(doc.name) [\(family.rawValue)] should provide >= 8pt edge padding (got \(rootPadding))"
                    )
                }

                let maxFontAllowed: Double = switch family {
                case .accessoryInline: 16
                case .accessoryCircular: 24
                case .accessoryRectangular: 26
                case .small: 64
                case .medium: 56
                case .large: 72
                case .extraLarge: 128
                }

                func inspectSizing(_ node: WidgetNode, parentPadding: Double) {
                    if let frame = node.modifiers?.frame {
                        let nodePad = node.modifiers?.padding ?? 0
                        if let width = frame.width {
                            XCTAssertLessThanOrEqual(
                                width + parentPadding * 2,
                                bounds.width + 0.5,
                                "\(doc.name) [\(family.rawValue)] node width \(width) + padding \(parentPadding * 2) exceeds \(bounds.width)"
                            )
                        }
                        if let height = frame.height {
                            XCTAssertLessThanOrEqual(
                                height + parentPadding * 2,
                                bounds.height + 0.5,
                                "\(doc.name) [\(family.rawValue)] node height \(height) + padding \(parentPadding * 2) exceeds \(bounds.height)"
                            )
                        }
                        _ = nodePad
                    }

                    if case .size(let fontSize)? = node.modifiers?.font {
                        XCTAssertLessThanOrEqual(
                            fontSize,
                            maxFontAllowed,
                            "\(doc.name) [\(family.rawValue)] font size \(fontSize) exceeds \(maxFontAllowed)"
                        )
                    }

                    if family == .small, node.type == .grid, let cols = node.columns {
                        XCTAssertLessThanOrEqual(
                            cols,
                            2,
                            "\(doc.name) [small] grid has \(cols) columns which is too cramped for 170pt width"
                        )
                    }

                    let childPad = parentPadding + (node.modifiers?.padding ?? 0)
                    for child in node.children ?? [] {
                        inspectSizing(child, parentPadding: childPad)
                    }
                }

                inspectSizing(root, parentPadding: 0)
            }
        }
    }

    func testCatalogCoversAllWidgetFamiliesAndSchemaPrimitives() {
        var families = Set<WidgetFamilyKind>()
        var nodeTypes = Set<WidgetNodeType>()
        var chartTypes = Set<WidgetChartType>()
        var shapeKinds = Set<WidgetShapeKind>()
        var actionKinds = Set<WidgetActionKind>()

        for preset in FichaPresets.all {
            families.insert(preset.family)
            for family in (preset.familyLayouts ?? [:]).keys {
                families.insert(family)
            }
            for node in allNodes(in: preset) {
                nodeTypes.insert(node.type)
                if let chartType = node.chartType { chartTypes.insert(chartType) }
                if let shapeKind = node.shapeKind { shapeKinds.insert(shapeKind) }
                if let actionKind = node.action?.type { actionKinds.insert(actionKind) }
            }
        }

        XCTAssertEqual(families, Set(WidgetFamilyKind.allCases), "Catalog should cover every WidgetFamilyKind including extraLarge and accessory families")
        XCTAssertEqual(nodeTypes, Set(WidgetNodeType.allCases), "Catalog should exercise every WidgetNodeType")
        XCTAssertEqual(chartTypes, Set(WidgetChartType.allCases), "Catalog should exercise every WidgetChartType")
        XCTAssertEqual(shapeKinds, Set(WidgetShapeKind.allCases), "Catalog should exercise every WidgetShapeKind")
        XCTAssertEqual(actionKinds, Set(WidgetActionKind.allCases), "Catalog should exercise every WidgetActionKind")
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
