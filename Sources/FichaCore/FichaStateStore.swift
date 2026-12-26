import Foundation

/// Persists lightweight interactive widget state (counters, toggles, status flags)
/// in the shared App Group container so `AppIntent` interactions and templates stay in sync.
public final class FichaStateStore: @unchecked Sendable {
    public static let shared = FichaStateStore()
    private static let keyPrefix = "ficha.state."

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
        lock.lock()
        defer { lock.unlock() }
        let fullKey = Self.keyPrefix + key
        guard defaults.object(forKey: fullKey) != nil else { return defaultValue }
        return defaults.bool(forKey: fullKey)
    }

    public func setBool(_ value: Bool, forKey key: String) {
        lock.lock()
        defer { lock.unlock() }
        defaults.set(value, forKey: Self.keyPrefix + key)
    }

    @discardableResult
    public func toggleBool(forKey key: String, defaultValue: Bool = false) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        let fullKey = Self.keyPrefix + key
        let current = defaults.object(forKey: fullKey) != nil ? defaults.bool(forKey: fullKey) : defaultValue
        let next = !current
        defaults.set(next, forKey: fullKey)
        return next
    }

    public func double(forKey key: String, defaultValue: Double = 0) -> Double {
        lock.lock()
        defer { lock.unlock() }
        let fullKey = Self.keyPrefix + key
        guard defaults.object(forKey: fullKey) != nil else { return defaultValue }
        return defaults.double(forKey: fullKey)
    }

    @discardableResult
    public func incrementDouble(forKey key: String, by delta: Double = 1) -> Double {
        lock.lock()
        defer { lock.unlock() }
        let fullKey = Self.keyPrefix + key
        let current = defaults.object(forKey: fullKey) != nil ? defaults.double(forKey: fullKey) : 0
        let next = current + delta
        defaults.set(next, forKey: fullKey)
        return next
    }

    public func string(forKey key: String) -> String? {
        lock.lock()
        defer { lock.unlock() }
        return defaults.string(forKey: Self.keyPrefix + key)
    }

    public func setString(_ value: String, forKey key: String) {
        lock.lock()
        defer { lock.unlock() }
        defaults.set(value, forKey: Self.keyPrefix + key)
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
        lock.lock()
        defer { lock.unlock() }
        defaults.removeObject(forKey: Self.keyPrefix + key)
    }
}
