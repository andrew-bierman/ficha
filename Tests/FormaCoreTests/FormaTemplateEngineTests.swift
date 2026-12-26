import XCTest
@testable import FormaCore

final class FormaTemplateEngineTests: XCTestCase {
    private let engine = FormaTemplateEngine()

    func testKeyPathAndArrayInterpolation() {
        let json = """
        {
          "service": { "name": "Forma", "metrics": [ { "rpm": 1482 }, { "rpm": 900 } ] },
          "healthy": true
        }
        """.data(using: .utf8)!

        let result = engine.render("{{service.name}} · {{service.metrics[0].rpm}} rpm ({{healthy}})", jsonData: json)
        XCTAssertEqual(result, "Forma · 1482 rpm (true)")
    }

    func testFallbackValueWhenKeyMissing() {
        let result = engine.render("Status: {{missing.key|Offline}}", data: [:])
        XCTAssertEqual(result, "Status: Offline")
    }

    func testMissingKeyWithoutFallbackUsesEmDash() {
        let result = engine.render("Value: {{unknown}}", data: [:])
        XCTAssertEqual(result, "Value: —")
    }

    func testBuiltInDateTokens() {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 26
        components.hour = 9
        components.minute = 45
        let date = Calendar(identifier: .gregorian).date(from: components)!

        let rendered = engine.render("{{date.iso}} {{date.time}} {{date.short}} {{date.day}}", data: [:], now: date)
        XCTAssertEqual(rendered, "2026-12-26 09:45 Dec 26 26")
    }

    func testResolveDoubleArrayForSparkline() {
        let data: [String: Any] = ["series": [10, 20, 30.5, 40]]
        let values = engine.resolveDoubleArray(keyPath: "series", data: data)
        XCTAssertEqual(values, [10, 20, 30.5, 40])
    }
}
