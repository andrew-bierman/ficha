import XCTest
@testable import FichaCore

final class FichaPayloadCacheTests: XCTestCase {
    private var directory: URL!
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() {
        super.setUp()
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("FichaPayloadCacheTests-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
        directory = nil
        super.tearDown()
    }

    private func fileNames() throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: directory.path)
    }

    // MARK: Round trip

    func testRoundTripReturnsDataAndStoreDate() {
        let cache = FichaPayloadCache(directory: directory)
        cache.store(Data("payload".utf8), for: "a", now: now)

        let entry = cache.load(key: "a", now: now.addingTimeInterval(60))
        XCTAssertEqual(entry, FichaPayloadCache.Entry(data: Data("payload".utf8), storedAt: now))
    }

    func testStoreReplacesPreviousEntry() throws {
        let cache = FichaPayloadCache(directory: directory)
        let later = now.addingTimeInterval(60)
        cache.store(Data("old and longer".utf8), for: "a", now: now)
        cache.store(Data("new".utf8), for: "a", now: later)

        XCTAssertEqual(cache.load(key: "a", now: later), FichaPayloadCache.Entry(data: Data("new".utf8), storedAt: later))
        XCTAssertEqual(try fileNames().count, 1)
    }

    func testKeysAreIsolated() {
        let cache = FichaPayloadCache(directory: directory)
        cache.store(Data("A".utf8), for: "a", now: now)
        cache.store(Data("B".utf8), for: "b", now: now)

        XCTAssertEqual(cache.load(key: "a", now: now)?.data, Data("A".utf8))
        XCTAssertEqual(cache.load(key: "b", now: now)?.data, Data("B".utf8))
        XCTAssertNil(cache.load(key: "c", now: now))
    }

    // MARK: Expiry

    func testEntriesExpireAfterMaxAge() {
        let cache = FichaPayloadCache(directory: directory, maxAge: 100)
        cache.store(Data("A".utf8), for: "a", now: now)

        XCTAssertNotNil(cache.load(key: "a", now: now.addingTimeInterval(100)))
        XCTAssertNil(cache.load(key: "a", now: now.addingTimeInterval(101)))
    }

    func testEntriesFromFarInTheFutureAreNotServed() {
        let cache = FichaPayloadCache(directory: directory, maxAge: 100)
        cache.store(Data("A".utf8), for: "a", now: now.addingTimeInterval(1_000))
        XCTAssertNil(cache.load(key: "a", now: now))
    }

    // MARK: Pruning

    func testPruneRemovesExpiredEntries() {
        let cache = FichaPayloadCache(directory: directory, maxAge: 100)
        cache.store(Data("old".utf8), for: "old", now: now.addingTimeInterval(-200))
        cache.store(Data("new".utf8), for: "new", now: now)

        cache.prune(now: now)

        XCTAssertFalse(FileManager.default.fileExists(atPath: cache.fileURL(for: "old").path))
        XCTAssertNotNil(cache.load(key: "new", now: now))
    }

    func testPruneEvictsOldestEntriesFirstWhenOverSizeCap() {
        // Three 1,000-byte bodies plus headers: only two fit.
        let cache = FichaPayloadCache(directory: directory, maxTotalBytes: 2_500)
        let body = Data(repeating: 7, count: 1_000)
        // Written out of order so the result depends on store dates, not on write order.
        cache.store(body, for: "middle", now: now.addingTimeInterval(-20))
        cache.store(body, for: "oldest", now: now.addingTimeInterval(-30))
        cache.store(body, for: "newest", now: now.addingTimeInterval(-10))

        cache.prune(now: now)

        XCTAssertNil(cache.load(key: "oldest", now: now))
        XCTAssertNotNil(cache.load(key: "middle", now: now))
        XCTAssertNotNil(cache.load(key: "newest", now: now))
    }

    func testPruneKeepsEverythingUnderSizeCap() throws {
        let cache = FichaPayloadCache(directory: directory)
        cache.store(Data("A".utf8), for: "a", now: now)
        cache.store(Data("B".utf8), for: "b", now: now.addingTimeInterval(-60))

        cache.prune(now: now)
        XCTAssertEqual(try fileNames().count, 2)
    }

    func testPruneRemovesCorruptEntriesAndLeavesUnrelatedFiles() throws {
        let cache = FichaPayloadCache(directory: directory)
        cache.store(Data("A".utf8), for: "a", now: now)
        try Data("garbage".utf8).write(to: cache.fileURL(for: "corrupt"))
        let unrelated = directory.appendingPathComponent("notes.txt")
        try Data("keep".utf8).write(to: unrelated)

        XCTAssertNil(cache.load(key: "corrupt", now: now))
        cache.prune(now: now)

        XCTAssertFalse(FileManager.default.fileExists(atPath: cache.fileURL(for: "corrupt").path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: unrelated.path))
        XCTAssertNotNil(cache.load(key: "a", now: now))
    }

    // MARK: Directory handling

    func testMissingDirectoryIsAMissAndIsCreatedOnStore() {
        let nested = directory.appendingPathComponent("does/not/exist", isDirectory: true)
        let cache = FichaPayloadCache(directory: nested)

        XCTAssertNil(cache.load(key: "a", now: now))
        cache.prune(now: now)
        XCTAssertFalse(FileManager.default.fileExists(atPath: nested.path))

        cache.store(Data("A".utf8), for: "a", now: now)
        XCTAssertEqual(cache.load(key: "a", now: now)?.data, Data("A".utf8))
    }

    func testUnusableDirectoryIsIgnored() throws {
        // A regular file sits where the directory should be.
        try Data("file".utf8).write(to: directory)
        let cache = FichaPayloadCache(directory: directory)

        cache.store(Data("A".utf8), for: "a", now: now)
        cache.prune(now: now)
        XCTAssertNil(cache.load(key: "a", now: now))
    }

    // MARK: Keys

    func testJSONKeyDependsOnHeaderNamesAndValues() throws {
        let url = try XCTUnwrap(URL(string: "https://api.example.com/data.json"))
        let tokenA = FichaPayloadCache.jsonKey(url: url, headers: ["Authorization": "Bearer A"])

        XCTAssertNotEqual(tokenA, FichaPayloadCache.jsonKey(url: url, headers: ["Authorization": "Bearer B"]))
        XCTAssertNotEqual(tokenA, FichaPayloadCache.jsonKey(url: url, headers: ["X-Token": "Bearer A"]))
        XCTAssertNotEqual(tokenA, FichaPayloadCache.jsonKey(url: url, headers: [:]))
        XCTAssertEqual(tokenA, FichaPayloadCache.jsonKey(url: url, headers: ["authorization": "Bearer A"]))
        // Moving a character from the name to the value must not produce the same key.
        XCTAssertNotEqual(
            FichaPayloadCache.jsonKey(url: url, headers: ["ab": "c"]),
            FichaPayloadCache.jsonKey(url: url, headers: ["a": "bc"])
        )
    }

    func testJSONAndImageKeysDoNotCollide() throws {
        let url = try XCTUnwrap(URL(string: "https://api.example.com/resource"))
        XCTAssertNotEqual(
            FichaPayloadCache.jsonKey(url: url, headers: [:]),
            FichaPayloadCache.imageKey(url: url)
        )
    }

    func testFileNamesDoNotExposeKeyContents() throws {
        let cache = FichaPayloadCache(directory: directory)
        let url = try XCTUnwrap(URL(string: "https://api.example.com/data.json"))
        cache.store(Data("A".utf8), for: FichaPayloadCache.jsonKey(url: url, headers: ["X-Token": "abc123"]), now: now)

        let name = try XCTUnwrap(fileNames().first)
        XCTAssertEqual(name.count, 64)
        XCTAssertTrue(name.allSatisfy(\.isHexDigit))
    }
}
