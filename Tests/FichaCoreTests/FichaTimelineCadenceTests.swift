import XCTest
@testable import FichaCore

/// Covers the pre-computed timeline entries that keep built-in date tokens current between reloads.
final class FichaTimelineCadenceTests: XCTestCase {
    private let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    /// Matches the time zone `FichaTemplateEngine` renders with.
    private let local: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        return calendar
    }()

    private func date(
        _ hour: Int,
        _ minute: Int,
        _ second: Int = 0,
        day: Int = 15,
        calendar: Calendar? = nil
    ) -> Date {
        (calendar ?? utc).date(from: DateComponents(
            year: 2026, month: 6, day: day, hour: hour, minute: minute, second: second
        ))!
    }

    private func textDocument(_ text: String, refreshMinutes: Int = 15) -> WidgetDocument {
        WidgetDocument(name: "Test", refreshMinutes: refreshMinutes, root: WidgetNode(type: .text, text: text))
    }

    private func plan(
        _ document: WidgetDocument,
        data: [String: Any] = [:],
        now: Date,
        calendar: Calendar? = nil
    ) -> FichaTimelinePlan {
        FichaTimelinePlanner.planTimeline(for: document, data: data, now: now, calendar: calendar ?? utc)
    }

    // MARK: - Classification

    func testGranularityOfEachBuiltInToken() {
        let expectations: [(String, FichaTimeGranularity)] = [
            ("Hello", .fixed),
            ("{{temp}}", .fixed),
            ("{{time}}", .fixed),
            ("date.time", .fixed),
            ("{{date.time", .fixed),
            ("{{temp|date.time}}", .fixed),
            ("{{date.time}}", .minute),
            ("{{date.time12}}", .minute),
            ("{{ date.time }}", .minute),
            ("{{date.time|--}}", .minute),
            ("{{ date.time | -- }}", .minute),
            ("{{date.dayProgress}}", .progress),
            ("{{date.monthProgress}}", .progress),
            ("{{date.yearProgress}}", .progress),
            ("{{date.dayPercent}}", .progress),
            ("{{date.monthPercent}}", .progress),
            ("{{date.yearPercent}}", .progress),
            ("{{date.greeting}}", .hour),
            ("{{greeting}}", .fixed),
            ("{{date.day}}", .day),
            ("{{date.weekday}}", .day),
            ("{{date.weekdayShort}}", .day),
            ("{{date.short}}", .day),
            ("{{date.month}}", .day),
            ("{{date.year}}", .day),
            ("{{date.iso}}", .day),
            ("{{countdown.2027-07-01}}", .day),
            ("{{date.weekday}} {{temp}} {{date.time}}", .minute)
        ]
        for (template, expected) in expectations {
            XCTAssertEqual(
                FichaTimelinePlanner.timeGranularity(for: textDocument(template)),
                expected,
                "Unexpected granularity for \(template)"
            )
        }
    }

    func testGranularityScansNestedChildrenAndEveryRenderedField() {
        let nodes = [
            WidgetNode(type: .badge, text: "{{date.time}}"),
            WidgetNode(type: .symbol, label: "{{date.time}}"),
            WidgetNode(type: .gauge, valueTemplate: "{{date.time}}"),
            WidgetNode(type: .liveDate, targetDate: "{{date.time}}")
        ]
        for node in nodes {
            let nested = WidgetNode(type: .vstack, children: [WidgetNode(type: .hstack, children: [node])])
            let document = WidgetDocument(name: "Nested", root: nested)
            XCTAssertEqual(FichaTimelinePlanner.timeGranularity(for: document), .minute, "Missed \(node.type) token")
        }
    }

    func testGranularityIgnoresFieldsNotRenderedAgainstTheEntryDate() {
        let nodes = [
            WidgetNode(type: .text, text: "Static", url: "https://example.com/{{date.time}}"),
            WidgetNode(type: .button, text: "Go", action: WidgetNodeAction(type: .setState, value: "{{date.time}}")),
            WidgetNode(type: .image, imageURL: "https://example.com/{{date.iso}}.png")
        ]
        for node in nodes {
            let document = WidgetDocument(name: "Untemplated", root: node)
            XCTAssertEqual(FichaTimelinePlanner.timeGranularity(for: document), .fixed, "\(node.type) should not tick")
            XCTAssertEqual(plan(document, now: date(9, 41, 23)).entries.count, 1)
        }
    }

    // MARK: - Minute cadence

    func testMinuteEntriesAlignToWholeMinutesUntilRefresh() {
        let now = date(9, 41, 23)
        let result = plan(textDocument("{{date.time}}"), now: now)

        let expected = [now] + (42...56).map { date(9, $0) }
        XCTAssertEqual(result.entries.map(\.date), expected)
        XCTAssertEqual(result.nextRefresh, date(9, 56, 23))
    }

    func testMinuteEntriesDoNotDuplicateNowOnExactBoundary() {
        let now = date(9, 41)
        let result = plan(textDocument("{{date.time}}", refreshMinutes: 5), now: now)

        XCTAssertEqual(result.entries.map(\.date), (41...45).map { date(9, $0) })
        XCTAssertEqual(result.nextRefresh, date(9, 46))
    }

    func testLongRefreshCapsEntriesAndReloadsWhenTheyRunOut() {
        let result = plan(textDocument("{{date.time}}", refreshMinutes: 1440), now: date(9, 41, 23))

        XCTAssertEqual(result.entries.count, 1 + FichaTimelinePlanner.maxCadenceEntries)
        XCTAssertEqual(result.entries.last?.date, date(10, 41))
        XCTAssertEqual(result.nextRefresh, date(10, 42))
    }

    func testRemoteDataSourceKeepsItsConfiguredReloadWhenEntriesRunOut() {
        var document = textDocument("{{date.time}} {{temp}}", refreshMinutes: 1440)
        document.dataSource = WidgetDataSource(url: "https://api.example.com/data.json")
        let now = date(9, 41, 23)
        let result = plan(document, data: ["temp": "72"], now: now)

        XCTAssertEqual(result.entries.count, 1 + FichaTimelinePlanner.maxCadenceEntries)
        XCTAssertEqual(result.nextRefresh, now.addingTimeInterval(1440 * 60))
    }

    func testTokenOnlyInFamilyLayoutStillTicks() {
        let document = WidgetDocument(
            name: "Override",
            refreshMinutes: 15,
            root: WidgetNode(type: .text, text: "Static"),
            familyLayouts: [
                .medium: WidgetNode(type: .vstack, children: [WidgetNode(type: .text, text: "{{date.time12}}")])
            ]
        )
        XCTAssertEqual(plan(document, now: date(9, 41, 23)).entries.count, 16)
    }

    func testCadenceEntriesKeepDataAndRelevance() {
        var document = textDocument("{{date.time}} {{temp}}", refreshMinutes: 5)
        document.relevance = WidgetRelevance(score: 40, durationMinutes: 10)
        let result = plan(document, data: ["temp": "72"], now: date(9, 41, 23))

        XCTAssertEqual(result.entries.count, 6)
        for entry in result.entries {
            XCTAssertEqual(entry.data["temp"] as? String, "72")
            XCTAssertEqual(entry.relevance, FichaRelevanceSpec(score: 40, duration: 600))
        }
    }

    func testConsecutiveEntriesRenderDifferentTimes() {
        let now = date(9, 41, 23, calendar: local)
        let result = plan(FichaPresets.minimalClock, now: now, calendar: local)
        let engine = FichaTemplateEngine()
        let rendered = result.entries.map { engine.render("{{date.time}}", data: $0.data, now: $0.date) }

        XCTAssertEqual(Array(rendered.prefix(3)), ["09:41", "09:42", "09:43"])
        XCTAssertEqual(Set(rendered).count, result.entries.count)
    }

    // MARK: - Coarser cadences

    func testProgressEntriesUseQuarterHours() {
        let now = date(9, 41, 23)
        let result = plan(textDocument("{{date.dayProgress}}", refreshMinutes: 60), now: now)

        XCTAssertEqual(result.entries.map(\.date), [now, date(9, 45), date(10, 0), date(10, 15), date(10, 30)])
        XCTAssertEqual(result.nextRefresh, date(10, 41, 23))
    }

    func testCappedProgressEntriesReloadWhenTheyRunOut() {
        let result = plan(textDocument("{{date.dayProgress}}", refreshMinutes: 1440), now: date(0, 0))

        XCTAssertEqual(result.entries.count, 1 + FichaTimelinePlanner.maxCadenceEntries)
        XCTAssertEqual(result.entries.last?.date, date(15, 0))
        XCTAssertEqual(result.nextRefresh, date(15, 15))
    }

    func testGreetingEntriesUseHours() {
        let now = date(10, 41, 23)
        let result = plan(textDocument("{{date.greeting}}", refreshMinutes: 120), now: now)

        XCTAssertEqual(result.entries.map(\.date), [now, date(11, 0), date(12, 0)])
    }

    func testDayTokensRollOverAtNextLocalMidnight() {
        var tokyo = Calendar(identifier: .gregorian)
        tokyo.timeZone = TimeZone(secondsFromGMT: 9 * 3600)!
        let now = date(22, 10, 5, calendar: tokyo)

        for template in ["{{date.weekday}}", "{{countdown.2027-07-01}}"] {
            let result = plan(textDocument(template, refreshMinutes: 240), now: now, calendar: tokyo)
            XCTAssertEqual(result.entries.map(\.date), [now, date(0, 0, day: 16, calendar: tokyo)])
            XCTAssertEqual(result.nextRefresh, now.addingTimeInterval(240 * 60))
        }
    }

    func testDayTokensAddNothingWhenRefreshComesBeforeMidnight() {
        let now = date(9, 41, 23)
        let result = plan(textDocument("{{date.short}}", refreshMinutes: 30), now: now)

        XCTAssertEqual(result.entries.map(\.date), [now])
        XCTAssertEqual(result.nextRefresh, now.addingTimeInterval(30 * 60))
    }

    // MARK: - Documents that keep their existing timeline

    func testDocumentWithoutDateTokensKeepsSingleEntryAndMinimumRefresh() {
        let now = date(9, 41, 23)
        let result = plan(textDocument("Now", refreshMinutes: 1), now: now)

        XCTAssertEqual(result.entries.map(\.date), [now])
        XCTAssertEqual(result.nextRefresh, now.addingTimeInterval(5 * 60))
    }

    func testPayloadDatedEntriesAreUnchanged() {
        let now = date(9, 0)
        var document = textDocument("{{title}} {{date.time}}", refreshMinutes: 30)
        document.entriesPath = "slots"

        let first = now.timeIntervalSince1970
        let slots: [[String: Any]] = [
            ["date": first, "title": "A"],
            ["date": first + 3600, "title": "B"]
        ]
        let several = plan(document, data: ["slots": slots], now: now)
        XCTAssertEqual(several.entries.map(\.date), [now, date(10, 0)])
        XCTAssertEqual(several.entries.compactMap { $0.data["title"] as? String }, ["A", "B"])
        XCTAssertEqual(several.nextRefresh, date(10, 30))

        // A lone past slot renders its own date, exactly as it does when more slots follow it.
        let pastSlot: [[String: Any]] = [["date": first - 3600, "title": "A"]]
        let single = plan(document, data: ["slots": pastSlot], now: now)
        XCTAssertEqual(single.entries.map(\.date), [date(8, 0)])
        XCTAssertEqual(single.nextRefresh, date(9, 30))
    }

    func testRefreshStampIsNotAdvancedPastTheReload() {
        let now = date(9, 41, 23)
        for template in ["Updated {{date.time}}", "Last updated: {{date.short}}", "{{temp}} · as of {{date.time12}}"] {
            var document = textDocument(template)
            document.familyLayouts = [.medium: WidgetNode(type: .text, text: "{{date.time}}")]
            let result = plan(document, now: now)
            XCTAssertEqual(result.entries.map(\.date), [now], "\(template) should stay at the reload time")
            XCTAssertEqual(result.nextRefresh, now.addingTimeInterval(15 * 60))
        }
    }

    func testUntargetedLiveTimerKeepsCountingFromTheReload() {
        let now = date(9, 41, 23)
        let untargeted = [
            WidgetNode(type: .liveDate),
            WidgetNode(type: .liveDate, dateStyle: .timer),
            WidgetNode(type: .liveDate, dateStyle: .relative),
            WidgetNode(type: .liveDate, dateStyle: .offset),
            WidgetNode(type: .liveDate, targetDate: "{{endsAt}}", dateStyle: .timer)
        ]
        for node in untargeted {
            let document = WidgetDocument(
                name: "Stopwatch",
                refreshMinutes: 15,
                root: WidgetNode(type: .text, text: "Static"),
                familyLayouts: [
                    .medium: WidgetNode(type: .vstack, children: [WidgetNode(type: .text, text: "{{date.time}}"), node])
                ]
            )
            let result = plan(document, now: now)
            XCTAssertEqual(result.entries.map(\.date), [now], "A timer without a target must not restart every entry")
            XCTAssertEqual(result.nextRefresh, now.addingTimeInterval(15 * 60))
        }
    }

    func testLiveDatesThatDoNotCountFromTheEntryStillTick() {
        let now = date(9, 41, 23)
        let nodes = [
            WidgetNode(type: .liveDate, dateStyle: .time),
            WidgetNode(type: .liveDate, dateStyle: .date),
            WidgetNode(type: .liveDate, targetDate: "2027-07-01T09:00:00Z", dateStyle: .timer),
            WidgetNode(type: .liveDate, targetDate: "{{endsAt}}", dateStyle: .relative)
        ]
        for node in nodes {
            let document = WidgetDocument(
                name: "Clock",
                refreshMinutes: 15,
                root: WidgetNode(type: .vstack, children: [WidgetNode(type: .text, text: "{{date.time}}"), node])
            )
            let result = plan(document, data: ["endsAt": "2026-06-15T12:00:00Z"], now: now)
            XCTAssertEqual(result.entries.count, 16)
        }
    }

    // MARK: - Prefetched images

    func testCadenceStopsBeforePrefetchedImageURLChanges() {
        let document = WidgetDocument(
            name: "Photo of the Day",
            refreshMinutes: 60,
            root: WidgetNode(type: .zstack, children: [
                WidgetNode(type: .image, imageURL: "https://example.com/{{date.iso}}.png"),
                WidgetNode(type: .text, text: "{{date.time}}")
            ])
        )
        let now = date(23, 50, 10, calendar: local)
        let result = plan(document, now: now, calendar: local)

        XCTAssertEqual(result.entries.count, 10)
        XCTAssertEqual(result.entries.last?.date, date(23, 59, calendar: local))
        XCTAssertEqual(result.nextRefresh, date(0, 0, day: 16, calendar: local))
    }

    func testImageURLChangingEveryMinuteKeepsSingleEntry() {
        let document = WidgetDocument(
            name: "Clock Image",
            refreshMinutes: 30,
            root: WidgetNode(type: .zstack, children: [
                WidgetNode(type: .image, imageURL: "https://example.com/{{date.time}}.png"),
                WidgetNode(type: .text, text: "{{date.time}}")
            ])
        )
        let now = date(9, 41, 23, calendar: local)
        let result = plan(document, now: now, calendar: local)

        XCTAssertEqual(result.entries.map(\.date), [now])
        XCTAssertEqual(result.nextRefresh, now.addingTimeInterval(30 * 60))
    }
}
