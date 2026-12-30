import XCTest
@testable import FichaCore

final class FichaTemplateTokensTests: XCTestCase {
    func testEveryBuiltInTokenResolvesInTemplateEngine() throws {
        let engine = FichaTemplateEngine()
        var components = DateComponents()
        components.year = 2026
        components.month = 6
        components.day = 15
        components.hour = 9
        components.minute = 30
        components.second = 0
        components.timeZone = TimeZone.current
        let morningDate = try XCTUnwrap(Calendar(identifier: .gregorian).date(from: components))

        let uniqueNames = Set(FichaTemplateTokens.builtInTokenNames)
        XCTAssertEqual(uniqueNames.count, FichaTemplateTokens.builtIn.count, "Built-in template tokens must be unique")

        // Ensure newer greeting and percentage tokens are exposed in the builder catalog.
        for required in ["date.greeting", "date.dayPercent", "date.monthPercent", "date.yearPercent"] {
            XCTAssertTrue(uniqueNames.contains(required), "Missing required built-in token \(required)")
        }

        for item in FichaTemplateTokens.builtIn {
            XCTAssertFalse(item.summary.isEmpty, "Token \(item.token) should have a summary")
            let rendered = engine.render(item.syntax, data: [:], now: morningDate)
            XCTAssertFalse(rendered.isEmpty, "Token \(item.token) rendered empty")
            XCTAssertNotEqual(rendered, "—", "Token \(item.token) fell back to placeholder instead of resolving")
            XCTAssertFalse(rendered.contains("{{"), "Token \(item.token) left unresolved braces: \(rendered)")
        }

        // Verify category grouping partitions the entire built-in list cleanly.
        let groupedCount = FichaTemplateTokenCategory.allCases.reduce(0) { partial, category in
            let items = FichaTemplateTokens.tokens(in: category)
            XCTAssertFalse(items.isEmpty, "Category \(category.rawValue) should contain at least one token")
            return partial + items.count
        }
        XCTAssertEqual(groupedCount, FichaTemplateTokens.builtIn.count)
    }

    func testFlattenedKeysParsesNestedObjectsArraysAndExcludesStatePrefix() {
        let sample = """
        {
          "title": "Dashboard",
          "metrics": {
            "latencyMs": 42,
            "tags": ["prod", "edge"]
          },
          "entries": [
            {"label": "Now", "value": 10},
            {"label": "Next", "value": 20}
          ],
          "state": {
            "water_cups": 4,
            "focus_on": true
          }
        }
        """

        let keys = FichaTemplateTokens.flattenedKeys(from: sample)
        XCTAssertTrue(keys.contains("title"))
        XCTAssertTrue(keys.contains("metrics.latencyMs"))
        XCTAssertTrue(keys.contains("metrics.tags.0"))
        XCTAssertTrue(keys.contains("metrics.tags.1"))
        XCTAssertTrue(keys.contains("entries.0.label"))
        XCTAssertTrue(keys.contains("entries.1.value"))
        XCTAssertFalse(keys.contains { $0.hasPrefix("state.") }, "state.* keys should be excluded from Sample Data keys")

        XCTAssertEqual(FichaTemplateTokens.flattenedKeys(from: nil), [])
        XCTAssertEqual(FichaTemplateTokens.flattenedKeys(from: "{not json"), [])
    }

    func testStateKeysMergesSampleAndLiveKeysWithSortedDefaults() {
        let sample = #"{"state":{"water_cups":3,"streak":7}}"#
        let merged = FichaTemplateTokens.stateKeys(from: sample, liveKeys: ["focus_mode", "water_cups"])
        XCTAssertEqual(merged, ["focus_mode", "streak", "water_cups"])

        let defaults = FichaTemplateTokens.stateKeys(from: nil, liveKeys: [])
        XCTAssertEqual(defaults, ["count", "enabled"])
    }
}
