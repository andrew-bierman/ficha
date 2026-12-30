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

    func testCountdownToken() {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 26
        components.hour = 9
        let dec26 = Calendar(identifier: .gregorian).date(from: components)!

        XCTAssertEqual(engine.render("{{countdown.2026-12-31}}", data: [:], now: dec26), "5")
        XCTAssertEqual(engine.render("{{countdown.2026-12-20}}", data: [:], now: dec26), "-6")
    }

    func testResolveDateFormats() {
        XCTAssertNotNil(engine.resolveDate("2026-12-31T12:00:00Z"))
        XCTAssertNotNil(engine.resolveDate("2026-12-31"))
        XCTAssertNotNil(engine.resolveDate("1798718400"))
        XCTAssertNil(engine.resolveDate(""))
        XCTAssertNil(engine.resolveDate("{{missing}}"))
    }

    func testResolveStringArrayAndDoubleArrayFiltering() {
        let data: [String: Any] = [
            "labels": ["Mon", "Tue", "Wed"],
            "mixed": [10, true, "20.5", "bad", NSNull(), 30]
        ]
        XCTAssertEqual(engine.resolveStringArray(keyPath: "labels", data: data), ["Mon", "Tue", "Wed"])
        XCTAssertEqual(engine.resolveDoubleArray(keyPath: "mixed", data: data), [10, 20.5, 30])
    }

    func testResolveTimelineEntriesRespectsMaxCap() {
        let items: [[String: Any]] = (0..<(FichaTemplateEngine.maxTimelineEntries + 10)).map { idx in
            ["title": "Entry \(idx)"]
        }
        let doc = WidgetDocument(
            name: "Timeline",
            refreshMinutes: 15,
            root: WidgetNode(type: .text, text: "{{title}}"),
            entriesPath: "items"
        )
        let now = Date(timeIntervalSince1970: 1_798_500_000)
        let entries = engine.resolveTimelineEntries(for: doc, data: ["items": items], now: now)
        XCTAssertEqual(entries.count, FichaTemplateEngine.maxTimelineEntries)
        XCTAssertEqual(entries.first?.date, now)
        XCTAssertEqual(entries[1].date, now.addingTimeInterval(15 * 60))
    }

    func testConcurrentTemplateRenderingAndDateParsing() async {
        let now = Date(timeIntervalSince1970: 1_798_500_000)
        let results = await withTaskGroup(of: Bool.self, returning: [Bool].self) { group in
            for idx in 0..<24 {
                group.addTask {
                    let localEngine = FichaTemplateEngine()
                    let rendered = localEngine.render("{{date.day}}-{{countdown.2026-12-31}}-{{items[0].name}}", data: ["items": [["name": "v\(idx)"]]], now: now)
                    let parsed = localEngine.resolveDate("2026-12-29T12:00:00Z", now: now)
                    let parsedSimple = localEngine.resolveDate("2026-12-29", now: now)
                    return rendered.hasSuffix("-v\(idx)") && parsed != nil && parsedSimple != nil
                }
            }
            var all: [Bool] = []
            for await ok in group { all.append(ok) }
            return all
        }
        XCTAssertEqual(results.count, 24)
        XCTAssertTrue(results.allSatisfy { $0 })
    }

    func testPercentAndGreetingBuiltInTokens() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current

        let morning = calendar.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 9, minute: 0))!
        let afternoon = calendar.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 14, minute: 30))!
        let evening = calendar.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 21, minute: 0))!

        XCTAssertEqual(engine.render("{{date.greeting}}", now: morning), "Good Morning")
        XCTAssertEqual(engine.render("{{date.greeting}}", now: afternoon), "Good Afternoon")
        XCTAssertEqual(engine.render("{{date.greeting}}", now: evening), "Good Evening")

        let dayPct = engine.render("{{date.dayPercent}}", now: morning)
        let monthPct = engine.render("{{date.monthPercent}}", now: morning)
        let yearPct = engine.render("{{date.yearPercent}}", now: morning)
        XCTAssertTrue(dayPct.hasSuffix("%"))
        XCTAssertTrue(monthPct.hasSuffix("%"))
        XCTAssertTrue(yearPct.hasSuffix("%"))
    }
}
