import XCTest
@testable import FichaCore

final class FichaValidatorTests: XCTestCase {
    private let validator = FichaValidator()

    func testValidPresetProducesZeroErrors() {
        let errors = validator.validate(FichaPresets.minimalClock)
        XCTAssertTrue(errors.isEmpty, "Expected no validation errors, got: \(errors)")
    }

    func testEmptyNameFails() {
        var doc = FichaPresets.minimalClock
        doc.name = "   "
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains(.emptyName))
    }

    func testInvalidJSONFails() {
        let result = validator.validateJSON("{ not valid json }")
        if case .failure(let failure) = result {
            XCTAssertTrue(failure.errors.contains {
                if case .invalidJSON = $0 { return true }
                return false
            })
        } else {
            XCTFail("Expected invalidJSON failure")
        }
    }

    func testUnknownNodeTypeFails() {
        let json = """
        {
          "name": "Bad Node",
          "root": { "type": "carousel_3d" }
        }
        """
        let result = validator.validateJSON(json)
        if case .failure(let failure) = result {
            XCTAssertTrue(failure.errors.contains {
                if case .unknownNodeType = $0 { return true }
                return false
            }, "Expected unknownNodeType error, got: \(failure.errors)")
        } else {
            XCTFail("Expected unknownNodeType failure")
        }
    }

    func testBadHexColorFails() {
        var doc = FichaPresets.minimalClock
        doc.accentHex = "not-a-hex"
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains(.invalidHexColor("not-a-hex")))
    }

    func testDepthCapEnforced() {
        var node = WidgetNode(type: .text, text: "Leaf")
        for _ in 0..<(FichaValidator.maxDepth + 1) {
            node = WidgetNode(type: .vstack, children: [node])
        }
        let doc = WidgetDocument(name: "Deep Tree", root: node)
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains {
            if case .maxDepthExceeded = $0 { return true }
            return false
        })
    }

    func testNodeCountCapEnforced() {
        let children = (0..<(FichaValidator.maxNodeCount + 5)).map { idx in
            WidgetNode(type: .text, text: "Item \(idx)")
        }
        let doc = WidgetDocument(name: "Huge Tree", root: WidgetNode(type: .vstack, children: children))
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains {
            if case .maxNodeCountExceeded = $0 { return true }
            return false
        })
    }

    func testInputTooLargeFails() {
        let oversized = String(repeating: " ", count: FichaValidator.maxInputBytes + 1)
        let result = validator.validateJSON(oversized)
        if case .failure(let failure) = result {
            XCTAssertEqual(failure.errors, [.inputTooLarge(bytes: FichaValidator.maxInputBytes + 1, limit: FichaValidator.maxInputBytes)])
        } else {
            XCTFail("Expected inputTooLarge failure")
        }
    }

    func testRefreshIntervalBoundsEnforced() {
        for bad in [4, 1441] {
            var doc = FichaPresets.minimalClock
            doc.refreshMinutes = bad
            let errors = validator.validate(doc)
            XCTAssertTrue(errors.contains(.invalidRefreshInterval(bad)), "Expected invalidRefreshInterval(\(bad)), got: \(errors)")
        }

        for good in [5, 1440] {
            var doc = FichaPresets.minimalClock
            doc.refreshMinutes = good
            let errors = validator.validate(doc)
            XCTAssertTrue(errors.isEmpty, "Expected no errors for refreshMinutes=\(good), got: \(errors)")
        }
    }

    func testInvalidAndInsecureURLsRejectedWhileTemplatesPass() {
        var doc = FichaPresets.minimalClock
        doc.widgetURL = "javascript:alert(1)"
        doc.dataSource = WidgetDataSource(url: "http://example.com/feed.json")
        doc.root = WidgetNode(
            type: .vstack,
            children: [
                WidgetNode(type: .image, imageURL: "https://127.0.0.1/avatar.png"),
                WidgetNode(
                    type: .button,
                    label: "Ping",
                    action: WidgetNodeAction(type: .webhook, webhookURL: "https://localhost:8080/hook")
                ),
                WidgetNode(type: .image, imageURL: "https://cdn.example.com/{{avatar}}")
            ]
        )

        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains(.invalidURL("javascript:alert(1)")))
        XCTAssertTrue(errors.contains(.insecureURL("http://example.com/feed.json")))
        XCTAssertTrue(errors.contains(.insecureURL("https://127.0.0.1/avatar.png")))
        XCTAssertTrue(errors.contains(.insecureURL("https://localhost:8080/hook")))
        XCTAssertFalse(errors.contains(.insecureURL("https://cdn.example.com/{{avatar}}")))
        XCTAssertFalse(errors.contains(.invalidURL("https://cdn.example.com/{{avatar}}")))
    }

    func testInvalidRelevanceEnforced() {
        var doc = FichaPresets.minimalClock
        doc.relevance = WidgetRelevance(score: -0.5, durationMinutes: -10)
        let errors = validator.validate(doc)
        XCTAssertEqual(errors.filter {
            if case .invalidRelevance = $0 { return true }
            return false
        }.count, 2)

        doc.relevance = WidgetRelevance(score: .infinity, durationMinutes: 30)
        let infErrors = validator.validate(doc)
        XCTAssertTrue(infErrors.contains {
            if case .invalidRelevance = $0 { return true }
            return false
        })
    }

    func testInvalidGridColumnsEnforced() {
        for bad in [0, FichaValidator.maxGridColumns + 1] {
            let doc = WidgetDocument(name: "Grid", root: WidgetNode(type: .grid, columns: bad))
            let errors = validator.validate(doc)
            XCTAssertTrue(errors.contains(.invalidGridColumns(bad)), "Expected invalidGridColumns(\(bad))")
        }
    }

    func testInvalidStateKeysRejected() {
        let doc = WidgetDocument(
            name: "State",
            root: WidgetNode(
                type: .button,
                label: "Tap",
                action: WidgetNodeAction(type: .incrementState, stateKey: "bad key!"),
                stateKey: ""
            )
        )
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains(.invalidStateKey("")))
        XCTAssertTrue(errors.contains(.invalidStateKey("bad key!")))
    }

    func testNumericAndSeriesRangeChecksEnforced() {
        let oversizedSeries = Array(repeating: 1.0, count: FichaValidator.maxSeriesValues + 1)
        let tooManyHeaders = Dictionary(
            uniqueKeysWithValues: (0...FichaDataFetcher.maxHeaders).map { ("X-H-\($0)", "v") }
        )
        var doc = FichaPresets.minimalClock
        doc.dataSource = WidgetDataSource(
            url: "https://api.example.com/data.json",
            headers: tooManyHeaders,
            sampleJSON: String(repeating: "a", count: FichaValidator.maxSampleJSONBytes + 1)
        )
        doc.root = WidgetNode(
            type: .vstack,
            spacing: -4,
            children: [
                WidgetNode(
                    type: .gauge,
                    minValue: 10,
                    maxValue: 10,
                    modifiers: WidgetNodeModifiers(font: .size(0), lineLimit: 25, opacity: 1.5)
                ),
                WidgetNode(type: .sparkline, values: oversizedSeries)
            ]
        )

        let errors = validator.validate(doc)
        let outOfRangeDescriptions = errors.compactMap { error -> String? in
            if case .valueOutOfRange(let detail) = error { return detail }
            return nil
        }
        XCTAssertEqual(outOfRangeDescriptions.count, 8, "Got: \(outOfRangeDescriptions)")
    }

    func testFamilyLayoutsAreValidated() {
        var doc = FichaPresets.minimalClock
        doc.familyLayouts = [
            .medium: WidgetNode(type: .grid, columns: 99)
        ]
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains(.invalidGridColumns(99)))
    }

    func testValidateJSONRejectsOversizedInputAndUnknownNodeType() {
        let oversized = String(repeating: " ", count: FichaValidator.maxInputBytes + 1)
        if case .failure(let failure) = validator.validateJSON(oversized) {
            XCTAssertTrue(failure.errors.contains {
                if case .inputTooLarge = $0 { return true }
                return false
            })
        } else {
            XCTFail("Expected inputTooLarge failure")
        }

        let unknownNodeJSON = """
        {
          "id": "11111111-1111-1111-1111-111111111199",
          "name": "Bad Node",
          "family": "small",
          "root": { "id": "n1", "type": "nonExistentWidgetNode" }
        }
        """
        if case .failure(let failure) = validator.validateJSON(unknownNodeJSON) {
            XCTAssertTrue(failure.errors.contains(.unknownNodeType("nonExistentWidgetNode")))
        } else {
            XCTFail("Expected unknownNodeType failure")
        }
    }
}
