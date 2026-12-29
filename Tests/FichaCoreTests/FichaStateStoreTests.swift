import XCTest
@testable import FichaCore

private final class WebhookRecorder: @unchecked Sendable {
    struct Call: Equatable {
        let rawURL: String
        let method: String?
        let body: Data?
    }

    private let lock = NSLock()
    private var recorded: [Call] = []

    func record(rawURL: String, method: String?, body: Data?) {
        lock.lock()
        recorded.append(Call(rawURL: rawURL, method: method, body: body))
        lock.unlock()
    }

    var calls: [Call] {
        lock.lock()
        defer { lock.unlock() }
        return recorded
    }
}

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

    // MARK: - Key & String Sanitization

    func testSanitizedKeyValidation() {
        XCTAssertEqual(FichaStateStore.sanitizedKey("  habit_1-ok  "), "habit_1-ok")
        XCTAssertEqual(FichaStateStore.sanitizedKey("\n\tCounter_09-Z\r\n"), "Counter_09-Z")
        XCTAssertTrue(FichaStateStore.isValidKey("habit_1-ok"))

        let invalidKeys = [
            "",
            "   ",
            "\n\t",
            "a.b",
            ".",
            "..",
            "bad key",
            "a\nb",
            "a\0b",
            "a/b",
            "a\\b",
            "a:b",
            "a$b",
            "café",
            "ключ",
            "💧",
            String(repeating: "a", count: FichaStateStore.maxKeyLength + 1),
            "  " + String(repeating: "a", count: FichaStateStore.maxKeyLength + 1) + "  "
        ]
        for bad in invalidKeys {
            XCTAssertNil(FichaStateStore.sanitizedKey(bad), "Expected invalid key: \(bad.debugDescription)")
            XCTAssertFalse(FichaStateStore.isValidKey(bad))
        }

        let maxKey = String(repeating: "a", count: FichaStateStore.maxKeyLength)
        XCTAssertEqual(FichaStateStore.sanitizedKey(maxKey), maxKey)
        XCTAssertEqual(FichaStateStore.sanitizedKey("  \(maxKey)  "), maxKey)
    }

    func testSanitizedStringStripsNulAndTruncates() {
        XCTAssertEqual(FichaStateStore.sanitizedString("hello\0world\0!"), "helloworld!")

        let long = String(repeating: "x", count: FichaStateStore.maxStringLength + 50)
        XCTAssertEqual(FichaStateStore.sanitizedString(long).count, FichaStateStore.maxStringLength)
        XCTAssertEqual(FichaStateStore.sanitizedString(""), "")
    }

    // MARK: - Boolean Operations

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

    func testTryToggleBoolReturnsNilWhenInvalidOrFull() {
        XCTAssertNil(store.tryToggleBool(forKey: "bad.key"))
        XCTAssertEqual(store.tryToggleBool(forKey: "  padded_key  ", defaultValue: true), false)
        XCTAssertFalse(store.bool(forKey: "padded_key"))

        for index in 0..<(FichaStateStore.maxKeyCount - 1) {
            store.setBool(true, forKey: "slot_\(index)")
        }
        XCTAssertEqual(store.keyCount, FichaStateStore.maxKeyCount)

        // New key rejected at capacity.
        XCTAssertNil(store.tryToggleBool(forKey: "overflow_toggle"))
        XCTAssertFalse(store.containsValue(forKey: "overflow_toggle"))

        // Existing key still toggles at capacity.
        XCTAssertEqual(store.tryToggleBool(forKey: "padded_key"), true)
        XCTAssertTrue(store.bool(forKey: "padded_key"))
    }

    // MARK: - Floating-Point Operations

    func testIncrementDoubleClampsAndIgnoresNonFinite() {
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: 3), 3)
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: -1.5), 1.5)
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: .nan), 1.5)
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: .infinity), 1.5)
        XCTAssertEqual(store.incrementDouble(forKey: "count", by: -.infinity), 1.5)

        XCTAssertEqual(store.incrementDouble(forKey: "count", by: FichaStateStore.maxMagnitude * 2), FichaStateStore.maxMagnitude)
        XCTAssertEqual(store.incrementDouble(forKey: "neg", by: -FichaStateStore.maxMagnitude * 2), -FichaStateStore.maxMagnitude)
    }

    func testSetDoubleAndClampedIncrementDouble() {
        store.setDouble(42.5, forKey: "temp")
        XCTAssertEqual(store.double(forKey: "temp"), 42.5)

        // Non-finite writes are ignored.
        store.setDouble(.nan, forKey: "temp")
        store.setDouble(.infinity, forKey: "temp")
        XCTAssertEqual(store.double(forKey: "temp"), 42.5)

        // Magnitude bounds and -0.0 normalization.
        store.setDouble(FichaStateStore.maxMagnitude * 10, forKey: "huge")
        XCTAssertEqual(store.double(forKey: "huge"), FichaStateStore.maxMagnitude)
        store.setDouble(-0.0, forKey: "zero")
        XCTAssertEqual(store.double(forKey: "zero").sign, .plus)

        // Custom bounds, infinity passthrough, inverted bounds, and NaN rejection.
        XCTAssertEqual(store.incrementDouble(forKey: "bounded", by: 5, min: 0, max: 10), 5)
        XCTAssertEqual(store.incrementDouble(forKey: "bounded", by: 20, min: 0, max: 10), 10)
        XCTAssertEqual(store.incrementDouble(forKey: "bounded", by: -50, min: 0, max: 10), 0)
        XCTAssertEqual(store.incrementDouble(forKey: "bounded", by: 3, min: 10, max: 2), 3)
        XCTAssertEqual(store.incrementDouble(forKey: "bounded", by: 5, min: .nan, max: 10), 3)
        XCTAssertEqual(store.incrementDouble(forKey: "bounded", by: 5, min: 0, max: .nan), 3)
        XCTAssertEqual(store.incrementDouble(forKey: "bounded", by: 1e20, min: 0, max: .infinity), FichaStateStore.maxMagnitude)
    }

    func testCorruptedOutOfBandDefaultsAreSanitizedOnRead() {
        defaults.set(Double.nan, forKey: "ficha.state.nan_val")
        defaults.set(Double.infinity, forKey: "ficha.state.inf_val")
        defaults.set(1e300, forKey: "ficha.state.huge_val")
        defaults.set("bad", forKey: "ficha.state.bad.key")
        defaults.set("hello\0world", forKey: "ficha.state.nul_str")

        XCTAssertEqual(store.double(forKey: "nan_val", defaultValue: 7), 7)
        XCTAssertEqual(store.double(forKey: "inf_val", defaultValue: 9), 9)
        XCTAssertEqual(store.double(forKey: "huge_val"), FichaStateStore.maxMagnitude)
        XCTAssertEqual(store.int(forKey: "nan_val", defaultValue: 11), 11)
        XCTAssertEqual(store.int(forKey: "huge_val"), FichaStateStore.maxIntMagnitude)
        XCTAssertEqual(store.string(forKey: "nul_str"), "helloworld")

        // Booleans are not coerced into numeric counters.
        store.setBool(true, forKey: "is_flag")
        XCTAssertEqual(store.double(forKey: "is_flag", defaultValue: 3.5), 3.5)
        XCTAssertEqual(store.int(forKey: "is_flag", defaultValue: 4), 4)

        let snapshot = store.allValues()
        XCTAssertNil(snapshot["nan_val"])
        XCTAssertNil(snapshot["inf_val"])
        XCTAssertNil(snapshot["bad.key"])
        XCTAssertEqual(snapshot["huge_val"] as? Int, FichaStateStore.maxIntMagnitude)
        XCTAssertEqual(snapshot["nul_str"] as? String, "helloworld")
        XCTAssertEqual(snapshot["is_flag"] as? Bool, true)
    }

    // MARK: - Atomic Integer Operations & Clamping

    func testSetIntAndIncrementIntBoundsAndOverflowClamping() {
        XCTAssertEqual(store.int(forKey: "cups"), 0)
        XCTAssertEqual(store.int(forKey: "cups", defaultValue: 2), 2)

        XCTAssertEqual(store.incrementInt(forKey: "cups", by: 1, min: 0, max: 8), 1)
        XCTAssertEqual(store.incrementInt(forKey: "cups", by: 10, min: 0, max: 8), 8)
        XCTAssertEqual(store.incrementInt(forKey: "cups", by: -20, min: 0, max: 8), 0)
        XCTAssertEqual(store.int(forKey: "cups"), 0)

        // Signed integer overflow & underflow clamp without trapping.
        store.setInt(100, forKey: "overflow_pos")
        XCTAssertEqual(store.incrementInt(forKey: "overflow_pos", by: Int.max), FichaStateStore.maxIntMagnitude)
        XCTAssertEqual(store.incrementInt(forKey: "overflow_pos", by: Int.max, min: 0, max: 500), 500)

        store.setInt(-100, forKey: "overflow_neg")
        XCTAssertEqual(store.incrementInt(forKey: "overflow_neg", by: Int.min), -FichaStateStore.maxIntMagnitude)
        XCTAssertEqual(store.incrementInt(forKey: "overflow_neg", by: Int.min, min: -250, max: 0), -250)

        // Out-of-bounds setInt clamps to ±maxIntMagnitude.
        store.setInt(Int.max, forKey: "cap_hi")
        store.setInt(Int.min, forKey: "cap_lo")
        XCTAssertEqual(store.int(forKey: "cap_hi"), FichaStateStore.maxIntMagnitude)
        XCTAssertEqual(store.int(forKey: "cap_lo"), -FichaStateStore.maxIntMagnitude)

        // Inverted bounds are normalized cleanly without crashing.
        XCTAssertEqual(store.incrementInt(forKey: "inv", by: 25, min: 10, max: 2), 10)
        XCTAssertEqual(store.incrementInt(forKey: "inv", by: -50, min: 10, max: 2), 2)

        // Invalid key is a safe no-op.
        XCTAssertNil(store.tryIncrementInt(forKey: "bad.key", by: 5))
        XCTAssertEqual(store.incrementInt(forKey: "bad.key", by: 5), 0)
    }

    func testConcurrentIncrementIntIsAtomicAndClamped() async {
        let store = self.store!
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<200 {
                group.addTask {
                    store.incrementInt(forKey: "unclamped_atomic", by: 1)
                    store.incrementInt(forKey: "clamped_atomic", by: 1, min: 0, max: 120)
                }
            }
        }
        XCTAssertEqual(store.int(forKey: "unclamped_atomic"), 200)
        XCTAssertEqual(store.int(forKey: "clamped_atomic"), 120)
    }

    // MARK: - String Operations, Capacity, Reset & Persistence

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
        XCTAssertEqual(store.keyCount, FichaStateStore.maxKeyCount)

        store.setBool(true, forKey: "overflow_key")
        XCTAssertFalse(store.bool(forKey: "overflow_key"))
        XCTAssertNil(store.tryIncrementInt(forKey: "overflow_int", by: 1))

        // Updating an existing key remains allowed even at capacity.
        store.setBool(false, forKey: "k_0")
        XCTAssertFalse(store.bool(forKey: "k_0", defaultValue: true))

        // Removing one key frees a slot.
        XCTAssertTrue(store.resetValue(forKey: "k_0"))
        XCTAssertFalse(store.resetValue(forKey: "k_0"))
        XCTAssertEqual(store.tryIncrementInt(forKey: "new_after_reset", by: 7), 7)
        XCTAssertEqual(store.int(forKey: "new_after_reset"), 7)
    }

    func testResetAllClearsOnlyStatePrefixAndPreservesUnrelatedDefaults() {
        defaults.set("keep-me", forKey: "ficha.widget.documents.v1")
        defaults.set(99, forKey: "unrelated.user.setting")
        defaults.set("stray", forKey: "ficha.state.malformed.key")

        store.setBool(true, forKey: "habit")
        store.setInt(4, forKey: "cups")
        store.setString("focus", forKey: "mode")

        XCTAssertEqual(store.allKeys(), ["cups", "habit", "mode"])
        XCTAssertEqual(store.resetAll(), 4) // 3 valid + 1 malformed prefixed entry
        XCTAssertEqual(store.keyCount, 0)
        XCTAssertTrue(store.allKeys().isEmpty)
        XCTAssertTrue(store.allValues().isEmpty)

        XCTAssertEqual(defaults.string(forKey: "ficha.widget.documents.v1"), "keep-me")
        XCTAssertEqual(defaults.integer(forKey: "unrelated.user.setting"), 99)
    }

    func testPersistenceAcrossStoreInstances() {
        store.setBool(true, forKey: "done")
        store.setInt(6, forKey: "cups")
        store.setDouble(2.75, forKey: "miles")
        store.setString("hydrated", forKey: "status")

        let reopenedDefaults = UserDefaults(suiteName: suiteName)!
        let reopenedStore = FichaStateStore(defaults: reopenedDefaults)

        XCTAssertTrue(reopenedStore.bool(forKey: "done"))
        XCTAssertEqual(reopenedStore.int(forKey: "cups"), 6)
        XCTAssertEqual(reopenedStore.double(forKey: "miles"), 2.75)
        XCTAssertEqual(reopenedStore.string(forKey: "status"), "hydrated")
        XCTAssertEqual(reopenedStore.allKeys(), ["cups", "done", "miles", "status"])

        XCTAssertTrue(reopenedStore.resetValue(forKey: "cups"))
        XCTAssertFalse(store.containsValue(forKey: "cups"))
    }

    // MARK: - AppIntents Hardening

    func testActionIntentExecutesAllStateAndResetPaths() async {
        // Toggle
        let toggle = FichaActionIntent(action: WidgetNodeAction(type: .toggleState, stateKey: "  done  "))
        let outcome1 = await toggle.execute(in: store)
        XCTAssertTrue(outcome1)
        XCTAssertTrue(store.bool(forKey: "done"))

        // Bounded increment
        let inc = FichaActionIntent(
            actionType: "  incrementState  ",
            stateKey: "cups",
            delta: 5,
            minValue: 0,
            maxValue: 3
        )
        let outcome2 = await inc.execute(in: store)
        XCTAssertTrue(outcome2)
        XCTAssertEqual(store.double(forKey: "cups"), 3)

        // NaN delta / NaN bounds rejected cleanly
        let nanDelta = FichaActionIntent(actionType: "incrementState", stateKey: "cups", delta: .nan)
        let outcome3 = await nanDelta.execute(in: store)
        XCTAssertFalse(outcome3)
        let nanBound = FichaActionIntent(actionType: "incrementState", stateKey: "cups", delta: 1, minValue: .nan)
        let outcome4 = await nanBound.execute(in: store)
        XCTAssertFalse(outcome4)
        XCTAssertEqual(store.double(forKey: "cups"), 3)

        // Set state with NUL sanitization
        let setIntent = FichaActionIntent(action: WidgetNodeAction(type: .setState, stateKey: "note", value: "hi\0there"))
        let outcome5 = await setIntent.execute(in: store)
        XCTAssertTrue(outcome5)
        XCTAssertEqual(store.string(forKey: "note"), "hithere")

        // Reset state action clears only target key
        let reset = FichaActionIntent.resetState(key: "  cups  ")
        let outcome6 = await reset.execute(in: store)
        XCTAssertTrue(outcome6)
        XCTAssertFalse(store.containsValue(forKey: "cups"))
        let outcome7 = await reset.execute(in: store)
        XCTAssertFalse(outcome7) // Already absent
        XCTAssertTrue(store.containsValue(forKey: "note"))

        // Invalid key is rejected without side effects
        let badReset = FichaActionIntent.resetState(key: "bad.key")
        let outcome8 = await badReset.execute(in: store)
        XCTAssertFalse(outcome8)
        XCTAssertTrue(store.containsValue(forKey: "note"))
    }

    func testActionIntentWebhookRespectsURLPolicyAndMethodNormalization() async {
        let recorder = WebhookRecorder()
        let record: @Sendable (String, String?, Data?) async -> Bool = { url, method, body in
            recorder.record(rawURL: url, method: method, body: body)
            return true
        }

        // Disallowed URLs (HTTP, loopback, private IP) must never dispatch.
        for blocked in ["http://example.com/hook", "https://127.0.0.1/hook", "https://localhost/hook", "https://192.168.1.5/hook"] {
            let intent = FichaActionIntent(action: WidgetNodeAction(type: .webhook, value: "ping", webhookURL: blocked, method: "POST"))
            let outcome9 = await intent.execute(in: store, sendWebhook: record)
            XCTAssertTrue(outcome9)
        }
        XCTAssertTrue(recorder.calls.isEmpty)

        // Allowed HTTPS GET drops body and normalizes method.
        let getIntent = FichaActionIntent(
            action: WidgetNodeAction(type: .webhook, value: "ignored", webhookURL: "https://example.com/ping", method: "  get ")
        )
        let outcome10 = await getIntent.execute(in: store, sendWebhook: record)
        XCTAssertTrue(outcome10)

        // Arbitrary method falls back to POST and caps oversized payload.
        let huge = String(repeating: "a", count: FichaNetwork.maxWebhookBodyBytes + 256)
        let postIntent = FichaActionIntent(
            action: WidgetNodeAction(type: .webhook, value: huge, webhookURL: "https://example.com/post", method: "DELETE")
        )
        let outcome11 = await postIntent.execute(in: store, sendWebhook: record)
        XCTAssertTrue(outcome11)

        XCTAssertEqual(recorder.calls.count, 2)
        XCTAssertEqual(recorder.calls[0].method, "GET")
        XCTAssertNil(recorder.calls[0].body)
        XCTAssertEqual(recorder.calls[1].method, "POST")
        XCTAssertEqual(recorder.calls[1].body?.count, FichaNetwork.maxWebhookBodyBytes)
    }

    func testToggleIntentSanitizesKeysAndSkipsWebhookOnRejection() async {
        let recorder = WebhookRecorder()
        let record: @Sendable (String, String?, Data?) async -> Bool = { url, method, body in
            recorder.record(rawURL: url, method: method, body: body)
            return true
        }

        // Invalid key skips both state mutation and webhook.
        let bad = FichaToggleIntent(stateKey: "bad.key", webhookURL: "https://example.com/toggle", defaultOn: false)
        let outcome12 = await bad.execute(in: store, sendWebhook: record)
        XCTAssertNil(outcome12)
        XCTAssertTrue(recorder.calls.isEmpty)

        // Valid key trims whitespace and sends sanitized JSON webhook.
        let valid = FichaToggleIntent(stateKey: "  meditate  ", webhookURL: "https://example.com/toggle", defaultOn: true)
        let outcome13 = await valid.execute(in: store, sendWebhook: record)
        XCTAssertEqual(outcome13, false)
        XCTAssertFalse(store.bool(forKey: "meditate"))
        XCTAssertEqual(recorder.calls.count, 1)
        XCTAssertEqual(recorder.calls[0].body, FichaNetwork.toggleWebhookBody(key: "meditate", value: false))

        // Blocked webhook still persists local toggle without dispatching network call.
        let blockedHook = FichaToggleIntent(stateKey: "meditate", webhookURL: "https://127.0.0.1/toggle", defaultOn: false)
        let outcome14 = await blockedHook.execute(in: store, sendWebhook: record)
        XCTAssertEqual(outcome14, true)
        XCTAssertTrue(store.bool(forKey: "meditate"))
        XCTAssertEqual(recorder.calls.count, 1)

        // Store at capacity refuses new toggle key and does not emit a false webhook.
        for index in 0..<(FichaStateStore.maxKeyCount - 1) {
            store.setBool(true, forKey: "fill_\(index)")
        }
        let overflow = FichaToggleIntent(stateKey: "overflow_toggle", webhookURL: "https://example.com/toggle", defaultOn: false)
        let outcome15 = await overflow.execute(in: store, sendWebhook: record)
        XCTAssertNil(outcome15)
        XCTAssertEqual(recorder.calls.count, 1)
    }

    func testStepAndResetStateIntents() {
        let stepUp = FichaStepStateIntent(stateKey: "  water  ", step: 3, minValue: 0, maxValue: 8)
        XCTAssertEqual(stepUp.execute(in: store), 3)
        XCTAssertEqual(stepUp.execute(in: store), 6)
        XCTAssertEqual(stepUp.execute(in: store), 8)

        let stepDown = FichaStepStateIntent(stateKey: "water", step: Int.min, minValue: 0, maxValue: 8)
        XCTAssertEqual(stepDown.execute(in: store), 0)

        let invalidStep = FichaStepStateIntent(stateKey: "bad.key", step: 1)
        XCTAssertNil(invalidStep.execute(in: store))

        // Default reset intent is a safe no-op.
        store.setString("active", forKey: "mode")
        XCTAssertEqual(FichaResetStateIntent().execute(in: store), 0)
        XCTAssertEqual(store.keyCount, 2)

        // Single-key reset removes only the named key.
        XCTAssertEqual(FichaResetStateIntent(stateKey: "  water  ").execute(in: store), 1)
        XCTAssertFalse(store.containsValue(forKey: "water"))
        XCTAssertTrue(store.containsValue(forKey: "mode"))

        // Explicit resetAll clears remaining Ficha state while keeping unrelated keys.
        defaults.set("preserved", forKey: "ficha.widget.documents.v1")
        XCTAssertEqual(FichaResetStateIntent(resetAll: true).execute(in: store), 1)
        XCTAssertEqual(store.keyCount, 0)
        XCTAssertEqual(defaults.string(forKey: "ficha.widget.documents.v1"), "preserved")
    }
}
