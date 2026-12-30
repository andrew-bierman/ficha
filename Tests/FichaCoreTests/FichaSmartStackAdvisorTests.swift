import XCTest
@testable import FichaCore

final class FichaSmartStackAdvisorTests: XCTestCase {
    func testBudgetHealthClassifiesOptimalModerateAndAggressiveRefreshCadences() {
        let optimalDoc = WidgetDocument(
            name: "Half-Hour Status",
            family: .small,
            refreshMinutes: 30,
            root: WidgetNode(type: .text, text: "OK", modifiers: WidgetNodeModifiers(padding: 12))
        )
        let moderateDoc = WidgetDocument(
            name: "Quarter-Hour Feed",
            family: .medium,
            refreshMinutes: 15,
            root: WidgetNode(type: .text, text: "Feed", modifiers: WidgetNodeModifiers(padding: 12))
        )
        let aggressiveDoc = WidgetDocument(
            name: "Five-Minute Poll",
            family: .small,
            refreshMinutes: 5,
            dataSource: WidgetDataSource(url: "https://api.example.com/status.json"),
            root: WidgetNode(type: .text, text: "{{status}}", modifiers: WidgetNodeModifiers(padding: 12))
        )

        let optimal = FichaSmartStackAdvisor.analyze(optimalDoc)
        XCTAssertEqual(optimal.budgetHealth, .optimal)
        XCTAssertEqual(optimal.estimatedDailyReloads, 48)
        XCTAssertTrue(optimal.recommendations.isEmpty)

        let moderate = FichaSmartStackAdvisor.analyze(moderateDoc)
        XCTAssertEqual(moderate.budgetHealth, .moderate)
        XCTAssertEqual(moderate.estimatedDailyReloads, 96)

        let aggressive = FichaSmartStackAdvisor.analyze(aggressiveDoc)
        XCTAssertEqual(aggressive.budgetHealth, .aggressive)
        XCTAssertEqual(aggressive.estimatedDailyReloads, 288)
        XCTAssertGreaterThanOrEqual(aggressive.recommendedRefreshMinutes, 15)
        XCTAssertTrue(aggressive.recommendations.contains { $0.id == "budget.aggressive-refresh" })
        XCTAssertTrue(aggressive.recommendations.contains { $0.id == "timeline.batch-entries" })
        XCTAssertTrue(aggressive.recommendations.contains { $0.id == "smartstack.enable-relevance" })
    }

    func testLiveDateWithoutClockTokensRecommendsRelaxedRefresh() {
        let countdownDoc = WidgetDocument(
            name: "Launch Countdown",
            family: .small,
            refreshMinutes: 15,
            root: WidgetNode(
                type: .liveDate,
                targetDate: "2027-01-01T00:00:00Z",
                dateStyle: .relative,
                modifiers: WidgetNodeModifiers(padding: 12)
            ),
            relevance: WidgetRelevance(score: 80, durationMinutes: 120)
        )

        let advice = FichaSmartStackAdvisor.analyze(countdownDoc)
        XCTAssertTrue(advice.hasLiveDateNode)
        XCTAssertTrue(advice.hasSmartStackRelevance)
        XCTAssertFalse(advice.usesClockTokens)
        XCTAssertEqual(advice.recommendedRefreshMinutes, 60)
        XCTAssertTrue(advice.recommendations.contains { $0.id == "budget.live-date-self-updating" })
        XCTAssertFalse(advice.recommendations.contains { $0.id == "smartstack.enable-relevance" })
    }

    func testMultiEntryTimelineAndClockTokensAreDetectedAcrossFamilyLayouts() {
        let doc = WidgetDocument(
            name: "Schedule Briefing",
            family: .small,
            refreshMinutes: 30,
            dataSource: WidgetDataSource(url: "https://api.example.com/schedule.json"),
            root: WidgetNode(type: .text, text: "{{title}}", modifiers: WidgetNodeModifiers(padding: 12)),
            familyLayouts: [
                .medium: WidgetNode(type: .text, text: "{{date.time}} · {{title}}", modifiers: WidgetNodeModifiers(padding: 14))
            ],
            entriesPath: "entries",
            relevance: WidgetRelevance(score: 90, durationMinutes: 60)
        )

        let advice = FichaSmartStackAdvisor.analyze(doc)
        XCTAssertTrue(advice.hasMultiEntryTimeline)
        XCTAssertTrue(advice.hasRemoteDataSource)
        XCTAssertTrue(advice.hasSmartStackRelevance)
        XCTAssertTrue(advice.usesClockTokens)
        XCTAssertEqual(advice.supportedFamilyCount, 2)
        XCTAssertTrue(advice.recommendations.isEmpty)
    }

    func testBuiltInCatalogSummaryReportsConsistentBudgetTotals() {
        let summary = FichaSmartStackAdvisor.analyzeCatalog(FichaPresets.all)

        XCTAssertEqual(summary.totalDocuments, FichaPresets.all.count)
        XCTAssertEqual(
            summary.optimalBudgetCount + summary.moderateBudgetCount + summary.aggressiveBudgetCount,
            summary.totalDocuments
        )
        XCTAssertGreaterThan(summary.optimalBudgetCount, 0)
        XCTAssertGreaterThan(summary.averageEstimatedDailyReloads, 0)
        XCTAssertEqual(summary.advices.count, summary.totalDocuments)
    }
}
