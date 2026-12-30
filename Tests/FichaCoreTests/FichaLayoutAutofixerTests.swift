import XCTest
@testable import FichaCore

final class FichaLayoutAutofixerTests: XCTestCase {
    func testAutofixerRemediatesAllNineAutoFixableRulesToZeroFindingsAndIsIdempotent() {
        let brokenDoc = WidgetDocument(
            name: "Broken Liquid Glass Draft",
            family: .small,
            background: .liquidGlass,
            root: WidgetNode(
                type: .vstack,
                children: [
                    WidgetNode(
                        type: .vstack,
                        children: [
                            WidgetNode(
                                type: .badge,
                                systemName: "sparkles",
                                label: "Status",
                                modifiers: WidgetNodeModifiers(surface: .liquidGlass)
                            ),
                            WidgetNode(
                                type: .button,
                                systemName: "arrow.clockwise",
                                action: WidgetNodeAction(type: .refresh)
                            ),
                            WidgetNode(
                                type: .text,
                                text: "Huge",
                                modifiers: WidgetNodeModifiers(font: .size(92))
                            ),
                            WidgetNode(
                                type: .shape,
                                shapeKind: .rectangle,
                                modifiers: WidgetNodeModifiers(frame: WidgetFrame(width: 240, height: 220))
                            ),
                            WidgetNode(
                                type: .grid,
                                children: [WidgetNode(type: .text, text: "A")],
                                columns: 5
                            ),
                            WidgetNode(
                                type: .gauge,
                                value: 180,
                                minValue: 10,
                                maxValue: 5
                            )
                        ],
                        modifiers: WidgetNodeModifiers(padding: 14)
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 36)
            ),
            familyLayouts: [
                .accessoryCircular: WidgetNode(
                    type: .text,
                    text: "99",
                    modifiers: WidgetNodeModifiers(padding: 16, font: .size(34))
                )
            ]
        )

        let before = FichaLayoutAuditor().audit(brokenDoc)
        XCTAssertFalse(before.isEmpty, "Fixture should trigger multiple audit findings before autofix")

        let firstPass = FichaLayoutAutofixer.fix(brokenDoc)
        XCTAssertFalse(firstPass.appliedFixes.isEmpty)
        XCTAssertTrue(
            firstPass.isClean,
            "Autofixed document should have zero remaining findings, got: \(firstPass.remainingFindings)"
        )
        XCTAssertTrue(
            FichaValidator().validate(firstPass.document).isEmpty,
            "Autofixed document must pass FichaValidator cleanly"
        )

        let fixedRules = Set(firstPass.appliedFixes.map(\.rule))
        XCTAssertTrue(fixedRules.contains(.edgePadding))
        XCTAssertTrue(fixedRules.contains(.doubleRootPadding))
        XCTAssertTrue(fixedRules.contains(.liquidGlassUnpaddedSurface))
        XCTAssertTrue(fixedRules.contains(.badgeMissingText))
        XCTAssertTrue(fixedRules.contains(.buttonAccidentalActionLabel))
        XCTAssertTrue(fixedRules.contains(.fontTooLarge))
        XCTAssertTrue(fixedRules.contains(.frameOverflow))
        XCTAssertTrue(fixedRules.contains(.gridTooDense))
        XCTAssertTrue(fixedRules.contains(.gaugeInvalid))

        // Verify badge label migration preserved user text.
        let badge = firstPass.document.root.children?.first?.children?.first
        XCTAssertEqual(badge?.text, "Status")
        XCTAssertNil(badge?.label)

        // Verify strict idempotence on second pass.
        let secondPass = FichaLayoutAutofixer.fix(firstPass.document)
        XCTAssertTrue(secondPass.appliedFixes.isEmpty, "Autofix must be strictly idempotent")
        XCTAssertEqual(secondPass.document, firstPass.document)
        XCTAssertTrue(secondPass.isClean)
    }

    func testAutofixerIsStrictNoOpAcrossEntireBuiltInCatalog() {
        for preset in FichaPresets.all {
            let result = FichaLayoutAutofixer.fix(preset)
            XCTAssertTrue(
                result.appliedFixes.isEmpty,
                "Built-in preset '\(preset.name)' should require zero autofixes, got: \(result.appliedFixes)"
            )
            XCTAssertEqual(result.document, preset, "Built-in preset '\(preset.name)' should not be mutated")
            XCTAssertTrue(result.isClean, "Built-in preset '\(preset.name)' should remain audit-clean")
        }
    }

    func testAutofixerPreservesNonAutoFixableFindingsWhileCleaningSizingViolations() {
        let doc = WidgetDocument(
            name: "Mixed Issues",
            family: .medium,
            dataSource: WidgetDataSource(sampleJSON: #"{"ok":"yes"}"#),
            root: WidgetNode(
                type: .vstack,
                children: [
                    WidgetNode(type: .text, text: "{{missing_field}}", modifiers: WidgetNodeModifiers(font: .size(80))),
                    WidgetNode(type: .image)
                ],
                modifiers: WidgetNodeModifiers(padding: 2)
            )
        )

        let result = FichaLayoutAutofixer.fix(doc)
        let appliedRules = Set(result.appliedFixes.map(\.rule))
        XCTAssertTrue(appliedRules.contains(.edgePadding))
        XCTAssertTrue(appliedRules.contains(.fontTooLarge))

        let remainingRules = Set(result.remainingFindings.map(\.rule))
        XCTAssertEqual(remainingRules, [.unresolvedSampleToken, .imageMissingURL])
        XCTAssertFalse(result.isClean)
    }
}
