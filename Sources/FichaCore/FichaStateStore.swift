import Foundation

/// Persists lightweight interactive widget state (counters, toggles, status flags)
/// in the shared App Group container so `AppIntent` interactions and templates stay in sync.
///
/// All keys are sanitized (see `sanitizedKey(_:)`) and values are bounded so an untrusted widget spec
/// cannot grow the shared defaults domain without limit. The internal lock serializes access within one
/// process; read-modify-write operations (`toggleBool`, `incrementDouble`, `incrementInt`) are issued
/// atomically under the lock.
public final class FichaStateStore: @unchecked Sendable {
    public static let shared = FichaStateStore()
    private static let keyPrefix = "ficha.state."

    /// Maximum length of a state key.
    public static let maxKeyLength = 64
    /// Maximum number of distinct state keys that may be stored.
    public static let maxKeyCount = 64
    /// Maximum stored string length (longer values are truncated).
    public static let maxStringLength = 512
    /// Absolute bound for stored floating-point values (keeps counters finite and displayable).
    public static let maxMagnitude: Double = 1_000_000_000_000
    /// Absolute bound for stored integer values (exact in both 64-bit `Int` and IEEE-754 `Double`).
    public static let maxIntMagnitude: Int = 1_000_000_000_000

    /// Returns `key` trimmed if it is 1...`maxKeyLength` ASCII characters of `[A-Za-z0-9_-]`, otherwise `nil`.
    /// Dots are rejected because `.` separates template key-path segments (`{{state.key}}`).
    public static func sanitizedKey(_ key: String) -> String? {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.utf8.count <= maxKeyLength else { return nil }
        let valid = trimmed.utf8.allSatisfy { byte in
            (byte >= 48 && byte <= 57) || (byte >= 65 && byte <= 90) || (byte >= 97 && byte <= 122) || byte == 95 || byte == 45
        }
        return valid ? trimmed : nil
    }

    /// Returns `true` when `key` passes `sanitizedKey(_:)`.
    public static func isValidKey(_ key: String) -> Bool {
        sanitizedKey(key) != nil
    }

    /// Strips embedded NUL bytes and truncates `value` to `maxStringLength` characters.
    public static func sanitizedString(_ value: String) -> String {
        let bounded = value.prefix(maxStringLength)
        guard bounded.utf8.contains(0) else { return String(bounded) }
        var scalars = String.UnicodeScalarView()
        scalars.reserveCapacity(bounded.unicodeScalars.count)
        for scalar in bounded.unicodeScalars where scalar.value != 0 {
            scalars.append(scalar)
        }
        return String(scalars)
    }

    private let defaults: UserDefaults
    private let lock = NSLock()

    public init(defaults: UserDefaults? = nil) {
        if let defaults {
            self.defaults = defaults
        } else if let groupDefaults = UserDefaults(suiteName: FichaStore.appGroupID) {
            self.defaults = groupDefaults
        } else {
            self.defaults = .standard
        }
    }

    // MARK: - Booleans

    public func bool(forKey key: String, defaultValue: Bool = false) -> Bool {
        guard let fullKey = Self.fullKey(key) else { return defaultValue }
        lock.lock()
        defer { lock.unlock() }
        guard defaults.object(forKey: fullKey) != nil else { return defaultValue }
        return defaults.bool(forKey: fullKey)
    }

    public func setBool(_ value: Bool, forKey key: String) {
        guard let fullKey = Self.fullKey(key) else { return }
        lock.lock()
        defer { lock.unlock() }
        guard canStore(fullKey) else { return }
        defaults.set(value, forKey: fullKey)
    }

    /// Flips a boolean and returns the persisted value, or `nil` when `key` is invalid or the store is at capacity.
    @discardableResult
    public func tryToggleBool(forKey key: String, defaultValue: Bool = false) -> Bool? {
        guard let fullKey = Self.fullKey(key) else { return nil }
        lock.lock()
        defer { lock.unlock() }
        guard canStore(fullKey) else { return nil }
        let current = defaults.object(forKey: fullKey) != nil ? defaults.bool(forKey: fullKey) : defaultValue
        let next = !current
        defaults.set(next, forKey: fullKey)
        return next
    }

    /// Flips a boolean. Returns the new value, or `defaultValue` unchanged when the key is invalid or the store is full.
    @discardableResult
    public func toggleBool(forKey key: String, defaultValue: Bool = false) -> Bool {
        tryToggleBool(forKey: key, defaultValue: defaultValue) ?? defaultValue
    }

    // MARK: - Floating-Point Counters

    public func double(forKey key: String, defaultValue: Double = 0) -> Double {
        guard let fullKey = Self.fullKey(key) else { return defaultValue }
        lock.lock()
        defer { lock.unlock() }
        return storedDouble(forFullKey: fullKey) ?? defaultValue
    }

    /// Stores a finite numeric value clamped to `±maxMagnitude`. Non-finite values are ignored.
    public func setDouble(_ value: Double, forKey key: String) {
        guard value.isFinite, let fullKey = Self.fullKey(key) else { return }
        lock.lock()
        defer { lock.unlock() }
        guard canStore(fullKey) else { return }
        defaults.set(Self.clampDouble(value), forKey: fullKey)
    }

    /// Adds `delta` to a counter, clamping to `±maxMagnitude`. Non-finite deltas are ignored.
    @discardableResult
    public func incrementDouble(forKey key: String, by delta: Double = 1) -> Double {
        incrementDouble(forKey: key, by: delta, min: -Self.maxMagnitude, max: Self.maxMagnitude)
    }

    /// Atomically adds `delta` to a counter, clamping to `[minValue, maxValue]` (further bounded by `±maxMagnitude`).
    ///
    /// Non-finite deltas or `NaN` bounds are ignored without mutating storage. If `minValue > maxValue`,
    /// the bounds are swapped so clamping remains well-defined.
    @discardableResult
    public func incrementDouble(
        forKey key: String,
        by delta: Double = 1,
        min minValue: Double,
        max maxValue: Double
    ) -> Double {
        guard let fullKey = Self.fullKey(key) else { return 0 }
        lock.lock()
        defer { lock.unlock() }
        let current = storedDouble(forFullKey: fullKey) ?? 0
        guard delta.isFinite,
              let bounds = Self.normalizedDoubleBounds(min: minValue, max: maxValue),
              canStore(fullKey) else {
            return current
        }
        let clamped = Swift.min(Swift.max(current + delta, bounds.lower), bounds.upper)
        let next = clamped == 0 ? 0 : clamped
        defaults.set(next, forKey: fullKey)
        return next
    }

    // MARK: - Integer Counters

    public func int(forKey key: String, defaultValue: Int = 0) -> Int {
        guard let fullKey = Self.fullKey(key) else { return defaultValue }
        lock.lock()
        defer { lock.unlock() }
        return storedInt(forFullKey: fullKey) ?? defaultValue
    }

    /// Stores an integer value clamped to `±maxIntMagnitude`.
    public func setInt(_ value: Int, forKey key: String) {
        guard let fullKey = Self.fullKey(key) else { return }
        lock.lock()
        defer { lock.unlock() }
        guard canStore(fullKey) else { return }
        defaults.set(Self.clampInt(value), forKey: fullKey)
    }

    /// Atomically adds `delta` to an integer counter, clamping to `[minValue, maxValue]`
    /// (further bounded by `±maxIntMagnitude`) without signed integer overflow.
    ///
    /// Returns the persisted integer, or `nil` when `key` is invalid or the store is at capacity.
    /// If `minValue > maxValue`, the bounds are swapped so clamping remains well-defined.
    @discardableResult
    public func tryIncrementInt(
        forKey key: String,
        by delta: Int = 1,
        min minValue: Int = -FichaStateStore.maxIntMagnitude,
        max maxValue: Int = FichaStateStore.maxIntMagnitude
    ) -> Int? {
        guard let fullKey = Self.fullKey(key) else { return nil }
        lock.lock()
        defer { lock.unlock() }
        guard canStore(fullKey) else { return nil }
        let current = storedInt(forFullKey: fullKey) ?? 0
        let bounds = Self.normalizedIntBounds(min: minValue, max: maxValue)
        let next = Self.clampedIntAdd(current, delta, lower: bounds.lower, upper: bounds.upper)
        defaults.set(next, forKey: fullKey)
        return next
    }

    /// Atomically adds `delta` to an integer counter, clamping to `[minValue, maxValue]`
    /// (further bounded by `±maxIntMagnitude`) without signed integer overflow.
    ///
    /// Returns `0` when `key` is invalid or the store is at capacity for a new key.
    @discardableResult
    public func incrementInt(
        forKey key: String,
        by delta: Int = 1,
        min minValue: Int = -FichaStateStore.maxIntMagnitude,
        max maxValue: Int = FichaStateStore.maxIntMagnitude
    ) -> Int {
        tryIncrementInt(forKey: key, by: delta, min: minValue, max: maxValue) ?? 0
    }

    // MARK: - Strings

    public func string(forKey key: String) -> String? {
        guard let fullKey = Self.fullKey(key) else { return nil }
        lock.lock()
        defer { lock.unlock() }
        return defaults.string(forKey: fullKey).map(Self.sanitizedString)
    }

    /// Stores `value`, stripping NUL bytes and truncating to `maxStringLength` characters.
    public func setString(_ value: String, forKey key: String) {
        guard let fullKey = Self.fullKey(key) else { return }
        lock.lock()
        defer { lock.unlock() }
        guard canStore(fullKey) else { return }
        defaults.set(Self.sanitizedString(value), forKey: fullKey)
    }

    // MARK: - Inspection & Reset

    /// Returns `true` when a value is currently persisted for `key`.
    public func containsValue(forKey key: String) -> Bool {
        guard let fullKey = Self.fullKey(key) else { return false }
        lock.lock()
        defer { lock.unlock() }
        return defaults.object(forKey: fullKey) != nil
    }

    /// Number of stored state entries under the Ficha state key prefix.
    public var keyCount: Int {
        lock.lock()
        defer { lock.unlock() }
        var count = 0
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(Self.keyPrefix) {
            count += 1
        }
        return count
    }

    /// Returns all currently stored, canonical state keys sorted lexicographically.
    public func allKeys() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return defaults.dictionaryRepresentation().keys.compactMap { rawKey in
            guard rawKey.hasPrefix(Self.keyPrefix) else { return nil }
            let suffix = String(rawKey.dropFirst(Self.keyPrefix.count))
            return Self.sanitizedKey(suffix) == suffix ? suffix : nil
        }.sorted()
    }

    /// Returns all stored state values keyed by their unprefixed state key.
    /// Malformed keys and non-finite numeric entries are filtered out, and values are bounded.
    public func allValues() -> [String: Any] {
        lock.lock()
        defer { lock.unlock() }
        var result: [String: Any] = [:]
        for (rawKey, value) in defaults.dictionaryRepresentation() where rawKey.hasPrefix(Self.keyPrefix) {
            let suffix = String(rawKey.dropFirst(Self.keyPrefix.count))
            guard Self.sanitizedKey(suffix) == suffix else { continue }
            if let num = value as? NSNumber {
                if CFGetTypeID(num) == CFBooleanGetTypeID() {
                    result[suffix] = num.boolValue
                } else {
                    let d = num.doubleValue
                    guard d.isFinite else { continue }
                    let clamped = Self.clampDouble(d)
                    if clamped.rounded() == clamped && abs(clamped) <= Double(Self.maxIntMagnitude) {
                        result[suffix] = Int(clamped)
                    } else {
                        result[suffix] = clamped
                    }
                }
            } else if let str = value as? String {
                result[suffix] = Self.sanitizedString(str)
            } else {
                result[suffix] = value
            }
        }
        return result
    }

    public func removeValue(forKey key: String) {
        _ = resetValue(forKey: key)
    }

    /// Removes the stored value for `key`. Returns `true` if a value existed and was removed.
    @discardableResult
    public func resetValue(forKey key: String) -> Bool {
        guard let fullKey = Self.fullKey(key) else { return false }
        lock.lock()
        defer { lock.unlock() }
        let existed = defaults.object(forKey: fullKey) != nil
        defaults.removeObject(forKey: fullKey)
        return existed
    }

    /// Removes all Ficha state entries while leaving unrelated `UserDefaults` keys intact.
    /// Returns the number of removed state keys.
    @discardableResult
    public func resetAll() -> Int {
        lock.lock()
        defer { lock.unlock() }
        let prefixedKeys = defaults.dictionaryRepresentation().keys.filter { $0.hasPrefix(Self.keyPrefix) }
        for key in prefixedKeys {
            defaults.removeObject(forKey: key)
        }
        return prefixedKeys.count
    }

    // MARK: - Private Helpers

    private static func fullKey(_ key: String) -> String? {
        sanitizedKey(key).map { keyPrefix + $0 }
    }

    private static func clampDouble(_ value: Double) -> Double {
        let clamped = Swift.min(Swift.max(value, -maxMagnitude), maxMagnitude)
        return clamped == 0 ? 0 : clamped
    }

    private static func clampInt(_ value: Int) -> Int {
        Swift.min(Swift.max(value, -maxIntMagnitude), maxIntMagnitude)
    }

    private static func normalizedDoubleBounds(min minValue: Double, max maxValue: Double) -> (lower: Double, upper: Double)? {
        guard !minValue.isNaN, !maxValue.isNaN else { return nil }
        let a = clampDouble(minValue)
        let b = clampDouble(maxValue)
        return a <= b ? (a, b) : (b, a)
    }

    private static func normalizedIntBounds(min minValue: Int, max maxValue: Int) -> (lower: Int, upper: Int) {
        let a = clampInt(minValue)
        let b = clampInt(maxValue)
        return a <= b ? (a, b) : (b, a)
    }

    private static func clampedIntAdd(_ current: Int, _ delta: Int, lower: Int, upper: Int) -> Int {
        let (sum, overflow) = current.addingReportingOverflow(delta)
        let rawNext = overflow ? (delta > 0 ? upper : lower) : sum
        return Swift.min(Swift.max(rawNext, lower), upper)
    }

    /// Reads a stored finite numeric value clamped to `±maxMagnitude`, or `nil` if absent/non-numeric/non-finite.
    /// Caller must hold `lock`.
    private func storedDouble(forFullKey fullKey: String) -> Double? {
        guard let raw = defaults.object(forKey: fullKey) else { return nil }
        if let num = raw as? NSNumber {
            if CFGetTypeID(num) == CFBooleanGetTypeID() {
                return nil
            }
            let value = num.doubleValue
            guard value.isFinite else { return nil }
            return Self.clampDouble(value)
        }
        if let str = raw as? String,
           let parsed = Double(str.trimmingCharacters(in: .whitespacesAndNewlines)),
           parsed.isFinite {
            return Self.clampDouble(parsed)
        }
        return nil
    }

    /// Reads a stored integer value clamped to `±maxIntMagnitude`, or `nil` if absent/non-numeric/non-finite.
    /// Caller must hold `lock`.
    private func storedInt(forFullKey fullKey: String) -> Int? {
        guard let value = storedDouble(forFullKey: fullKey) else { return nil }
        return Int(value.rounded(.towardZero))
    }

    /// `true` when `fullKey` already exists or there is room for another key. Caller must hold `lock`.
    private func canStore(_ fullKey: String) -> Bool {
        if defaults.object(forKey: fullKey) != nil { return true }
        var count = 0
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(Self.keyPrefix) {
            count += 1
            if count >= Self.maxKeyCount { return false }
        }
        return true
    }
}
