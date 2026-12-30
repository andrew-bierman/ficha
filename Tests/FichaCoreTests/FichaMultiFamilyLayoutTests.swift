import XCTest
@testable import FichaCore

final class FichaMultiFamilyLayoutTests: XCTestCase {
    func testUpgradedCoreAndDataMediaPresetsSupportMultipleFamilies() throws {
        let expectations: [(WidgetDocument, Set<WidgetFamilyKind>)] = [
            (FichaPresets.apiMetricCard, [.small, .medium, .large, .accessoryRectangular]),
            (FichaPresets.countdown, [.small, .medium, .accessoryCircular, .accessoryRectangular]),
            (FichaPresets.sparklineMonitor, [.small, .medium, .large]),
            (FichaPresets.dailyFocus, [.small, .medium, .large]),
            (FichaPresets.interactiveHabitCounter, [.small, .medium, .accessoryCircular]),
            (FichaPresets.liveLaunchCountdown, [.small, .medium, .accessoryRectangular, .accessoryInline]),
            (FichaPresets.weeklyMetricsChart, [.medium, .large, .extraLarge]),
            (FichaPresets.githubRepoPulse, [.small, .medium, .large]),
            (FichaPresets.serviceStatusDeployBoard, [.small, .medium, .large, .extraLarge]),
            (FichaPresets.hourlyTemperatureCurve, [.small, .medium, .large]),
            (FichaPresets.aqiUVMonitor, [.small, .medium, .accessoryCircular, .accessoryRectangular]),
            (FichaPresets.fourAssetWatchlistGrid, [.small, .medium, .large]),
            (FichaPresets.portfolioBreakdownChart, [.medium, .large, .extraLarge])
        ]

        let validator = FichaValidator()
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        for (preset, expectedFamilies) in expectations {
            var actualFamilies: Set<WidgetFamilyKind> = [preset.family]
            if let layouts = preset.familyLayouts {
                actualFamilies.formUnion(layouts.keys)
            }
            XCTAssertTrue(
                expectedFamilies.isSubset(of: actualFamilies),
                "\(preset.name) missing expected families: \(expectedFamilies.subtracting(actualFamilies))"
            )

            let errors = validator.validate(preset)
            XCTAssertTrue(errors.isEmpty, "\(preset.name) failed validation: \(errors)")

            let auditFindings = FichaLayoutAuditor().audit(preset)
            XCTAssertTrue(
                auditFindings.isEmpty,
                "\(preset.name) had layout audit findings: \(auditFindings.map { "[\($0.family.rawValue)] \($0.rule.rawValue): \($0.message)" })"
            )

            let encoded = try encoder.encode(preset)
            let decoded = try decoder.decode(WidgetDocument.self, from: encoded)
            XCTAssertEqual(decoded.familyLayouts, preset.familyLayouts, "\(preset.name) familyLayouts did not round-trip")
        }
    }

    func testMultiFamilyCoverageAcrossCatalogExceedsSeventyPercent() {
        let multiFamilyCount = FichaPresets.all.filter { !($0.familyLayouts ?? [:]).isEmpty }.count
        XCTAssertGreaterThanOrEqual(
            multiFamilyCount,
            37,
            "At least 37 presets should ship multi-family responsive layouts (got \(multiFamilyCount))"
        )
    }
}
