import Foundation

/// Persists lightweight interactive widget state (counters, toggles, status flags)
/// in the shared App Group container so `AppIntent` interactions and templates stay in sync.
///
/// All keys are sanitized (see `sanitizedKey(_:)`) and values are bounded so an untrusted widget spec
/// cannot grow the shared defaults domain without limit. The internal lock serializes access within one
/// process; read-modify-write operations (`toggleBool`, `incrementDouble`) are issued by the widget
/// extension process only, so there is no second writer to race with.
public final class FichaStateStore: @unchecked Sendable {
    public static let shared = FichaStateStore()
    private static let keyPrefix = "ficha.state."

    /// Maximum length of a state key.
    public static let maxKeyLength = 64
    /// Maximum number of distinct state keys that may be stored.
    public static let maxKeyCount = 64
    /// Maximum stored string length (longer values are truncated).
    public static let maxStringLength = 512
    /// Absolute bound for stored numeric values (keeps counters finite and displayable).
    public static let maxMagnitude: Double = 1_000_000_000_000

    /// Returns `key` trimmed if it is 1...`maxKeyLength` characters of `[A-Za-z0-9_-]`, otherwise `nil`.
    /// Dots are rejected because `.` separates template key-path segments (`{{state.key}}`).
    public static func sanitizedKey(_ key: String) -> String? {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.utf8.count <= maxKeyLength else { return nil }
        let valid = trimmed.utf8.allSatisfy { byte in
            (byte >= 48 && byte <= 57) || (byte >= 65 && byte <= 90) || (byte >= 97 && byte <= 122) || byte == 95 || byte == 45
        }
        return valid ? trimmed : nil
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

    /// Flips a boolean. Returns the new value, or `defaultValue` unchanged when the key is invalid or the store is full.
    @discardableResult
    public func toggleBool(forKey key: String, defaultValue: Bool = false) -> Bool {
        guard let fullKey = Self.fullKey(key) else { return defaultValue }
        lock.lock()
        defer { lock.unlock() }
        let current = defaults.object(forKey: fullKey) != nil ? defaults.bool(forKey: fullKey) : defaultValue
        guard canStore(fullKey) else { return current }
        let next = !current
        defaults.set(next, forKey: fullKey)
        return next
    }

    public func double(forKey key: String, defaultValue: Double = 0) -> Double {
        guard let fullKey = Self.fullKey(key) else { return defaultValue }
        lock.lock()
        defer { lock.unlock() }
        guard defaults.object(forKey: fullKey) != nil else { return defaultValue }
        return defaults.double(forKey: fullKey)
    }

    /// Adds `delta` to a counter, clamping to `±maxMagnitude`. Non-finite deltas are ignored.
    @discardableResult
    public func incrementDouble(forKey key: String, by delta: Double = 1) -> Double {
        guard let fullKey = Self.fullKey(key) else { return 0 }
        lock.lock()
        defer { lock.unlock() }
        let stored = defaults.object(forKey: fullKey) != nil ? defaults.double(forKey: fullKey) : 0
        let current = stored.isFinite ? stored : 0
        guard delta.isFinite, canStore(fullKey) else { return current }
        let next = min(max(current + delta, -Self.maxMagnitude), Self.maxMagnitude)
        defaults.set(next, forKey: fullKey)
        return next
    }

    public func string(forKey key: String) -> String? {
        guard let fullKey = Self.fullKey(key) else { return nil }
        lock.lock()
        defer { lock.unlock() }
        return defaults.string(forKey: fullKey)
    }

    /// Stores `value`, truncated to `maxStringLength` characters.
    public func setString(_ value: String, forKey key: String) {
        guard let fullKey = Self.fullKey(key) else { return }
        lock.lock()
        defer { lock.unlock() }
        guard canStore(fullKey) else { return }
        defaults.set(String(value.prefix(Self.maxStringLength)), forKey: fullKey)
    }

    /// Returns all stored state values keyed by their unprefixed state key.
    public func allValues() -> [String: Any] {
        lock.lock()
        defer { lock.unlock() }
        var result: [String: Any] = [:]
        for (rawKey, value) in defaults.dictionaryRepresentation() where rawKey.hasPrefix(Self.keyPrefix) {
            let cleanKey = String(rawKey.dropFirst(Self.keyPrefix.count))
            if let num = value as? NSNumber, CFGetTypeID(num) != CFBooleanGetTypeID() {
                let d = num.doubleValue
                if d.rounded() == d && abs(d) < Double(Int.max) {
                    result[cleanKey] = Int(d)
                } else {
                    result[cleanKey] = d
                }
            } else {
                result[cleanKey] = value
            }
        }
        return result
    }

    public func removeValue(forKey key: String) {
        guard let fullKey = Self.fullKey(key) else { return }
        lock.lock()
        defer { lock.unlock() }
        defaults.removeObject(forKey: fullKey)
    }

    private static func fullKey(_ key: String) -> String? {
        sanitizedKey(key).map { keyPrefix + $0 }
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
