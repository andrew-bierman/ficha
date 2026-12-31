import XCTest
@testable import FichaCore

final class FichaThemeColorAdapterTests: XCTestCase {
    /// Text that sits directly on the widget background (no fill of its own or above it).
    private func bareTextColors(_ node: WidgetNode) -> [String] {
        guard node.modifiers?.background == nil, node.modifiers?.surface == nil, node.type != .zstack else { return [] }
        var colors: [String] = []
        if node.type == .text || node.type == .liveDate, let hex = node.modifiers?.foregroundHex {
            colors.append(hex)
        }
        return colors + (node.children ?? []).flatMap(bareTextColors)
    }

    func testEveryPresetStaysReadableOnLightAndDarkThemes() throws {
        for theme in [FichaThemes.paperLight, FichaThemes.midnightSlate] {
            let surface = try XCTUnwrap(theme.background.hex)
            for entry in FichaPresets.catalog {
                for family in FichaTimelinePlanner.supportedFamilies(for: entry.document) where !family.isAccessory {
                    var document = entry.document
                    document.theme = theme
                    let root = FichaDocumentView.resolvedActiveRoot(for: document, family: family)
                    var bare = root
                    bare.modifiers?.background = nil
                    for hex in bareTextColors(bare) where hex.count == 7 {
                        let ratio = try XCTUnwrap(FichaThemeContrastAuditor.contrastRatio(between: hex, and: surface))
                        XCTAssertGreaterThanOrEqual(ratio, 3, "\(document.name) \(family) \(hex) on \(theme.name)")
                    }
                }
            }
        }
    }

    func testThemeReplacesNeutralsAndPresetAccentButKeepsOtherHues() {
        let root = WidgetNode(id: "root", type: .vstack, children: [
            WidgetNode(id: "white", type: .text, text: "a", modifiers: WidgetNodeModifiers(foregroundHex: "#FFFFFF")),
            WidgetNode(id: "accent", type: .text, text: "b", modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
            WidgetNode(id: "red", type: .text, text: "c", modifiers: WidgetNodeModifiers(foregroundHex: "#DC2626")),
        ])
        let theme = FichaThemes.paperLight
        let resolved = WidgetThemeResolver.resolve(root, theme: theme, originalAccentHex: "#38BDF8")
        XCTAssertEqual(resolved.children?.map { $0.modifiers?.foregroundHex },
                       [theme.foregroundHex, theme.accentHex, "#DC2626"])
    }
}
