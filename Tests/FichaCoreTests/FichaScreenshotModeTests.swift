import XCTest
@testable import FichaCore

final class FichaScreenshotModeTests: XCTestCase {
    private func makeDocument(id: UUID = UUID(), name: String) -> WidgetDocument {
        WidgetDocument(
            id: id,
            name: name,
            root: WidgetNode(id: "root", type: .text, text: "Hello")
        )
    }

    // MARK: - Parse

    func testParseDisabledReturnsDefaults() {
        let config = FichaScreenshotConfig.parse(arguments: ["FichaApp", "--ficha-tab", "builder", "--ficha-appearance", "dark"])

        XCTAssertFalse(config.isEnabled)
        XCTAssertNil(config.initialTab)
        XCTAssertNil(config.presetQuery)
        XCTAssertNil(config.selectedNodePath)
        XCTAssertNil(config.appearance)
        XCTAssertEqual(config, FichaScreenshotConfig())
    }

    func testParseDisabledReferenceDateIsNotFixed() {
        let config = FichaScreenshotConfig.parse(arguments: ["FichaApp"])
        XCTAssertNotEqual(config.referenceDate, FichaScreenshotConfig.fixedReferenceDate)
    }

    func testParseEnabledWithNoFlagsUsesDefaults() {
        let config = FichaScreenshotConfig.parse(arguments: ["FichaApp", "--ficha-screenshot-mode"])

        XCTAssertTrue(config.isEnabled)
        XCTAssertNil(config.initialTab)
        XCTAssertNil(config.presetQuery)
        XCTAssertNil(config.selectedNodePath)
        XCTAssertNil(config.appearance)
        XCTAssertEqual(config.referenceDate, FichaScreenshotConfig.fixedReferenceDate)
    }

    func testParseMissingFlagValuesAreIgnored() {
        let config = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-tab",
            "--ficha-preset",
            "--ficha-select-node",
            "--ficha-appearance"
        ])

        XCTAssertTrue(config.isEnabled)
        // Each flag consumes the next argument; with all flags adjacent, each value is another flag.
        XCTAssertNil(config.initialTab)
        XCTAssertEqual(config.presetQuery, "--ficha-select-node")
        XCTAssertNil(config.appearance)
    }

    func testParseTrailingFlagsWithMissingValuesAreIgnored() {
        let config = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-tab"
        ])

        XCTAssertTrue(config.isEnabled)
        XCTAssertNil(config.initialTab)
        XCTAssertNil(config.presetQuery)
        XCTAssertNil(config.selectedNodePath)
        XCTAssertNil(config.appearance)

        let trailingPreset = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-preset"
        ])
        XCTAssertTrue(trailingPreset.isEnabled)
        XCTAssertNil(trailingPreset.presetQuery)

        let trailingPath = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-select-node"
        ])
        XCTAssertNil(trailingPath.selectedNodePath)

        let trailingAppearance = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-appearance"
        ])
        XCTAssertNil(trailingAppearance.appearance)
    }

    func testParseInvalidFlagValuesAreIgnored() {
        let config = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-tab", "settings",
            "--ficha-appearance", "sepia"
        ])

        XCTAssertTrue(config.isEnabled)
        XCTAssertNil(config.initialTab)
        XCTAssertNil(config.appearance)

        let badPath = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-select-node", "not-a-path"
        ])
        XCTAssertNil(badPath.selectedNodePath)
    }

    func testParseTabAndAppearanceAreCaseInsensitive() {
        let lower = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-tab", "builder",
            "--ficha-appearance", "light"
        ])
        XCTAssertEqual(lower.initialTab, .builder)
        XCTAssertEqual(lower.appearance, .light)

        let upper = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-tab", "GALLERY",
            "--ficha-appearance", "DARK"
        ])
        XCTAssertEqual(upper.initialTab, .gallery)
        XCTAssertEqual(upper.appearance, .dark)

        let mixed = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-tab", "WiDgEtS",
            "--ficha-appearance", "DaRk"
        ])
        XCTAssertEqual(mixed.initialTab, .widgets)
        XCTAssertEqual(mixed.appearance, .dark)
    }

    // MARK: - Select node paths

    func testParseSelectNodeRoot() {
        let config = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-select-node", "root"
        ])
        XCTAssertEqual(config.selectedNodePath, [])
    }

    func testParseSelectNodeEmptyString() {
        let config = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-select-node", ""
        ])
        XCTAssertEqual(config.selectedNodePath, [])
    }

    func testParseSelectNodeValidPath() {
        let config = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-select-node", "0.1.2"
        ])
        XCTAssertEqual(config.selectedNodePath, [0, 1, 2])
    }

    func testParseSelectNodeMalformedPaths() {
        let malformed = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-select-node", "alpha.beta"
        ])
        XCTAssertNil(malformed.selectedNodePath)

        let separatorsOnly = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-select-node", "..."
        ])
        XCTAssertNil(separatorsOnly.selectedNodePath)

        let mixed = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-select-node", "0.alpha.2"
        ])
        XCTAssertEqual(mixed.selectedNodePath, [0, 2])
    }

    // MARK: - matchingDocument

    func testMatchingDocumentReturnsNilForEmptyQuery() {
        let document = makeDocument(name: "Minimal Clock")
        XCTAssertNil(FichaScreenshotConfig(isEnabled: true).matchingDocument(in: [document]))
        XCTAssertNil(FichaScreenshotConfig(isEnabled: true, presetQuery: "").matchingDocument(in: [document]))
        XCTAssertNil(FichaScreenshotConfig(isEnabled: true, presetQuery: "   \n\t ").matchingDocument(in: [document]))
        XCTAssertNil(FichaScreenshotConfig(isEnabled: true, presetQuery: "Minimal Clock").matchingDocument(in: []))
    }

    func testMatchingDocumentUUIDTakesPrecedenceOverName() {
        let targetID = UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!
        let target = makeDocument(id: targetID, name: "Target")
        let nameMatchesUUID = makeDocument(name: targetID.uuidString)
        let config = FichaScreenshotConfig(isEnabled: true, presetQuery: targetID.uuidString)

        let match = config.matchingDocument(in: [nameMatchesUUID, target])
        XCTAssertEqual(match?.id, targetID)
    }

    func testMatchingDocumentCaseInsensitiveExactNameTakesPrecedenceOverSlug() {
        let slugNamed = makeDocument(name: "api-metric-card")
        let exactNamed = makeDocument(name: "API Metric Card")
        let config = FichaScreenshotConfig(isEnabled: true, presetQuery: "api metric card")

        let match = config.matchingDocument(in: [slugNamed, exactNamed])
        XCTAssertEqual(match?.id, exactNamed.id)
    }

    func testMatchingDocumentExactNameWithSurroundingWhitespace() {
        let exactNamed = makeDocument(name: "Hourly Temperature Curve")
        let config = FichaScreenshotConfig(isEnabled: true, presetQuery: "  HOURLY temperature curve  ")

        let match = config.matchingDocument(in: [exactNamed])
        XCTAssertEqual(match?.id, exactNamed.id)
    }

    func testMatchingDocumentSlugMatch() {
        let doc = makeDocument(name: "Hourly Temperature Curve")
        let other = makeDocument(name: "Daily Focus")
        let config = FichaScreenshotConfig(isEnabled: true, presetQuery: "hourly-temperature-curve")

        let match = config.matchingDocument(in: [other, doc])
        XCTAssertEqual(match?.id, doc.id)
    }

    func testMatchingDocumentPartialSlugMatch() {
        let doc = makeDocument(name: "Hero Gallery Card")
        let other = makeDocument(name: "Minimal Clock")
        let config = FichaScreenshotConfig(isEnabled: true, presetQuery: "gallery")

        let match = config.matchingDocument(in: [other, doc])
        XCTAssertEqual(match?.id, doc.id)
    }

    func testMatchingDocumentReturnsNilWhenNothingMatches() {
        let doc = makeDocument(name: "Minimal Clock")
        let config = FichaScreenshotConfig(isEnabled: true, presetQuery: "nonexistent-widget")

        XCTAssertNil(config.matchingDocument(in: [doc]))
        let unknownUUID = FichaScreenshotConfig(
            isEnabled: true,
            presetQuery: UUID(uuidString: "BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB")!.uuidString
        )
        XCTAssertNil(unknownUUID.matchingDocument(in: [doc]))
    }

    // MARK: - mergingSeededState

    func testMergingSeededStatePreservesExplicitKeysAndFillsMissingSeededKeys() {
        let base: [String: Any] = [
            "state": [
                "water_cups": "99",
                "mood": "Custom"
            ],
            "other": "kept"
        ]

        let merged = FichaScreenshotConfig.mergingSeededState(into: base)
        let state = merged["state"] as? [String: Any]

        XCTAssertEqual(state?["water_cups"] as? String, "99")
        XCTAssertEqual(state?["mood"] as? String, "Custom")
        XCTAssertEqual(state?["steps"] as? String, FichaScreenshotConfig.seededPreviewState["steps"])
        XCTAssertEqual(state?["cups"] as? String, FichaScreenshotConfig.seededPreviewState["cups"])
        XCTAssertEqual(state?["todo_1"] as? String, FichaScreenshotConfig.seededPreviewState["todo_1"])
        XCTAssertEqual(merged["other"] as? String, "kept")

        for (key, value) in FichaScreenshotConfig.seededPreviewState where key != "water_cups" && key != "mood" {
            XCTAssertEqual(state?[key] as? String, value, "Missing seeded key \(key)")
        }
        XCTAssertEqual(state?.count, FichaScreenshotConfig.seededPreviewState.count)
    }

    func testMergingSeededStateAddsStateWhenAbsent() {
        let base: [String: Any] = ["other": "kept"]

        let merged = FichaScreenshotConfig.mergingSeededState(into: base)
        let state = merged["state"] as? [String: Any]

        XCTAssertEqual(state?.count, FichaScreenshotConfig.seededPreviewState.count)
        for (key, value) in FichaScreenshotConfig.seededPreviewState {
            XCTAssertEqual(state?[key] as? String, value, "Missing seeded key \(key)")
        }
        XCTAssertEqual(merged["other"] as? String, "kept")
    }

    // MARK: - slugify

    func testSlugifyNormalization() {
        XCTAssertEqual(FichaScreenshotConfig.slugify("Hello World"), "hello-world")
        XCTAssertEqual(FichaScreenshotConfig.slugify("  API Metric Card  "), "api-metric-card")
        XCTAssertEqual(FichaScreenshotConfig.slugify("Hourly Temperature Curve!"), "hourly-temperature-curve")
        XCTAssertEqual(FichaScreenshotConfig.slugify("Multiple   Spaces"), "multiple-spaces")
        XCTAssertEqual(FichaScreenshotConfig.slugify("snake_case__value"), "snake-case-value")
        XCTAssertEqual(FichaScreenshotConfig.slugify("---"), "")
        XCTAssertEqual(FichaScreenshotConfig.slugify(""), "")
        XCTAssertEqual(FichaScreenshotConfig.slugify("123"), "123")
    }
}
