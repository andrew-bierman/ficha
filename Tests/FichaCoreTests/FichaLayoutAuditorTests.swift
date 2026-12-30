import XCTest
@testable import FichaCore

final class FichaLayoutAuditorTests: XCTestCase {
    private let auditor = FichaLayoutAuditor()

    func testPolicyMatchesEveryWidgetFamilyPreviewSize() {
        for family in WidgetFamilyKind.allCases {
            let policy = FichaFamilySizingPolicy.policy(for: family)
            XCTAssertEqual(policy.family, family)
            XCTAssertEqual(policy.previewSize, family.previewSize)
            XCTAssertGreaterThan(policy.maxFontSize, 0)
            XCTAssertGreaterThan(policy.maxGridColumns, 0)
            if family.isAccessory {
                XCTAssertEqual(policy.minRootPadding, 0)
                XCTAssertLessThanOrEqual(policy.maxRootPadding, 4)
            } else {
                XCTAssertEqual(policy.minRootPadding, 8)
            }
        }
    }

    func testCatchesFrameOverflowFontCeilingGridDensityAndPaddingViolations() {
        let brokenSmall = WidgetDocument(
            name: "Broken Small",
            family: .small,
            root: WidgetNode(
                type: .vstack,
                children: [
                    WidgetNode(
                        type: .text,
                        text: "Huge",
                        modifiers: WidgetNodeModifiers(font: .size(96))
                    ),
                    WidgetNode(
                        type: .shape,
                        shapeKind: .rectangle,
                        modifiers: WidgetNodeModifiers(frame: WidgetFrame(width: 220, height: 190))
                    ),
                    WidgetNode(
                        type: .grid,
                        children: [WidgetNode(type: .text, text: "A")],
                        columns: 4
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 2)
            ),
            familyLayouts: [
                .accessoryCircular: WidgetNode(
                    type: .text,
                    text: "99",
                    modifiers: WidgetNodeModifiers(padding: 12, font: .size(30))
                )
            ]
        )

        let findings = auditor.audit(brokenSmall)
        let smallRules = Set(findings.filter { $0.family == .small }.map(\.rule))
        XCTAssertTrue(smallRules.contains(.edgePadding))
        XCTAssertTrue(smallRules.contains(.fontTooLarge))
        XCTAssertTrue(smallRules.contains(.frameOverflow))
        XCTAssertTrue(smallRules.contains(.gridTooDense))

        let circularRules = Set(findings.filter { $0.family == .accessoryCircular }.map(\.rule))
        XCTAssertTrue(circularRules.contains(.edgePadding))
        XCTAssertTrue(circularRules.contains(.fontTooLarge))
    }

    func testCatchesBadgeLabelBugButtonActionFallbackDoublePaddingAndUnpaddedGlass() {
        let innerStack = WidgetNode(
            type: .vstack,
            children: [
                WidgetNode(
                    type: .badge,
                    systemName: "sparkles",
                    label: "Wrong Property",
                    modifiers: WidgetNodeModifiers(surface: .liquidGlass, cornerRadius: 10)
                ),
                WidgetNode(
                    type: .button,
                    systemName: "arrow.clockwise",
                    action: WidgetNodeAction(type: .refresh)
                ),
                WidgetNode(
                    type: .gauge,
                    value: 150,
                    minValue: 0,
                    maxValue: 100
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )

        let doc = WidgetDocument(
            name: "Subtle Bugs",
            family: .medium,
            background: .liquidGlass,
            dataSource: WidgetDataSource(sampleJSON: #"{"present":"ok"}"#),
            root: WidgetNode(
                type: .vstack,
                children: [
                    innerStack,
                    WidgetNode(type: .text, text: "{{missing_key}} {{present}} {{date.time}} {{state.count|0}}")
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            )
        )

        let findings = auditor.audit(doc)
        let rules = Set(findings.map(\.rule))
        XCTAssertTrue(rules.contains(.doubleRootPadding))
        XCTAssertTrue(rules.contains(.badgeMissingText))
        XCTAssertTrue(rules.contains(.liquidGlassUnpaddedSurface))
        XCTAssertTrue(rules.contains(.buttonAccidentalActionLabel))
        XCTAssertTrue(rules.contains(.gaugeInvalid))
        XCTAssertTrue(rules.contains(.unresolvedSampleToken))
    }

    func testCleanLiquidGlassDocumentPassesWithZeroFindings() {
        let clean = WidgetDocument(
            name: "Clean Glass",
            family: .small,
            background: .liquidGlass,
            dataSource: WidgetDataSource(sampleJSON: #"{"metric":"98%","progress":0.98}"#),
            root: WidgetNode(
                type: .vstack,
                spacing: 8,
                alignment: .leading,
                children: [
                    WidgetNode(
                        type: .hstack,
                        children: [
                            WidgetNode(
                                type: .badge,
                                text: "HEALTH",
                                systemName: "heart.fill",
                                modifiers: WidgetNodeModifiers(
                                    padding: 6,
                                    surface: .liquidGlass,
                                    cornerRadius: 10,
                                    font: .style("caption2"),
                                    weight: .semibold
                                )
                            ),
                            WidgetNode(type: .spacer),
                            WidgetNode(
                                type: .button,
                                systemName: "arrow.clockwise",
                                label: "",
                                action: WidgetNodeAction(type: .refresh),
                                modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10)
                            )
                        ]
                    ),
                    WidgetNode(
                        type: .text,
                        text: "{{metric}}",
                        modifiers: WidgetNodeModifiers(font: .size(32), weight: .bold, design: .rounded, monospacedDigit: true)
                    ),
                    WidgetNode(
                        type: .gauge,
                        label: "Readiness",
                        valueTemplate: "{{progress}}",
                        minValue: 0,
                        maxValue: 1,
                        gaugeStyle: .linear
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            )
        )

        XCTAssertTrue(auditor.audit(clean).isEmpty, "Clean Liquid Glass doc should have zero findings, got: \(auditor.audit(clean))")
    }

    func testAllBuiltInCatalogPresetsHaveZeroSizingErrorsOrWarnings() {
        let report = auditor.auditReport(FichaPresets.all)
        XCTAssertEqual(
            report.errorCount,
            0,
            "Built-in catalog has blocking sizing errors: \(report.findings.filter { $0.severity == .error }.map { "\($0.documentName) [\($0.family.rawValue)]: \($0.message)" })"
        )
        XCTAssertEqual(
            report.warningCount,
            0,
            "Built-in catalog has layout audit warnings: \(report.findings.filter { $0.severity == .warning }.map { "\($0.documentName) [\($0.family.rawValue)] \($0.rule.rawValue): \($0.message)" })"
        )
        XCTAssertEqual(report.cleanDocuments, FichaPresets.all.count)
    }

    func testCatchesChartImageAndWebhookViolationsAndExportsJSONReport() throws {
        let doc = WidgetDocument(
            name: "Media & Chart Bugs",
            family: .medium,
            root: WidgetNode(
                type: .vstack,
                children: [
                    WidgetNode(type: .chart, chartType: .bar),
                    WidgetNode(type: .sparkline, values: [1.0, .nan]),
                    WidgetNode(type: .image),
                    WidgetNode(
                        type: .button,
                        systemName: "link",
                        label: "Open",
                        action: WidgetNodeAction(type: .webhook)
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            )
        )

        let report = auditor.auditReport([doc])
        XCTAssertEqual(report.totalDocuments, 1)
        XCTAssertEqual(report.cleanDocuments, 0)
        XCTAssertEqual(report.errorCount, 2)
        XCTAssertEqual(report.warningCount, 2)
        XCTAssertEqual(report.findingsByRule[FichaLayoutRule.chartInvalid.rawValue], 2)
        XCTAssertEqual(report.findingsByRule[FichaLayoutRule.imageMissingURL.rawValue], 1)
        XCTAssertEqual(report.findingsByRule[FichaLayoutRule.actionMissingURL.rawValue], 1)

        let json = try auditor.jsonReport([doc])
        let data = try XCTUnwrap(json.data(using: .utf8))
        let decoded = try JSONDecoder().decode(FichaLayoutAuditReport.self, from: data)
        XCTAssertEqual(decoded, report)
    }
}
