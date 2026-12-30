import SwiftUI
import XCTest
@testable import FichaCore

final class RendererPerfParityTests: XCTestCase {
    func testSingleFamilyThemeResolutionMatchesFullDocumentResolutionAcrossAllFamilies() {
        let baseRoot = WidgetNode(
            type: .vstack,
            children: [
                WidgetNode(type: .text, text: "Root"),
                WidgetNode(type: .badge, text: "Live", systemName: "sparkles")
            ]
        )
        let familyLayouts: [WidgetFamilyKind: WidgetNode] = [
            .small: WidgetNode(type: .vstack, children: [WidgetNode(type: .text, text: "Small")]),
            .medium: WidgetNode(type: .hstack, children: [WidgetNode(type: .text, text: "Medium")]),
            .large: WidgetNode(type: .grid, children: [WidgetNode(type: .text, text: "Large")], columns: 2),
            .extraLarge: WidgetNode(type: .vstack, children: [WidgetNode(type: .text, text: "XL")])
        ]
        let document = WidgetDocument(
            name: "Multi-Family Themed",
            family: .medium,
            accentHex: "#112233",
            background: .solid("#000000"),
            theme: FichaThemes.auroraGlass,
            root: baseRoot,
            familyLayouts: familyLayouts
        )

        let fullyResolved = WidgetThemeResolver.resolve(document)
        XCTAssertEqual(document.resolvedAccentHex, fullyResolved.accentHex)
        XCTAssertEqual(document.resolvedBackground, fullyResolved.background)

        for family in WidgetFamilyKind.allCases {
            let fastRoot = FichaDocumentView.resolvedActiveRoot(for: document, family: family)
            let fullRoot = fullyResolved.resolvedRoot(for: family)
            XCTAssertEqual(fastRoot, fullRoot, "Single-family theme resolution diverged for \(family.rawValue)")
        }
    }

    func testUnthemedSingleFamilyResolutionReturnsExactLayout() {
        let smallLayout = WidgetNode(type: .text, text: "Compact")
        let document = WidgetDocument(
            name: "Unthemed",
            family: .medium,
            theme: nil,
            root: WidgetNode(type: .text, text: "Default"),
            familyLayouts: [.small: smallLayout]
        )
        XCTAssertEqual(FichaDocumentView.resolvedActiveRoot(for: document, family: .small), smallLayout)
        XCTAssertEqual(FichaDocumentView.resolvedActiveRoot(for: document, family: .large), document.root)
    }

    func testZeroAllocHexParserHandlesWhitespaceCaseAndAlphaEdgeCases() throws {
        let lower = try XCTUnwrap(Color.hexComponents("\t #ab12ef80 \n"))
        let upper = try XCTUnwrap(Color.hexComponents("#AB12EF80"))
        XCTAssertEqual(lower.red, upper.red, accuracy: 0.0001)
        XCTAssertEqual(lower.green, upper.green, accuracy: 0.0001)
        XCTAssertEqual(lower.blue, upper.blue, accuracy: 0.0001)
        XCTAssertEqual(lower.alpha, upper.alpha, accuracy: 0.0001)

        // Rejects non-ASCII digits and malformed prefixes
        XCTAssertNil(Color.hexComponents("#٣٨BDF8"))
        XCTAssertFalse(Color.isValidHex("  "))
        XCTAssertFalse(Color.isValidHex("#"))
        XCTAssertFalse(Color.isValidHex("FFF"))
        XCTAssertTrue(Color.isValidHex("#fff"))
        XCTAssertTrue(Color.isValidHex("#FFFFFFFF"))
    }
}
