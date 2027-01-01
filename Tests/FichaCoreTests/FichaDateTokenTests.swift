import XCTest
@testable import FichaCore

final class FichaDateTokenTests: XCTestCase {
    private let engine = FichaTemplateEngine()

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    private func render(_ template: String, _ now: Date, data: [String: Any] = [:]) -> String {
        engine.render(template, data: data, now: now)
    }

    func testQuarterAndItsProgressAtEveryBoundary() {
        for (month, quarter) in [(1, "Q1"), (4, "Q2"), (7, "Q3"), (10, "Q4")] {
            let first = date(2027, month, 1)
            XCTAssertEqual(render("{{date.quarter}}", first), quarter)
            XCTAssertEqual(render("{{date.quarterProgress}}", first), "0")
        }
        let lastMinute = date(2027, 3, 31, 23, 59)
        XCTAssertEqual(render("{{date.quarter}}", lastMinute), "Q1")
        XCTAssertGreaterThan(Double(render("{{date.quarterProgress}}", lastMinute))!, 0.999)
        XCTAssertEqual(render("{{date.quarter}} {{date.year}}", date(2026, 12, 31, 23, 59)), "Q4 2026")
        XCTAssertEqual(render("{{date.quarter}} {{date.year}}", date(2027, 1, 1)), "Q1 2027")
    }

    func testWeekNumberAcrossNewYear() {
        XCTAssertEqual(render("W{{date.week}}", date(2027, 1, 1, 12)), "W53")
        XCTAssertEqual(render("W{{date.week}}", date(2027, 1, 4, 12)), "W1")
    }

    func testSampleValuesResolveBuiltInsAndKeepOtherText() {
        let now = date(2027, 1, 1, 12)
        XCTAssertEqual(render("{{q}}", now, data: ["q": "{{date.quarter}} {{date.year}}"]), "Q1 2027")
        XCTAssertEqual(render("{{q}}", now, data: ["q": "{{not.a.token}} {{other}}"]), "{{not.a.token}} {{other}}")
        let tokyo = render("{{t}}", now, data: ["t": "{{time.Asia/Tokyo}} JST"])
        XCTAssertNotNil(tokyo.range(of: #"^\d\d:\d\d JST$"#, options: .regularExpression), tokyo)
    }

    func testTodayAtStaysOnTheSameDay() {
        XCTAssertEqual(engine.resolveDate("today 18:30", now: date(2027, 1, 1, 9)), date(2027, 1, 1, 18, 30))
    }

    func testSampleTimersCountFromNow() {
        XCTAssertEqual(engine.resolveDate("in 25m", now: date(2027, 1, 1, 9)), date(2027, 1, 1, 9, 25))
    }

    func testNoPresetPrintsARawFraction() {
        let now = date(2027, 1, 1, 12)
        var raw: [String] = []
        for preset in FichaPresets.all {
            for family in WidgetFamilyKind.allCases {
                func visit(_ node: WidgetNode) {
                    for template in [node.text, node.label].compactMap({ $0 }) where template.contains("{{date.") {
                        let text = render(template, now)
                        if text.range(of: #"\b0\.\d{3,}"#, options: .regularExpression) != nil {
                            raw.append("\(preset.name) [\(family.rawValue)] \(text)")
                        }
                    }
                    node.children?.forEach(visit)
                }
                visit(preset.resolvedRoot(for: family))
            }
        }
        XCTAssertEqual(raw, [], raw.joined(separator: "\n"))
    }

    func testClockPresetsKeepTicking() {
        for name in ["World Clock Trio", "Liquid Glass World Clock", "Liquid Glass Team Timezones"] {
            let preset = FichaPresets.all.first { $0.name == name }!
            XCTAssertEqual(FichaTimelinePlanner.timeGranularity(for: preset), .minute, name)
        }
    }
}
