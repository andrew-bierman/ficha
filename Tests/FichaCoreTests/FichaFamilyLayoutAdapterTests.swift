import SwiftUI
import XCTest
@testable import FichaCore

final class FichaFamilyLayoutAdapterTests: XCTestCase {
    private let validator = FichaValidator()
    private let auditor = FichaLayoutAuditor()

    func testExpandingSingleFamilyMinimalClockCoversAllSevenFamiliesCleanly() {
        let expanded = FichaFamilyLayoutAdapter.expanding(FichaPresets.minimalClock)
        let supported = FichaTimelinePlanner.supportedFamilies(for: expanded)

        XCTAssertEqual(Set(supported), Set(WidgetFamilyKind.allCases))
        XCTAssertTrue(validator.validate(expanded).isEmpty, "Expanded minimalClock must pass FichaValidator")
        XCTAssertTrue(auditor.audit(expanded).isEmpty, "Expanded minimalClock must have 0 layout audit errors/warnings")
    }

    func testExpandingPreservesExistingHandCraftedLayoutsByDefault() {
        let original = FichaPresets.glassRoHealthReadiness
        let originalMedium = original.familyLayouts?[.medium]
        XCTAssertNotNil(originalMedium)

        let expanded = FichaFamilyLayoutAdapter.expanding(original, overwriteExisting: false)
        XCTAssertEqual(expanded.familyLayouts?[.medium], originalMedium)
        XCTAssertEqual(Set(FichaTimelinePlanner.supportedFamilies(for: expanded)), Set(WidgetFamilyKind.allCases))
        XCTAssertTrue(auditor.audit(expanded).isEmpty)
    }

    func testAdaptingOversizedWidgetSanitizesPaddingFramesFontsGridsAndLockScreen() {
        let oversized = WidgetDocument(
            name: "Oversized Dashboard",
            family: .extraLarge,
            root: WidgetNode(
                type: .vstack,
                spacing: 12,
                children: [
                    WidgetNode(
                        type: .text,
                        text: "LIVE",
                        modifiers: WidgetNodeModifiers(font: .size(96), weight: .black)
                    ),
                    WidgetNode(
                        type: .grid,
                        children: [
                            WidgetNode(type: .text, text: "A"),
                            WidgetNode(type: .text, text: "B"),
                            WidgetNode(type: .text, text: "C"),
                            WidgetNode(type: .text, text: "D"),
                            WidgetNode(type: .text, text: "E")
                        ],
                        columns: 5,
                        modifiers: WidgetNodeModifiers(frame: WidgetFrame(width: 600, height: 280))
                    ),
                    WidgetNode(
                        type: .gauge,
                        label: "Load",
                        value: 1.5,
                        minValue: 0,
                        maxValue: 1,
                        gaugeStyle: .circular
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 30)
            )
        )

        let adapted = FichaFamilyLayoutAdapter.expanding(oversized, overwriteExisting: true)
        XCTAssertTrue(validator.validate(adapted).isEmpty)
        let findings = auditor.audit(adapted)
        XCTAssertTrue(findings.isEmpty, "Unexpected findings: \(findings.map(\.message))")

        let smallRoot = adapted.resolvedRoot(for: .small)
        XCTAssertLessThanOrEqual(smallRoot.modifiers?.padding ?? 0, FichaFamilySizingPolicy.policy(for: .small).maxRootPadding)

        let inlineRoot = adapted.resolvedRoot(for: .accessoryInline)
        XCTAssertEqual(inlineRoot.type, .hstack)
        XCTAssertEqual(inlineRoot.modifiers?.padding, 0)

        let circularRoot = adapted.resolvedRoot(for: .accessoryCircular)
        XCTAssertEqual(circularRoot.children?.first?.type, .gauge)
    }

    func testAllBuiltInPresetsExpandToAllSevenFamiliesWithZeroValidationOrAuditIssues() {
        for preset in FichaPresets.all {
            let expanded = FichaFamilyLayoutAdapter.expanding(preset)
            let validationErrors = validator.validate(expanded)
            XCTAssertTrue(
                validationErrors.isEmpty,
                "Preset '\(preset.name)' failed validation after 7-family expansion: \(validationErrors)"
            )
            let findings = auditor.audit(expanded)
            XCTAssertTrue(
                findings.isEmpty,
                "Preset '\(preset.name)' had audit findings after 7-family expansion: \(findings.map { "\($0.family.rawValue):\($0.rule.rawValue): \($0.message)" })"
            )
        }
    }

    @MainActor
    func testAdaptedFamiliesRenderThroughImageRenderer() {
        let expanded = FichaFamilyLayoutAdapter.expanding(FichaPresets.minimalClock)
        for family in WidgetFamilyKind.allCases {
            let view = FichaDocumentView(document: expanded, family: family, data: [:])
                .frame(width: family.previewSize.width, height: family.previewSize.height)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 1.0
            XCTAssertNotNil(renderer.cgImage, "Expected non-nil rendered CGImage for adapted family \(family.rawValue)")
        }
    }
}
