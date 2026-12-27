import XCTest
@testable import FichaCore

final class FichaFullSchemaTests: XCTestCase {
    private let validator = FichaValidator()
    private let engine = FichaTemplateEngine()

    func testAllWidgetFamilyKindsRoundTripAndPreviewMetadata() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        for family in WidgetFamilyKind.allCases {
            XCTAssertGreaterThan(family.previewSize.width, 0)
            XCTAssertGreaterThan(family.previewSize.height, 0)
            XCTAssertFalse(family.displayName.isEmpty)

            let doc = WidgetDocument(
                name: "Family \(family.rawValue)",
                family: family,
                root: WidgetNode(type: .text, text: "Hi")
            )
            let data = try encoder.encode(doc)
            let decoded = try decoder.decode(WidgetDocument.self, from: data)
            XCTAssertEqual(decoded.family, family)
        }

        XCTAssertTrue(WidgetFamilyKind.accessoryCircular.isAccessory)
        XCTAssertTrue(WidgetFamilyKind.accessoryRectangular.isAccessory)
        XCTAssertTrue(WidgetFamilyKind.accessoryInline.isAccessory)
        XCTAssertFalse(WidgetFamilyKind.extraLarge.isAccessory)
    }

    func testFamilyLayoutsEncodeAsDictionaryAndResolvePerFamily() throws {
        let doc = WidgetDocument(
            name: "Adaptive",
            family: .medium,
            root: WidgetNode(type: .text, text: "Default"),
            familyLayouts: [
                .small: WidgetNode(type: .text, text: "Compact"),
                .accessoryCircular: WidgetNode(type: .symbol, systemName: "star.fill")
            ]
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(doc)
        let json = String(decoding: data, as: UTF8.self)
        XCTAssertTrue(json.contains("\"accessoryCircular\""))
        XCTAssertTrue(json.contains("\"small\""))

        let decoded = try JSONDecoder().decode(WidgetDocument.self, from: data)
        XCTAssertEqual(decoded.resolvedRoot(for: .small).text, "Compact")
        XCTAssertEqual(decoded.resolvedRoot(for: .accessoryCircular).systemName, "star.fill")
        XCTAssertEqual(decoded.resolvedRoot(for: .large).text, "Default")
    }

    func testNewNodeTypesDecodeAndValidateCleanly() {
        let json = """
        {
          "name": "Full WidgetKit Spec",
          "family": "extraLarge",
          "refreshMinutes": 15,
          "accentHex": "#38BDF8",
          "widgetURL": "ficha://open/dashboard",
          "entriesPath": "timeline",
          "relevance": { "score": 90, "durationMinutes": 45 },
          "root": {
            "type": "vstack",
            "spacing": 8,
            "children": [
              {
                "type": "grid",
                "columns": 2,
                "spacing": 6,
                "children": [
                  {
                    "type": "liveDate",
                    "targetDate": "2026-12-31T23:59:59Z",
                    "dateStyle": "timer",
                    "modifiers": { "accentable": true }
                  },
                  {
                    "type": "image",
                    "imageURL": "https://example.com/icon.png",
                    "contentMode": "fit",
                    "url": "https://example.com"
                  },
                  {
                    "type": "shape",
                    "shapeKind": "capsule",
                    "modifiers": { "foregroundHex": "#10B981" }
                  },
                  {
                    "type": "chart",
                    "chartType": "area",
                    "values": [10, 25, 18, 32],
                    "labels": ["Q1", "Q2", "Q3", "Q4"],
                    "showAxes": true
                  }
                ]
              },
              {
                "type": "hstack",
                "children": [
                  {
                    "type": "button",
                    "label": "Tap",
                    "action": { "type": "incrementState", "stateKey": "taps", "delta": 1 }
                  },
                  {
                    "type": "toggle",
                    "label": "Armed",
                    "stateKey": "armed"
                  }
                ]
              }
            ]
          }
        }
        """

        let result = validator.validateJSON(json)
        switch result {
        case .success(let doc):
            XCTAssertEqual(doc.family, .extraLarge)
            XCTAssertEqual(doc.widgetURL, "ficha://open/dashboard")
            XCTAssertEqual(doc.entriesPath, "timeline")
            XCTAssertEqual(doc.relevance?.score, 90)
        case .failure(let failure):
            XCTFail("Expected valid JSON, got errors: \(failure.errors)")
        }
    }

    func testValidatorCatchesInvalidURLsRelevanceGridAndFamilyLayoutErrors() {
        let badDoc = WidgetDocument(
            name: "Invalid",
            family: .small,
            root: WidgetNode(type: .grid, columns: 0),
            familyLayouts: [
                .medium: WidgetNode(
                    type: .text,
                    text: "Bad color",
                    url: "not a url",
                    modifiers: WidgetNodeModifiers(foregroundHex: "nope")
                )
            ],
            widgetURL: "://missing-scheme",
            relevance: WidgetRelevance(score: -5, durationMinutes: -10)
        )

        let errors = validator.validate(badDoc)
        XCTAssertTrue(errors.contains(.invalidGridColumns(0)))
        XCTAssertTrue(errors.contains(.invalidHexColor("nope")))
        XCTAssertTrue(errors.contains { if case .invalidURL = $0 { return true }; return false })
        XCTAssertTrue(errors.contains { if case .invalidRelevance = $0 { return true }; return false })
    }

    func testTemplateEngineDateParsingAndTimelineEntries() {
        let isoDate = engine.resolveDate("2026-12-26T15:30:00Z")
        XCTAssertNotNil(isoDate)

        let epochDate = engine.resolveDate("1766763000")
        XCTAssertEqual(epochDate?.timeIntervalSince1970, 1766763000)

        let msEpochDate = engine.resolveDate("1766763000000")
        XCTAssertEqual(msEpochDate?.timeIntervalSince1970, 1766763000)

        let doc = WidgetDocument(
            name: "Timeline",
            refreshMinutes: 30,
            root: WidgetNode(type: .text, text: "{{title}}"),
            entriesPath: "slots"
        )
        let payload: [String: Any] = [
            "env": "prod",
            "slots": [
                ["date": "2026-12-26T18:00:00Z", "title": "Evening"],
                ["date": "2026-12-26T12:00:00Z", "title": "Noon"]
            ]
        ]

        // `now` is after both slots, so no synthetic "show something now" entry is prepended.
        let entries = engine.resolveTimelineEntries(for: doc, data: payload, now: Date(timeIntervalSince1970: 1_800_000_000))
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(entries[0].data["title"] as? String, "Noon")
        XCTAssertEqual(entries[1].data["title"] as? String, "Evening")
        XCTAssertEqual(entries[0].data["env"] as? String, "prod")
    }

    func testFichaStateStoreOperations() {
        let suite = "com.biermancollective.ficha.statetests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = FichaStateStore(defaults: defaults)
        XCTAssertFalse(store.bool(forKey: "done"))
        XCTAssertTrue(store.toggleBool(forKey: "done"))
        XCTAssertTrue(store.bool(forKey: "done"))

        XCTAssertEqual(store.incrementDouble(forKey: "count", by: 2), 2)
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: 3), 5)

        store.setString("ready", forKey: "mode")
        let all = store.allValues()
        XCTAssertEqual(all["done"] as? Bool, true)
        XCTAssertEqual(all["count"] as? Int, 5)
        XCTAssertEqual(all["mode"] as? String, "ready")
    }
}
