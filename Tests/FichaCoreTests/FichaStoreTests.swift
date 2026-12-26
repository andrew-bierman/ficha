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

    func testSeedsFivePresetsOnFirstLaunch() {
        let store = FichaStore(defaults: defaults)
        XCTAssertEqual(store.documents.count, 5)
    }

    func testUpsertDeleteAndExportImportRoundTrip() throws {
        let store = FichaStore(defaults: defaults)
        let custom = WidgetDocument(
            name: "Custom Note",
            family: .small,
            refreshMinutes: 30,
            accentHex: "#22D3EE",
            background: .solid("#09090B"),
            root: WidgetNode(type: .text, text: "Hello Ficha")
        )

        store.upsert(custom)
        XCTAssertEqual(store.documents.count, 6)
        XCTAssertEqual(store.document(id: custom.id)?.name, "Custom Note")

        let exported = try store.exportJSON(custom)
        store.delete(id: custom.id)
        XCTAssertNil(store.document(id: custom.id))

        let imported = try store.importJSON(exported)
        XCTAssertEqual(imported.id, custom.id)
        XCTAssertEqual(store.document(id: custom.id)?.name, "Custom Note")
    }
}
