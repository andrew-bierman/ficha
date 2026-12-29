import XCTest
@testable import FichaCore

final class FichaThemeTests: XCTestCase {
    func testPremadeThemesAreValidAndUnique() {
        XCTAssertEqual(FichaThemes.all.count, 16)
        let ids = Set(FichaThemes.all.map(\.id))
        let names = Set(FichaThemes.all.map(\.name))
        XCTAssertEqual(ids.count, FichaThemes.all.count)
        XCTAssertEqual(names.count, FichaThemes.all.count)

        let liquidGlassThemes = FichaThemes.all.filter { $0.background.type == .liquidGlass }
        XCTAssertEqual(liquidGlassThemes.count, 5)

        let validator = FichaValidator()
        for theme in FichaThemes.all {
            XCTAssertTrue(validator.validateTheme(theme).isEmpty, "Premade theme '\(theme.name)' failed validation")
        }
    }

    func testWidgetDocumentDecodesWithoutThemeForBackwardCompatibility() throws {
        let legacyJSON = """
        {
          "name": "Legacy",
          "family": "small",
          "refreshMinutes": 30,
          "accentHex": "#38BDF8",
          "background": { "type": "solid", "hex": "#0F172A" },
          "root": { "type": "text", "text": "Hello" }
        }
        """
        let data = try XCTUnwrap(legacyJSON.data(using: .utf8))
        let doc = try JSONDecoder().decode(WidgetDocument.self, from: data)
        XCTAssertNil(doc.theme)
        XCTAssertEqual(doc.resolvedAccentHex, "#38BDF8")
        XCTAssertEqual(doc.resolvedBackground.type, .solid)
        XCTAssertEqual(doc.resolvedBackground.hex, "#0F172A")
    }

    func testWidgetThemeRoundTripsInDocumentJSON() throws {
        let theme = FichaThemes.sunsetCoral
        let doc = WidgetDocument(
            name: "Themed",
            theme: theme,
            root: WidgetNode(type: .text, text: "Sunset")
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(doc)

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(WidgetDocument.self, from: data)
        XCTAssertEqual(decoded.theme, theme)
        XCTAssertEqual(decoded.resolvedAccentHex, theme.accentHex)
        XCTAssertEqual(decoded.resolvedBackground, theme.background)
    }

    func testThemeResolverAppliesDefaultsAndPreservesExplicitNodeOverrides() {
        let theme = FichaThemes.terminalMono
        let explicitChild = WidgetNode(
            id: "explicit",
            type: .text,
            text: "Override",
            modifiers: WidgetNodeModifiers(
                foregroundHex: "#EF4444",
                weight: .bold,
                design: .serif
            )
        )
        let defaultChild = WidgetNode(
            id: "default",
            type: .text,
            text: "Inherited"
        )
        let root = WidgetNode(
            id: "root",
            type: .vstack,
            children: [explicitChild, defaultChild]
        )
        let doc = WidgetDocument(name: "Mono", theme: theme, root: root)
        let resolved = WidgetThemeResolver.resolve(doc)

        XCTAssertEqual(resolved.background, theme.background)
        XCTAssertEqual(resolved.accentHex, theme.accentHex)
        XCTAssertEqual(resolved.root.spacing, theme.spacing)
        XCTAssertEqual(resolved.root.modifiers?.foregroundHex, theme.foregroundHex)
        XCTAssertEqual(resolved.root.modifiers?.cornerRadius, theme.cornerRadius)
        XCTAssertEqual(resolved.root.modifiers?.border, theme.border)

        let resolvedExplicit = resolved.root.children?[0]
        XCTAssertEqual(resolvedExplicit?.modifiers?.foregroundHex, "#EF4444")
        XCTAssertEqual(resolvedExplicit?.modifiers?.weight, .bold)
        XCTAssertEqual(resolvedExplicit?.modifiers?.design, .serif)

        let resolvedDefault = resolved.root.children?[1]
        XCTAssertNil(resolvedDefault?.modifiers?.foregroundHex)
        XCTAssertEqual(resolvedDefault?.modifiers?.weight, theme.fontWeight)
        XCTAssertEqual(resolvedDefault?.modifiers?.design, theme.fontDesign)
    }

    func testThemeResolverAlsoResolvesFamilyLayouts() {
        let theme = FichaThemes.nordicIce
        let doc = WidgetDocument(
            name: "Multi-Family",
            theme: theme,
            root: WidgetNode(type: .text, text: "Default"),
            familyLayouts: [
                .medium: WidgetNode(
                    type: .hstack,
                    children: [WidgetNode(type: .text, text: "Medium")]
                )
            ]
        )
        let resolved = WidgetThemeResolver.resolve(doc)
        let mediumRoot = resolved.familyLayouts?[.medium]
        XCTAssertEqual(mediumRoot?.modifiers?.foregroundHex, theme.foregroundHex)
        XCTAssertEqual(mediumRoot?.modifiers?.cornerRadius, theme.cornerRadius)
        XCTAssertEqual(mediumRoot?.children?.first?.modifiers?.design, theme.fontDesign)
        XCTAssertEqual(mediumRoot?.children?.first?.modifiers?.weight, theme.fontWeight)
    }

    func testValidatorCatchesInvalidThemeProperties() {
        let badTheme = WidgetTheme(
            name: "   ",
            background: .solid("not-a-hex"),
            accentHex: "bad",
            foregroundHex: "12345",
            cornerRadius: -5,
            spacing: 999
        )
        let doc = WidgetDocument(
            name: "Bad Theme Doc",
            theme: badTheme,
            root: WidgetNode(type: .text, text: "Test")
        )
        let errors = FichaValidator().validate(doc)
        XCTAssertTrue(errors.contains(.emptyName))
        XCTAssertTrue(errors.contains(.invalidHexColor("not-a-hex")))
        XCTAssertTrue(errors.contains(.invalidHexColor("bad")))
        XCTAssertTrue(errors.contains(.invalidHexColor("12345")))
        XCTAssertTrue(errors.contains {
            if case .valueOutOfRange(let detail) = $0 {
                return detail.contains("theme.cornerRadius")
            }
            return false
        })
    }

    @MainActor
    func testThemeStorePersistenceAndJSONRoundTrip() throws {
        let suiteName = "ficha.theme.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = FichaThemeStore(defaults: defaults)
        XCTAssertEqual(store.allThemes.count, FichaThemes.all.count)

        let custom = WidgetTheme(
            name: "Custom Ocean",
            background: .gradient("#0EA5E9", "#1D4ED8"),
            accentHex: "#FDE047",
            foregroundHex: "#FFFFFF",
            fontDesign: .rounded,
            fontWeight: .semibold,
            cornerRadius: 16
        )
        store.upsert(custom)
        XCTAssertEqual(store.customThemes.count, 1)
        XCTAssertEqual(store.allThemes.count, FichaThemes.all.count + 1)

        let json = try store.exportJSON(custom)
        let reloadedStore = FichaThemeStore(defaults: defaults)
        XCTAssertEqual(reloadedStore.customThemes, [custom])

        reloadedStore.delete(id: custom.id)
        XCTAssertTrue(reloadedStore.customThemes.isEmpty)

        let imported = try reloadedStore.importJSON(json)
        XCTAssertEqual(imported, custom)
        XCTAssertEqual(reloadedStore.customThemes, [custom])
    }

    @MainActor
    func testThemeStoreImportRejectsInvalidJSONAndInvalidTheme() throws {
        let suiteName = "ficha.theme.invalid.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = FichaThemeStore(defaults: defaults)
        XCTAssertThrowsError(try store.importJSON("{not valid json"))

        let invalidTheme = WidgetTheme(
            name: "   ",
            background: .solid("not-a-hex"),
            accentHex: "bad",
            foregroundHex: "#FFFFFF"
        )
        let invalidJSON = try store.exportJSON(invalidTheme)
        XCTAssertThrowsError(try store.importJSON(invalidJSON)) { error in
            XCTAssertTrue(error is FichaValidationError)
        }
        XCTAssertTrue(store.customThemes.isEmpty)
    }
}
