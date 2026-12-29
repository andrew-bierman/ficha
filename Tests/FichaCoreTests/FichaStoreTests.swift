import XCTest
@testable import FichaCore

@MainActor
final class FichaStoreTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.biermancollective.ficha.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testSeedsPresetsOnFirstLaunch() {
        let store = FichaStore(defaults: defaults)
        XCTAssertEqual(store.documents.count, FichaPresets.all.count)
    }

    func testUpsertDeleteAndExportImportRoundTrip() throws {
        let store = FichaStore(defaults: defaults)
        let initialCount = store.documents.count
        let custom = WidgetDocument(
            name: "Custom Note",
            family: .small,
            refreshMinutes: 30,
            accentHex: "#22D3EE",
            background: .solid("#09090B"),
            root: WidgetNode(type: .text, text: "Hello Ficha")
        )

        store.upsert(custom)
        XCTAssertEqual(store.documents.count, initialCount + 1)
        XCTAssertEqual(store.document(id: custom.id)?.name, "Custom Note")

        let exported = try store.exportJSON(custom)
        store.delete(id: custom.id)
        XCTAssertNil(store.document(id: custom.id))

        let imported = try store.importJSON(exported)
        XCTAssertEqual(imported.id, custom.id)
        XCTAssertEqual(store.document(id: custom.id)?.name, "Custom Note")
    }

    func testUpsertUpdatesExistingInPlaceAndPersistsAcrossInstances() {
        let store = FichaStore(defaults: defaults)
        var doc = WidgetDocument(
            name: "Initial",
            family: .small,
            refreshMinutes: 15,
            accentHex: "#22D3EE",
            background: .solid("#09090B"),
            root: WidgetNode(type: .text, text: "v1")
        )
        store.upsert(doc)
        let countAfterInsert = store.documents.count
        XCTAssertEqual(store.documents.first?.id, doc.id)

        doc.name = "Updated"
        store.upsert(doc)
        XCTAssertEqual(store.documents.count, countAfterInsert)
        XCTAssertEqual(store.document(id: doc.id)?.name, "Updated")

        let reloaded = FichaStore(defaults: defaults)
        XCTAssertEqual(reloaded.document(id: doc.id)?.name, "Updated")
    }

    func testDeletingAllDoesNotReseedAndRestorePresetsPreservesCustom() {
        let store = FichaStore(defaults: defaults)
        for doc in store.documents {
            store.delete(id: doc.id)
        }
        XCTAssertTrue(store.documents.isEmpty)

        let relaunched = FichaStore(defaults: defaults)
        XCTAssertTrue(relaunched.documents.isEmpty, "Deleting all widgets must not silently re-seed presets")

        let custom = WidgetDocument(name: "Keep Me", root: WidgetNode(type: .text, text: "Custom"))
        relaunched.upsert(custom)
        relaunched.restorePresets()

        XCTAssertNotNil(relaunched.document(id: custom.id))
        XCTAssertEqual(relaunched.documents.count, FichaPresets.all.count + 1)
    }

    func testImportInvalidJSONThrowsWithoutMutatingStore() {
        let store = FichaStore(defaults: defaults)
        let initialCount = store.documents.count

        XCTAssertThrowsError(try store.importJSON("{ \"name\": \"\", \"root\": { \"type\": \"text\" } }")) { error in
            XCTAssertEqual(error as? FichaValidationError, .emptyName)
        }
        XCTAssertEqual(store.documents.count, initialCount)
    }

    func testLoadDocumentsSkipsMalformedEntriesWhileKeepingValidOnes() throws {
        let valid = WidgetDocument(name: "Valid", root: WidgetNode(type: .text, text: "OK"))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let validData = try encoder.encode(valid)
        let validJSON = String(decoding: validData, as: UTF8.self)
        let mixedPayload = "[\(validJSON), {\"bad\": true}]"
        defaults.set(Data(mixedPayload.utf8), forKey: FichaStore.storageKey)

        let store = FichaStore(defaults: defaults)
        XCTAssertEqual(store.documents.map(\.id), [valid.id])
    }

    func testIndexedLookupTracksMutationsAndNoOpDeleteOrRestoreDoesNotCorruptState() {
        let store = FichaStore(defaults: defaults)
        let missingID = UUID()
        let beforeCount = store.documents.count

        // No-op delete and no-op restorePresets leave documents and index consistent.
        store.delete(id: missingID)
        store.restorePresets()
        XCTAssertEqual(store.documents.count, beforeCount)
        XCTAssertNil(store.document(id: missingID))

        for preset in FichaPresets.all {
            XCTAssertEqual(store.document(id: preset.id)?.id, preset.id)
        }
    }
}
