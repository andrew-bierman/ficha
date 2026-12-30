import XCTest
@testable import FichaCore

final class FichaCatalogPackTests: XCTestCase {
    private let codec = FichaCatalogPackCodec()
    private let fixedDate = Date(timeIntervalSince1970: 1_735_000_000)

    func testEncodeDecodeRoundTripPreservesDocumentsAndCustomThemes() throws {
        var customDoc = FichaPresets.glassRoHealthReadiness
        customDoc.id = UUID(uuidString: "A1000000-0000-0000-0000-000000000001")!
        customDoc.updatedAt = fixedDate

        let customTheme = WidgetTheme(
            id: UUID(uuidString: "B1000000-0000-0000-0000-000000000001")!,
            name: "Obsidian Frost",
            background: .solid("#090D16"),
            accentHex: "#38BDF8",
            foregroundHex: "#F8FAFC",
            fontDesign: .rounded,
            fontWeight: .semibold,
            cornerRadius: 18
        )

        let pack = FichaCatalogPack(
            id: UUID(uuidString: "C1000000-0000-0000-0000-000000000001")!,
            name: "Morning Desk Pack",
            summary: "Health & obsidian studio bundle",
            author: "Ficha Tests",
            exportedAt: fixedDate,
            documents: [customDoc],
            themes: [customTheme]
        )

        let json = try codec.encode(pack)
        let decoded = try codec.decode(json)

        XCTAssertEqual(decoded, pack)
        XCTAssertEqual(decoded.schemaVersion, FichaCatalogPack.currentSchemaVersion)
        XCTAssertEqual(decoded.documents.count, 1)
        XCTAssertEqual(decoded.themes.count, 1)
    }

    func testStarterLiquidGlassPackRoundTripsAndPassesPreflight() throws {
        let pack = FichaCatalogPackCodec.starterPack(
            name: "Liquid Glass Showcase",
            liquidGlassOnly: true,
            exportedAt: fixedDate
        )

        XCTAssertGreaterThanOrEqual(pack.documents.count, 35)
        XCTAssertGreaterThanOrEqual(pack.themes.count, 9)
        XCTAssertTrue(codec.validate(pack).isEmpty)

        let preflight = codec.preflight(pack)
        XCTAssertTrue(preflight.isProductionReady, "Built-in starter pack must pass FichaLayoutAuditor with 0 errors and 0 warnings")
        XCTAssertEqual(preflight.documentCount, pack.documents.count)
        XCTAssertEqual(preflight.liquidGlassDocumentCount, pack.documents.count)
        XCTAssertGreaterThanOrEqual(preflight.multiFamilyDocumentCount, 30)
        XCTAssertEqual(preflight.contrastReport.dynamicThemes, preflight.themeCount)

        let json = try codec.encode(pack)
        let decoded = try codec.decode(json)
        XCTAssertEqual(decoded.documents.count, pack.documents.count)
        XCTAssertEqual(decoded.themes.count, pack.themes.count)
    }

    func testValidationRejectsUnsupportedSchemaEmptyAndDuplicateIDs() {
        let doc = WidgetDocument(
            id: UUID(uuidString: "A2000000-0000-0000-0000-000000000001")!,
            name: "Duplicate Doc",
            family: .small,
            root: WidgetNode(
                type: .vstack,
                children: [WidgetNode(type: .text, text: "Hello")],
                modifiers: WidgetNodeModifiers(padding: 12)
            )
        )
        let theme = WidgetTheme(
            id: UUID(uuidString: "B2000000-0000-0000-0000-000000000001")!,
            name: "Duplicate Theme",
            background: .solid("#0F172A"),
            accentHex: "#38BDF8",
            foregroundHex: "#FFFFFF"
        )

        let badPack = FichaCatalogPack(
            schemaVersion: 99,
            name: "   ",
            documents: [doc, doc],
            themes: [theme, theme]
        )

        let errors = codec.validate(badPack)
        XCTAssertTrue(errors.contains(.unsupportedSchemaVersion(found: 99, maxSupported: FichaCatalogPack.currentSchemaVersion)))
        XCTAssertTrue(errors.contains(.emptyPackName))
        XCTAssertTrue(errors.contains(.duplicateDocumentID(doc.id)))
        XCTAssertTrue(errors.contains(.duplicateThemeID(theme.id)))

        let emptyPack = FichaCatalogPack(name: "Empty", documents: [], themes: [])
        XCTAssertEqual(codec.validate(emptyPack), [.emptyPack])
    }

    func testDecodeRejectsOversizedPayloadAndInvalidNestedDocument() {
        let oversized = String(repeating: " ", count: FichaCatalogPackCodec.maxPackBytes + 1)
        XCTAssertThrowsError(try codec.decode(oversized)) { error in
            XCTAssertEqual(
                error as? FichaCatalogPackError,
                .packTooLarge(bytes: FichaCatalogPackCodec.maxPackBytes + 1, limit: FichaCatalogPackCodec.maxPackBytes)
            )
        }

        let badDocJSON = """
        {
          "name": "Broken Pack",
          "documents": [
            {
              "name": "Bad Hex",
              "family": "small",
              "accentHex": "NOT_A_COLOR",
              "root": { "type": "text", "text": "Hi" }
            }
          ]
        }
        """
        XCTAssertThrowsError(try codec.decode(badDocJSON)) { error in
            guard case .invalidDocument(_, let docName, let docErrors)? = error as? FichaCatalogPackError else {
                return XCTFail("Expected .invalidDocument, got \(error)")
            }
            XCTAssertEqual(docName, "Bad Hex")
            XCTAssertTrue(docErrors.contains(.invalidHexColor("NOT_A_COLOR")))
        }
    }

    func testPreflightDetectsLayoutWarningsAndStaticContrastGrades() {
        let unpaddedDoc = WidgetDocument(
            name: "Unpadded Small",
            family: .small,
            theme: FichaThemes.paperLight,
            root: WidgetNode(type: .text, text: "Tight")
        )
        let pack = FichaCatalogPack(
            name: "Audit Check",
            documents: [unpaddedDoc],
            themes: []
        )

        let preflight = codec.preflight(pack)
        XCTAssertFalse(preflight.isProductionReady)
        XCTAssertGreaterThan(preflight.layoutReport.errorCount, 0)
        // Attached document themes are included in contrast preflight even when `pack.themes` is empty.
        XCTAssertEqual(preflight.themeCount, 1)
        XCTAssertEqual(preflight.contrastReport.aaaCompliantStaticThemes, 1)
    }

    @MainActor
    func testImportPackRespectsOverwriteFlagProtectsBuiltInThemesAndIsAtomicOnError() throws {
        let suiteName = "com.biermancollective.ficha.packtests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let docStore = FichaStore(defaults: defaults, seedPresets: false)
        let themeStore = FichaThemeStore(defaults: defaults)

        let customDocID = UUID(uuidString: "A3000000-0000-0000-0000-000000000001")!
        let customThemeID = UUID(uuidString: "B3000000-0000-0000-0000-000000000001")!

        let originalDoc = WidgetDocument(
            id: customDocID,
            name: "Original Widget",
            family: .small,
            root: WidgetNode(
                type: .vstack,
                children: [WidgetNode(type: .text, text: "v1")],
                modifiers: WidgetNodeModifiers(padding: 12)
            ),
            updatedAt: fixedDate
        )
        let customTheme = WidgetTheme(
            id: customThemeID,
            name: "Custom Midnight",
            background: .solid("#0B1120"),
            accentHex: "#38BDF8",
            foregroundHex: "#F8FAFC"
        )

        let pack = FichaCatalogPack(
            name: "Team Sync Pack",
            exportedAt: fixedDate,
            documents: [originalDoc],
            themes: [customTheme, FichaThemes.liquidGlass]
        )
        let json = try codec.encode(pack)

        let firstSummary = try codec.importPack(json, into: docStore, themeStore: themeStore, overwriteExisting: false)
        XCTAssertEqual(firstSummary.importedDocumentIDs, [customDocID])
        XCTAssertEqual(firstSummary.importedThemeIDs, [customThemeID])
        XCTAssertTrue(firstSummary.skippedDuplicateDocumentIDs.isEmpty)
        XCTAssertEqual(firstSummary.skippedDuplicateThemeIDs, [FichaThemes.liquidGlass.id])
        XCTAssertEqual(docStore.documents.count, 1)
        XCTAssertEqual(themeStore.customThemes.count, 1)

        var updatedDoc = originalDoc
        updatedDoc.name = "Updated Widget"
        let updatedPack = FichaCatalogPack(
            name: "Team Sync Pack v2",
            exportedAt: fixedDate,
            documents: [updatedDoc],
            themes: [customTheme]
        )
        let updatedJSON = try codec.encode(updatedPack)

        // With overwriteExisting == false, existing doc & theme are preserved.
        let skipSummary = try codec.importPack(updatedJSON, into: docStore, themeStore: themeStore, overwriteExisting: false)
        XCTAssertTrue(skipSummary.importedDocumentIDs.isEmpty)
        XCTAssertEqual(skipSummary.skippedDuplicateDocumentIDs, [customDocID])
        XCTAssertEqual(skipSummary.skippedDuplicateThemeIDs, [customThemeID])
        XCTAssertEqual(docStore.document(id: customDocID)?.name, "Original Widget")

        // With overwriteExisting == true, existing doc is updated in place.
        let overwriteSummary = try codec.importPack(updatedJSON, into: docStore, themeStore: themeStore, overwriteExisting: true)
        XCTAssertEqual(overwriteSummary.importedDocumentIDs, [customDocID])
        XCTAssertEqual(docStore.document(id: customDocID)?.name, "Updated Widget")

        // Invalid pack throws without mutating either store.
        XCTAssertThrowsError(try codec.importPack("{ \"name\": \"\" }", into: docStore, themeStore: themeStore))
        XCTAssertEqual(docStore.documents.count, 1)
        XCTAssertEqual(themeStore.customThemes.count, 1)
    }

    func testLooksLikePackJSONDistinguishesPacksFromSingleDocuments() throws {
        let pack = FichaCatalogPackCodec.starterPack(name: "Probe Pack", liquidGlassOnly: true, exportedAt: fixedDate)
        let packJSON = try codec.encode(pack)
        XCTAssertTrue(FichaCatalogPackCodec.looksLikePackJSON(packJSON))
        XCTAssertTrue(FichaCatalogPackCodec.looksLikePackJSON("{\"name\":\"Minimal\",\"documents\":[]}"))
        XCTAssertTrue(FichaCatalogPackCodec.looksLikePackJSON("{\"schemaVersion\":1,\"name\":\"Empty\"}"))

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let singleDocData = try encoder.encode(FichaPresets.minimalClock)
        let singleDocJSON = String(decoding: singleDocData, as: UTF8.self)
        XCTAssertFalse(FichaCatalogPackCodec.looksLikePackJSON(singleDocJSON))
        XCTAssertFalse(FichaCatalogPackCodec.looksLikePackJSON("[]"))
        XCTAssertFalse(FichaCatalogPackCodec.looksLikePackJSON(""))
        XCTAssertFalse(FichaCatalogPackCodec.looksLikePackJSON("{bad"))
    }
}
