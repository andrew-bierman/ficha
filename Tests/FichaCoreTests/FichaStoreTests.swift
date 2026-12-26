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
}
