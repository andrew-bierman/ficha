import XCTest
@testable import FichaCore

final class FichaStateStoreTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: FichaStateStore!

    override func setUp() {
        super.setUp()
        suiteName = "com.biermancollective.ficha.statetests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = FichaStateStore(defaults: defaults)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        store = nil
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testSanitizedKeyValidation() {
        XCTAssertEqual(FichaStateStore.sanitizedKey("  habit_1-ok  "), "habit_1-ok")
        XCTAssertNil(FichaStateStore.sanitizedKey(""))
        XCTAssertNil(FichaStateStore.sanitizedKey("   "))
        XCTAssertNil(FichaStateStore.sanitizedKey("a.b"))
        XCTAssertNil(FichaStateStore.sanitizedKey("bad key"))
        XCTAssertEqual(FichaStateStore.sanitizedKey(String(repeating: "a", count: FichaStateStore.maxKeyLength)), String(repeating: "a", count: FichaStateStore.maxKeyLength))
        XCTAssertNil(FichaStateStore.sanitizedKey(String(repeating: "a", count: FichaStateStore.maxKeyLength + 1)))
    }

    func testBoolAndToggleState() {
        XCTAssertFalse(store.bool(forKey: "done"))
        XCTAssertTrue(store.bool(forKey: "done", defaultValue: true))

        XCTAssertTrue(store.toggleBool(forKey: "done"))
        XCTAssertTrue(store.bool(forKey: "done"))
        XCTAssertFalse(store.toggleBool(forKey: "done"))
        XCTAssertFalse(store.bool(forKey: "done"))

        store.setBool(true, forKey: "done")
        XCTAssertTrue(store.bool(forKey: "done"))
    }

    func testIncrementDoubleClampsAndIgnoresNonFinite() {
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: 3), 3)
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: -1.5), 1.5)
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: .nan), 1.5)
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: .infinity), 1.5)

        XCTAssertEqual(store.incrementDouble(forKey: "count", by: FichaStateStore.maxMagnitude * 2), FichaStateStore.maxMagnitude)
        XCTAssertEqual(store.incrementDouble(forKey: "neg", by: -FichaStateStore.maxMagnitude * 2), -FichaStateStore.maxMagnitude)
    }

    func testSetStringTruncatesAndRemoveValueClears() {
        let long = String(repeating: "x", count: FichaStateStore.maxStringLength + 50)
        store.setString(long, forKey: "note")
        XCTAssertEqual(store.string(forKey: "note")?.count, FichaStateStore.maxStringLength)

        let snapshot = store.allValues()
        XCTAssertEqual(snapshot["note"] as? String, String(repeating: "x", count: FichaStateStore.maxStringLength))

        store.removeValue(forKey: "note")
        XCTAssertNil(store.string(forKey: "note"))
    }

    func testKeyCountCapEnforced() {
        for index in 0..<FichaStateStore.maxKeyCount {
            store.setBool(true, forKey: "k_\(index)")
        }
        store.setBool(true, forKey: "overflow_key")
        XCTAssertFalse(store.bool(forKey: "overflow_key"))

        // Updating an existing key remains allowed even at capacity.
        store.setBool(false, forKey: "k_0")
        XCTAssertFalse(store.bool(forKey: "k_0", defaultValue: true))
    }
}
