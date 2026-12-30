import XCTest
@testable import FichaCore

final class FichaLifestyleMultiFamilyTests: XCTestCase {
    func testUpgradedLifestyleAndExpandedPresetsSupportMultipleFamiliesWithZeroAuditFindings() throws {
        let expectations: [(WidgetDocument, Set<WidgetFamilyKind>)] = [
            (FichaPresets.retroSplitFlapClock, [.small, .medium, .extraLarge]),
            (FichaPresets.editorialSerifDate, [.small, .medium, .large]),
            (FichaPresets.worldClockTrio, [.small, .medium, .large]),
            (FichaPresets.yearQuarterMonthProgress, [.small, .medium, .large, .accessoryCircular]),
            (FichaPresets.tripCountdownHero, [.small, .medium, .accessoryRectangular]),
            (FichaPresets.habitTallyGrid, [.small, .medium, .large]),
            (FichaPresets.focusSessionCounter, [.small, .medium, .accessoryRectangular]),
            (FichaPresets.vipSpeedDial, [.small, .medium, .large]),
            (FichaPresets.smartHomeScenePad, [.small, .medium, .large]),
            (FichaPresets.multiEventCountdowns, [.small, .medium, .large]),
            (FichaPresets.pomodoroFocusTimer, [.small, .medium, .accessoryRectangular, .accessoryInline]),
            (FichaPresets.quickNotesLinksBar, [.small, .medium, .large])
        ]

        let validator = FichaValidator()
        let auditor = FichaLayoutAuditor()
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

            let findings = auditor.audit(preset)
            XCTAssertTrue(
                findings.isEmpty,
                "\(preset.name) had layout audit findings: \(findings.map { "[\($0.family.rawValue)] \($0.rule.rawValue): \($0.message)" })"
            )

            let data = try encoder.encode(preset)
            let decoded = try decoder.decode(WidgetDocument.self, from: data)
            XCTAssertEqual(decoded.familyLayouts, preset.familyLayouts, "\(preset.name) familyLayouts did not round-trip")
        }
    }
}
