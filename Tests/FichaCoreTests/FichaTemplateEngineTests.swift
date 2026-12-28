import XCTest
@testable import FichaCore

final class FichaTemplateEngineTests: XCTestCase {
    private let engine = FichaTemplateEngine()

    func testKeyPathAndArrayInterpolation() {
        let json = """
        {
          "service": { "name": "Ficha", "metrics": [ { "rpm": 1482 }, { "rpm": 900 } ] },
          "healthy": true
        }
        """.data(using: .utf8)!

        let result = engine.render("{{service.name}} · {{service.metrics[0].rpm}} rpm ({{healthy}})", jsonData: json)
        XCTAssertEqual(result, "Ficha · 1482 rpm (true)")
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

    func testBuiltInDateProgressTokens() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current

        // Noon on Dec 26 in a 365-day year: half the day, 25.5/31 of the month, 359.5/365 of the year.
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 26
        components.hour = 12
        components.minute = 0
        components.second = 0
        let noon = calendar.date(from: components)!

        XCTAssertEqual(engine.render("{{date.dayProgress}}", data: [:], now: noon), "0.5")
        XCTAssertEqual(engine.render("{{date.monthProgress}}", data: [:], now: noon), "0.8226")
        XCTAssertEqual(engine.render("{{date.yearProgress}}", data: [:], now: noon), "0.9849")

        // Start of a leap year: everything is zero and values stay in the 0...1 range.
        components.year = 2024
        components.month = 1
        components.day = 1
        components.hour = 0
        let newYear = calendar.date(from: components)!
        XCTAssertEqual(engine.render("{{date.dayProgress}}", data: [:], now: newYear), "0")
        XCTAssertEqual(engine.render("{{date.monthProgress}}", data: [:], now: newYear), "0")
        XCTAssertEqual(engine.render("{{date.yearProgress}}", data: [:], now: newYear), "0")

        // Tokens resolve to usable gauge values via resolveDouble.
        let dayValue = engine.resolveDouble(template: "{{date.dayProgress}}", data: [:], now: noon)
        XCTAssertEqual(dayValue ?? -1, 0.5, accuracy: 0.0001)
        let yearValue = engine.resolveDouble(template: "{{date.yearProgress}}", data: [:], now: noon)
        XCTAssertNotNil(yearValue)
        XCTAssertGreaterThanOrEqual(yearValue ?? -1, 0)
        XCTAssertLessThanOrEqual(yearValue ?? 2, 1)
    }

    func testDateProgressTokensRespectMonthAndYearLength() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current

        // Midday Feb 15 in a leap year: 14.5/29 of the month.
        var components = DateComponents()
        components.year = 2024
        components.month = 2
        components.day = 15
        components.hour = 12
        let febLeap = calendar.date(from: components)!
        XCTAssertEqual(engine.render("{{date.monthProgress}}", data: [:], now: febLeap), "0.5")

        // End of Dec 31: year progress rounds to 1 rather than overflowing.
        components.year = 2025
        components.month = 12
        components.day = 31
        components.hour = 23
        components.minute = 59
        components.second = 59
        let lastSecond = calendar.date(from: components)!
        XCTAssertEqual(engine.render("{{date.yearProgress}}", data: [:], now: lastSecond), "1")
        XCTAssertEqual(engine.render("{{date.dayProgress}}", data: [:], now: lastSecond), "1")
    }
}
