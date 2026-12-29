import AppIntents
import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

/// Interactive `AppIntent` executed when a user taps a `button` node in a Ficha widget.
public struct FichaActionIntent: AppIntent {
    public static var title: LocalizedStringResource = "Run Ficha Widget Action"
    public static var description = IntentDescription("Executes a declarative Ficha widget button action.")

    /// Action type string that resets a single sanitized `stateKey` without altering `WidgetActionKind`.
    public static let resetStateActionType = "resetState"

    @Parameter(title: "Action Type")
    public var actionType: String

    @Parameter(title: "State Key")
    public var stateKey: String?

    @Parameter(title: "Delta")
    public var delta: Double?

    @Parameter(title: "Value")
    public var value: String?

    @Parameter(title: "Webhook URL")
    public var webhookURL: String?

    @Parameter(title: "HTTP Method")
    public var method: String?

    @Parameter(title: "Minimum Value")
    public var minValue: Double?

    @Parameter(title: "Maximum Value")
    public var maxValue: Double?

    public init() {
        self.actionType = WidgetActionKind.refresh.rawValue
    }

    public init(action: WidgetNodeAction, fallbackStateKey: String? = nil) {
        self.actionType = action.type.rawValue
        self.stateKey = action.stateKey ?? fallbackStateKey
        self.delta = action.delta
        self.value = action.value
        self.webhookURL = action.webhookURL
        self.method = action.method
        self.minValue = nil
        self.maxValue = nil
    }

    public init(
        actionType: String,
        stateKey: String? = nil,
        delta: Double? = nil,
        value: String? = nil,
        webhookURL: String? = nil,
        method: String? = nil,
        minValue: Double? = nil,
        maxValue: Double? = nil
    ) {
        self.actionType = actionType
        self.stateKey = stateKey
        self.delta = delta
        self.value = value
        self.webhookURL = webhookURL
        self.method = method
        self.minValue = minValue
        self.maxValue = maxValue
    }

    /// Convenience factory for resetting a single widget state key.
    public static func resetState(key: String) -> FichaActionIntent {
        FichaActionIntent(actionType: resetStateActionType, stateKey: key)
    }

    /// Executes the action against `store` and returns `true` when timelines should be reloaded.
    @discardableResult
    func execute(
        in store: FichaStateStore = .shared,
        sendWebhook: (@Sendable (_ rawURL: String, _ method: String?, _ body: Data?) async -> Bool)? = nil
    ) async -> Bool {
        let normalizedAction = actionType.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalizedAction == Self.resetStateActionType {
            guard let key = stateKey.flatMap(FichaStateStore.sanitizedKey) else {
                return false
            }
            return store.resetValue(forKey: key)
        }

        let kind = WidgetActionKind(rawValue: normalizedAction) ?? .refresh
        switch kind {
        case .refresh:
            return true
        case .toggleState:
            guard let key = stateKey.flatMap(FichaStateStore.sanitizedKey) else {
                return false
            }
            return store.tryToggleBool(forKey: key) != nil
        case .incrementState:
            guard let key = stateKey.flatMap(FichaStateStore.sanitizedKey) else {
                return false
            }
            let step = delta ?? 1
            guard step.isFinite else { return false }
            if let minValue, minValue.isNaN { return false }
            if let maxValue, maxValue.isNaN { return false }

            let existed = store.containsValue(forKey: key)
            if minValue != nil || maxValue != nil {
                _ = store.incrementDouble(
                    forKey: key,
                    by: step,
                    min: minValue ?? -FichaStateStore.maxMagnitude,
                    max: maxValue ?? FichaStateStore.maxMagnitude
                )
            } else {
                _ = store.incrementDouble(forKey: key, by: step)
            }
            return existed || store.containsValue(forKey: key)
        case .setState:
            guard let key = stateKey.flatMap(FichaStateStore.sanitizedKey) else {
                return false
            }
            let existed = store.containsValue(forKey: key)
            store.setString(value ?? "", forKey: key)
            return existed || store.containsValue(forKey: key)
        case .webhook:
            // Delivery is best-effort: a failed webhook must not fail the tap or skip the timeline reload.
            if let rawURL = webhookURL, FichaURLPolicy.remoteURL(from: rawURL) != nil {
                let normalizedMethod = Self.normalizedWebhookMethod(method)
                let body: Data?
                if normalizedMethod == "GET" {
                    body = nil
                } else {
                    body = value?.data(using: .utf8).map { Data($0.prefix(FichaNetwork.maxWebhookBodyBytes)) }
                }
                if let sendWebhook {
                    _ = await sendWebhook(rawURL, normalizedMethod, body)
                } else {
                    _ = await FichaNetwork.sendWebhook(rawURL: rawURL, method: normalizedMethod, body: body)
                }
            }
            return true
        }
    }

    public func perform() async throws -> some IntentResult {
        let shouldReload = await execute(in: .shared)
        #if canImport(WidgetKit)
        if shouldReload {
            WidgetCenter.shared.reloadAllTimelines()
        }
        #endif
        return .result()
    }

    static func normalizedWebhookMethod(_ method: String?) -> String {
        let normalized = method?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return normalized == "GET" ? "GET" : "POST"
    }
}

/// Interactive `AppIntent` executed when a user flips a `toggle` node in a Ficha widget.
public struct FichaToggleIntent: AppIntent {
    public static var title: LocalizedStringResource = "Toggle Ficha Widget State"
    public static var description = IntentDescription("Toggles a shared state key for a Ficha widget.")

    @Parameter(title: "State Key")
    public var stateKey: String

    @Parameter(title: "Webhook URL")
    public var webhookURL: String?

    /// State assumed when nothing is stored yet; must match what the rendered toggle displays.
    @Parameter(title: "Default On", default: false)
    public var defaultOn: Bool

    public init() {
        self.stateKey = "default"
        self.defaultOn = false
    }

    public init(stateKey: String, webhookURL: String? = nil, defaultOn: Bool = false) {
        self.stateKey = stateKey
        self.webhookURL = webhookURL
        self.defaultOn = defaultOn
    }

    /// Executes the toggle against `store`. Returns the persisted value, or `nil` when rejected.
    @discardableResult
    func execute(
        in store: FichaStateStore = .shared,
        sendWebhook: (@Sendable (_ rawURL: String, _ method: String?, _ body: Data?) async -> Bool)? = nil
    ) async -> Bool? {
        guard let sanitizedKey = FichaStateStore.sanitizedKey(stateKey),
              let newValue = store.tryToggleBool(forKey: sanitizedKey, defaultValue: defaultOn) else {
            return nil
        }

        if let rawURL = webhookURL, FichaURLPolicy.remoteURL(from: rawURL) != nil {
            let body = FichaNetwork.toggleWebhookBody(key: sanitizedKey, value: newValue)
            if let sendWebhook {
                _ = await sendWebhook(rawURL, "POST", body)
            } else {
                _ = await FichaNetwork.sendWebhook(rawURL: rawURL, method: "POST", body: body)
            }
        }
        return newValue
    }

    public func perform() async throws -> some IntentResult {
        let updated = await execute(in: .shared)
        #if canImport(WidgetKit)
        if updated != nil {
            WidgetCenter.shared.reloadAllTimelines()
        }
        #endif
        return .result()
    }
}

/// Interactive `AppIntent` that atomically steps an integer counter within optional bounds.
public struct FichaStepStateIntent: AppIntent {
    public static var title: LocalizedStringResource = "Step Ficha Widget Counter"
    public static var description = IntentDescription("Atomically increments or decrements an integer Ficha widget counter within optional bounds.")

    @Parameter(title: "State Key")
    public var stateKey: String

    @Parameter(title: "Step", default: 1)
    public var step: Int

    @Parameter(title: "Minimum Value")
    public var minValue: Int?

    @Parameter(title: "Maximum Value")
    public var maxValue: Int?

    public init() {
        self.stateKey = "default"
        self.step = 1
        self.minValue = nil
        self.maxValue = nil
    }

    public init(stateKey: String, step: Int = 1, minValue: Int? = nil, maxValue: Int? = nil) {
        self.stateKey = stateKey
        self.step = step
        self.minValue = minValue
        self.maxValue = maxValue
    }

    /// Executes the atomic integer step against `store`. Returns the clamped value, or `nil` when rejected.
    @discardableResult
    func execute(in store: FichaStateStore = .shared) -> Int? {
        store.tryIncrementInt(
            forKey: stateKey,
            by: step,
            min: minValue ?? -FichaStateStore.maxIntMagnitude,
            max: maxValue ?? FichaStateStore.maxIntMagnitude
        )
    }

    public func perform() async throws -> some IntentResult {
        let updated = execute(in: .shared)
        #if canImport(WidgetKit)
        if updated != nil {
            WidgetCenter.shared.reloadAllTimelines()
        }
        #endif
        return .result()
    }
}

/// Interactive `AppIntent` that clears a single Ficha widget state key or resets all stored state.
public struct FichaResetStateIntent: AppIntent {
    public static var title: LocalizedStringResource = "Reset Ficha Widget State"
    public static var description = IntentDescription("Clears a single state key or resets all stored Ficha widget state.")

    @Parameter(title: "State Key")
    public var stateKey: String?

    /// When `true`, clears all stored Ficha widget state keys regardless of `stateKey`.
    /// Defaults to `false` so invoking without a key is a safe no-op.
    @Parameter(title: "Reset All", default: false)
    public var resetAll: Bool

    public init() {
        self.stateKey = nil
        self.resetAll = false
    }

    public init(stateKey: String) {
        self.stateKey = stateKey
        self.resetAll = false
    }

    public init(resetAll: Bool) {
        self.stateKey = nil
        self.resetAll = resetAll
    }

    /// Executes the reset against `store` and returns the number of removed state keys.
    @discardableResult
    func execute(in store: FichaStateStore = .shared) -> Int {
        if resetAll {
            return store.resetAll()
        }
        guard let key = stateKey.flatMap(FichaStateStore.sanitizedKey) else {
            return 0
        }
        return store.resetValue(forKey: key) ? 1 : 0
    }

    public func perform() async throws -> some IntentResult {
        let removedCount = execute(in: .shared)
        #if canImport(WidgetKit)
        if removedCount > 0 {
            WidgetCenter.shared.reloadAllTimelines()
        }
        #endif
        return .result()
    }
}
