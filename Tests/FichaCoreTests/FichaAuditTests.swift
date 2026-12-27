import SwiftUI
import XCTest
@testable import FichaCore

// MARK: - URL policy

final class FichaURLPolicyTests: XCTestCase {
    private func allowed(_ raw: String) -> Bool {
        FichaURLPolicy.remoteURL(from: raw) != nil
    }

    func testAllowsPublicHTTPS() {
        XCTAssertTrue(allowed("https://example.com/data.json"))
        XCTAssertTrue(allowed("  https://api.example.com/v1?x=1  "))
        XCTAssertTrue(allowed("https://172.32.0.1/x"), "172.32.x is outside the private 172.16/12 block")
        XCTAssertTrue(allowed("https://8.8.8.8/"))
    }

    func testRejectsNonHTTPSAndMalformed() {
        XCTAssertFalse(allowed("http://example.com"))
        XCTAssertFalse(allowed("ftp://example.com"))
        XCTAssertFalse(allowed("file:///etc/passwd"))
        XCTAssertFalse(allowed(""))
        XCTAssertFalse(allowed("https://user:pw@example.com/"))
    }

    func testRejectsLoopbackPrivateAndLinkLocalHosts() {
        for raw in [
            "https://localhost/x", "https://foo.localhost/x", "https://printer.local/x", "https://db.internal/x",
            "https://127.0.0.1/x", "https://10.0.0.5/x", "https://192.168.1.1/x", "https://172.16.0.1/x",
            "https://172.31.255.255/x", "https://169.254.169.254/latest/meta-data", "https://0.0.0.0/x",
            "https://100.64.0.1/x", "https://[::1]/x", "https://[fe80::1]/x", "https://[fd00::1]/x",
            "https://[::ffff:127.0.0.1]/x"
        ] {
            XCTAssertFalse(allowed(raw), "\(raw) should be rejected")
        }
    }

    func testLinkSchemesBlockScriptAndFile() throws {
        XCTAssertTrue(FichaURLPolicy.isAllowedLinkURL(try XCTUnwrap(URL(string: "ficha://widget/x"))))
        XCTAssertTrue(FichaURLPolicy.isAllowedLinkURL(try XCTUnwrap(URL(string: "https://example.com"))))
        XCTAssertFalse(FichaURLPolicy.isAllowedLinkURL(try XCTUnwrap(URL(string: "javascript:alert(1)"))))
        XCTAssertFalse(FichaURLPolicy.isAllowedLinkURL(try XCTUnwrap(URL(string: "file:///etc/hosts"))))
        XCTAssertFalse(FichaURLPolicy.isAllowedLinkURL(try XCTUnwrap(URL(string: "data:text/html,hi"))))
    }

    func testToggleWebhookBodyIsEscapedJSON() throws {
        let body = try XCTUnwrap(FichaNetwork.toggleWebhookBody(key: "a\"b", value: true))
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual(object["key"] as? String, "a\"b")
        XCTAssertEqual(object["value"] as? Bool, true)
    }
}

// MARK: - Color hex

final class FichaColorHexTests: XCTestCase {
    func testParsesShortLongAndAlphaForms() throws {
        let short = try XCTUnwrap(Color.hexComponents("#F80"))
        XCTAssertEqual(short.red, 1.0, accuracy: 0.001)
        XCTAssertEqual(short.green, 136.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(short.blue, 0.0, accuracy: 0.001)
        XCTAssertEqual(short.alpha, 1.0)

        let long = try XCTUnwrap(Color.hexComponents("#11223344"))
        XCTAssertEqual(long.red, 17.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(long.alpha, 68.0 / 255.0, accuracy: 0.001)

        XCTAssertNotNil(Color.hexComponents(" 0a84ff "), "leading # is optional for parsing; whitespace is trimmed")
    }

    func testRejectsMalformedInput() {
        for bad in ["", "#", "#12", "#12345", "#1234567", "#12zz56", "0x123456", "#1#2345", "#-12345", "#１２３", "##FFF"] {
            XCTAssertNil(Color.hexComponents(bad), "\(bad) should not parse")
        }
    }

    func testIsValidHexRequiresHashAndStrictDigits() {
        XCTAssertTrue(Color.isValidHex("#abc"))
        XCTAssertTrue(Color.isValidHex("#AABBCCDD"))
        XCTAssertFalse(Color.isValidHex("abc"))
        XCTAssertFalse(Color.isValidHex("#12zz56"))
        XCTAssertFalse(Color.isValidHex("#１２３"))
    }
}

// MARK: - Template engine

final class FichaTemplateEngineAuditTests: XCTestCase {
    private let engine = FichaTemplateEngine()

    func testNullAndCollectionsFallBackInsteadOfLeakingDebugText() {
        let data: [String: Any] = ["nothing": NSNull(), "list": [1, 2], "obj": ["a": 1], "ok": "yes"]
        XCTAssertEqual(engine.render("{{nothing|n/a}}", data: data), "n/a")
        XCTAssertEqual(engine.render("{{nothing}}", data: data), "—")
        XCTAssertEqual(engine.render("{{list|none}}", data: data), "none")
        XCTAssertEqual(engine.render("{{obj|none}}", data: data), "none")
        XCTAssertEqual(engine.render("{{ok}}", data: data), "yes")
    }

    func testRenderedValuesAreNotReinterpretedAsTemplates() {
        let data: [String: Any] = ["evil": "{{secret}}", "secret": "leak"]
        XCTAssertEqual(engine.render("{{evil}}", data: data), "{{secret}}")
    }

    func testUnterminatedTokenIsPreserved() {
        XCTAssertEqual(engine.render("a {{b", data: [:]), "a {{b")
    }

    func testResolveDoubleRejectsNonFinite() {
        XCTAssertNil(engine.resolveDouble(template: "nan", data: [:]))
        XCTAssertNil(engine.resolveDouble(template: "inf", data: [:]))
        XCTAssertNil(engine.resolveDouble(template: "{{missing}}", data: [:]))
        XCTAssertEqual(engine.resolveDouble(template: " 42.5 ", data: [:]), 42.5)
    }

    func testResolveDateRejectsNonFiniteNumbers() {
        XCTAssertNil(engine.resolveDate("nan"))
        XCTAssertNil(engine.resolveDate("inf"))
    }

    func testDoubleArraySkipsNullsBoolsAndNonNumericButKeepsNumericStrings() {
        let data: [String: Any] = ["s": [1, NSNull(), 2.5, "3", "x", true] as [Any]]
        XCTAssertEqual(engine.resolveDoubleArray(keyPath: "s", data: data), [1, 2.5, 3])
        XCTAssertNil(engine.resolveDoubleArray(keyPath: "missing", data: data))
        XCTAssertNil(engine.resolveDoubleArray(keyPath: "s", data: ["s": [NSNull()] as [Any]]))
    }

    func testDoubleArrayIsCapped() {
        let big = Array(0..<(FichaTemplateEngine.maxSeriesPoints + 100))
        let result = engine.resolveDoubleArray(keyPath: "s", data: ["s": big])
        XCTAssertEqual(result?.count, FichaTemplateEngine.maxSeriesPoints)
    }

    func testStringArrayHandlesNullsWithoutDebugText() {
        let result = engine.resolveStringArray(keyPath: "l", data: ["l": ["a", NSNull(), 3] as [Any]])
        XCTAssertEqual(result, ["a", "", "3"])
    }

    func testTimelineEntriesAreCappedAndStable() {
        let doc = WidgetDocument(name: "T", root: WidgetNode(type: .text, text: "x"), entriesPath: "e")
        let rows: [[String: Any]] = (0..<(FichaTemplateEngine.maxTimelineEntries + 20)).map { ["i": $0, "date": "2026-01-01T00:00:00Z"] }
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let entries = engine.resolveTimelineEntries(for: doc, data: ["e": rows], now: now)
        XCTAssertEqual(entries.count, FichaTemplateEngine.maxTimelineEntries)
        // Identical dates keep their original array order.
        XCTAssertEqual(entries.compactMap { $0.data["i"] as? Int }, Array(0..<FichaTemplateEngine.maxTimelineEntries))
    }

    func testFutureOnlyTimelineGetsImmediateEntry() {
        let doc = WidgetDocument(name: "T", root: WidgetNode(type: .text, text: "x"), entriesPath: "e")
        let rows: [[String: Any]] = [["title": "Later", "date": "2030-01-01T00:00:00Z"]]
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let entries = engine.resolveTimelineEntries(for: doc, data: ["e": rows], now: now)
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(entries[0].date, now)
        XCTAssertEqual(entries[0].data["title"] as? String, "Later")
        XCTAssertGreaterThan(entries[1].date, now)
    }

    func testIntegerEpochDatesAreHonored() {
        let doc = WidgetDocument(name: "T", root: WidgetNode(type: .text, text: "x"), entriesPath: "e")
        let rows: [[String: Any]] = [["date": 1_900_000_000, "t": "a"], ["date": 1_800_000_000, "t": "b"]]
        let now = Date(timeIntervalSince1970: 1_850_000_000)
        let entries = engine.resolveTimelineEntries(for: doc, data: ["e": rows], now: now)
        XCTAssertEqual(entries.compactMap { $0.data["t"] as? String }, ["b", "a"])
    }
}

// MARK: - Validator

final class FichaValidatorAuditTests: XCTestCase {
    private let validator = FichaValidator()

    private func doc(_ node: WidgetNode, dataSource: WidgetDataSource? = nil) -> WidgetDocument {
        WidgetDocument(name: "Audit", dataSource: dataSource, root: node)
    }

    func testOversizedJSONIsRejectedBeforeDecoding() {
        let json = "{\"name\":\"" + String(repeating: "a", count: FichaValidator.maxInputBytes) + "\"}"
        guard case .failure(let failure) = validator.validateJSON(json) else {
            return XCTFail("Expected failure")
        }
        XCTAssertTrue(failure.errors.contains { if case .inputTooLarge = $0 { return true }; return false })
    }

    func testRuntimeURLsMustBeHTTPSAndPublic() {
        let node = WidgetNode(
            type: .image,
            action: WidgetNodeAction(type: .webhook, webhookURL: "https://192.168.1.10/hook"),
            imageURL: "http://example.com/a.png"
        )
        let errors = validator.validate(doc(node, dataSource: WidgetDataSource(url: "https://localhost:8080/data")))
        XCTAssertTrue(errors.contains(.insecureURL("https://192.168.1.10/hook")))
        XCTAssertTrue(errors.contains(.insecureURL("http://example.com/a.png")))
        XCTAssertTrue(errors.contains(.insecureURL("https://localhost:8080/data")))
    }

    func testTemplatedRuntimeURLsAreDeferredToRequestTime() {
        let node = WidgetNode(type: .image, imageURL: "{{avatar}}")
        XCTAssertTrue(validator.validate(doc(node, dataSource: WidgetDataSource(url: "{{base}}/x"))).isEmpty)
    }

    func testDeepLinksBlockScriptSchemesButAllowCustomSchemes() {
        let bad = validator.validate(doc(WidgetNode(type: .text, url: "javascript:alert(1)")))
        XCTAssertTrue(bad.contains(.invalidURL("javascript:alert(1)")))
        XCTAssertTrue(validator.validate(doc(WidgetNode(type: .text, url: "app://open"))).isEmpty)
    }

    func testStateKeysAreValidated() {
        let node = WidgetNode(type: .toggle, stateKey: "bad key!")
        XCTAssertTrue(validator.validate(doc(node)).contains(.invalidStateKey("bad key!")))
        let dotted = WidgetNode(type: .button, action: WidgetNodeAction(type: .toggleState, stateKey: "a.b"))
        XCTAssertTrue(validator.validate(doc(dotted)).contains(.invalidStateKey("a.b")))
        XCTAssertTrue(validator.validate(doc(WidgetNode(type: .toggle, stateKey: "hydration_remind-1"))).isEmpty)
    }

    func testGridColumnsUpperBound() {
        let errors = validator.validate(doc(WidgetNode(type: .grid, columns: FichaValidator.maxGridColumns + 1)))
        XCTAssertTrue(errors.contains(.invalidGridColumns(FichaValidator.maxGridColumns + 1)))
        XCTAssertTrue(validator.validate(doc(WidgetNode(type: .grid, columns: FichaValidator.maxGridColumns))).isEmpty)
    }

    func testNumericRangesAreChecked() {
        let node = WidgetNode(
            type: .gauge,
            spacing: -4,
            minValue: 10,
            maxValue: 10,
            modifiers: WidgetNodeModifiers(padding: 9999, lineLimit: -1, opacity: 2)
        )
        let errors = validator.validate(doc(node))
        let rangeErrors = errors.filter { if case .valueOutOfRange = $0 { return true }; return false }
        XCTAssertGreaterThanOrEqual(rangeErrors.count, 5, "spacing, max<=min, padding, opacity, lineLimit: \(errors)")
    }

    func testOversizedSampleJSONAndSeriesAreRejected() {
        let sample = String(repeating: "x", count: FichaValidator.maxSampleJSONBytes + 1)
        let series = Array(repeating: 1.0, count: FichaValidator.maxSeriesValues + 1)
        let errors = validator.validate(doc(WidgetNode(type: .sparkline, values: series), dataSource: WidgetDataSource(sampleJSON: sample)))
        XCTAssertEqual(errors.filter { if case .valueOutOfRange = $0 { return true }; return false }.count, 2)
    }

    func testDepthWalkStopsAtLimitButStillReportsError() {
        var node = WidgetNode(type: .text, text: "leaf")
        for _ in 0..<(FichaValidator.maxDepth + 10) {
            node = WidgetNode(type: .vstack, children: [node])
        }
        let errors = validator.validate(doc(node))
        XCTAssertTrue(errors.contains { if case .maxDepthExceeded = $0 { return true }; return false })
    }

    func testAllPresetsRemainValid() {
        for preset in FichaPresets.all {
            XCTAssertTrue(validator.validate(preset).isEmpty, "\(preset.name): \(validator.validate(preset))")
        }
    }
}

// MARK: - State store hardening

final class FichaStateStoreAuditTests: XCTestCase {
    private var suite: String!
    private var defaults: UserDefaults!
    private var store: FichaStateStore!

    override func setUp() {
        super.setUp()
        suite = "com.biermancollective.ficha.stateaudit.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        store = FichaStateStore(defaults: defaults)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    func testKeySanitization() {
        XCTAssertEqual(FichaStateStore.sanitizedKey("  water_cups  "), "water_cups")
        XCTAssertEqual(FichaStateStore.sanitizedKey("a-B_9"), "a-B_9")
        for bad in ["", "   ", "a.b", "a b", "ключ", "a/b", String(repeating: "k", count: FichaStateStore.maxKeyLength + 1)] {
            XCTAssertNil(FichaStateStore.sanitizedKey(bad), "\(bad) should be rejected")
        }
    }

    func testInvalidKeysAreNoOps() {
        store.setString("x", forKey: "bad.key")
        XCTAssertNil(store.string(forKey: "bad.key"))
        XCTAssertFalse(store.toggleBool(forKey: "bad key"))
        XCTAssertEqual(store.incrementDouble(forKey: "", by: 5), 0)
        XCTAssertTrue(store.allValues().isEmpty)
    }

    func testIncrementClampsAndIgnoresNonFinite() {
        XCTAssertEqual(store.incrementDouble(forKey: "n", by: 2), 2)
        XCTAssertEqual(store.incrementDouble(forKey: "n", by: .nan), 2)
        XCTAssertEqual(store.incrementDouble(forKey: "n", by: .infinity), 2)
        XCTAssertEqual(store.incrementDouble(forKey: "n", by: 1e300), FichaStateStore.maxMagnitude)
        XCTAssertEqual(store.incrementDouble(forKey: "n", by: -1e300), -FichaStateStore.maxMagnitude)
    }

    func testStringValuesAreTruncated() {
        store.setString(String(repeating: "z", count: FichaStateStore.maxStringLength + 100), forKey: "s")
        XCTAssertEqual(store.string(forKey: "s")?.count, FichaStateStore.maxStringLength)
    }

    func testKeyCountIsBoundedButExistingKeysStayWritable() {
        for index in 0..<FichaStateStore.maxKeyCount {
            store.setBool(true, forKey: "k\(index)")
        }
        store.setBool(true, forKey: "overflow")
        XCTAssertEqual(store.allValues().count, FichaStateStore.maxKeyCount)
        XCTAssertNil(store.allValues()["overflow"])

        store.setBool(false, forKey: "k0")
        XCTAssertFalse(store.bool(forKey: "k0", defaultValue: true))
    }

    func testToggleHonorsDefaultValueForUnsetKey() {
        // A toggle that renders "on" by default must turn *off* on the first tap.
        XCTAssertFalse(store.toggleBool(forKey: "t", defaultValue: true))
        XCTAssertTrue(store.toggleBool(forKey: "t", defaultValue: true))
    }
}

// MARK: - Document store persistence

@MainActor
final class FichaStoreAuditTests: XCTestCase {
    private var suite: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suite = "com.biermancollective.ficha.storeaudit.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    func testReadOnlyStoreNeverSeedsOrWrites() {
        let store = FichaStore(defaults: defaults, seedPresets: false)
        XCTAssertTrue(store.documents.isEmpty)
        XCTAssertNil(defaults.object(forKey: FichaStore.storageKey))
    }

    func testDeletingEverythingDoesNotReseedOnRelaunch() {
        let store = FichaStore(defaults: defaults)
        for document in store.documents {
            store.delete(id: document.id)
        }
        XCTAssertTrue(store.documents.isEmpty)

        let relaunched = FichaStore(defaults: defaults)
        XCTAssertTrue(relaunched.documents.isEmpty)

        relaunched.restorePresets()
        XCTAssertEqual(relaunched.documents.count, FichaPresets.all.count)
    }

    func testCorruptStorageIsBackedUpAndNotOverwrittenOnLaunch() {
        let garbage = Data("definitely not json".utf8)
        defaults.set(garbage, forKey: FichaStore.storageKey)

        let store = FichaStore(defaults: defaults)
        XCTAssertTrue(store.documents.isEmpty)
        XCTAssertEqual(defaults.data(forKey: FichaStore.storageKey), garbage)
        XCTAssertEqual(defaults.data(forKey: FichaStore.corruptBackupKey), garbage)
    }

    func testOneMalformedDocumentDoesNotDiscardTheRest() throws {
        let good = WidgetDocument(name: "Keep Me", root: WidgetNode(type: .text, text: "hi"))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        var array = try XCTUnwrap(JSONSerialization.jsonObject(with: encoder.encode([good])) as? [Any])
        array.append(["unexpected": true])
        defaults.set(try JSONSerialization.data(withJSONObject: array), forKey: FichaStore.storageKey)

        let store = FichaStore(defaults: defaults, seedPresets: false)
        XCTAssertEqual(store.documents.map(\.name), ["Keep Me"])
    }

    func testImportRejectsInsecureWebhook() {
        let store = FichaStore(defaults: defaults)
        let json = """
        { "name": "Bad", "root": { "type": "button", "action": { "type": "webhook", "webhookURL": "http://10.0.0.1/x" } } }
        """
        XCTAssertThrowsError(try store.importJSON(json)) { error in
            XCTAssertEqual(error as? FichaValidationError, .insecureURL("http://10.0.0.1/x"))
        }
    }
}
