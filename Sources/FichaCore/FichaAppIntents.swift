import AppIntents
import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

/// Interactive `AppIntent` executed when a user taps a `button` node in a Ficha widget.
public struct FichaActionIntent: AppIntent {
    public static var title: LocalizedStringResource = "Run Ficha Widget Action"
    public static var description = IntentDescription("Executes a declarative Ficha widget button action.")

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
    }

    public func perform() async throws -> some IntentResult {
        let kind = WidgetActionKind(rawValue: actionType) ?? .refresh
        switch kind {
        case .refresh:
            break
        case .toggleState:
            if let key = stateKey, !key.isEmpty {
                FichaStateStore.shared.toggleBool(forKey: key)
            }
        case .incrementState:
            if let key = stateKey, !key.isEmpty {
                FichaStateStore.shared.incrementDouble(forKey: key, by: delta ?? 1)
            }
        case .setState:
            if let key = stateKey, !key.isEmpty {
                FichaStateStore.shared.setString(value ?? "", forKey: key)
            }
        case .webhook:
            if let rawURL = webhookURL?.trimmingCharacters(in: .whitespacesAndNewlines),
               let url = URL(string: rawURL) {
                var request = URLRequest(url: url, timeoutInterval: 8)
                request.httpMethod = (method?.uppercased() == "GET") ? "GET" : "POST"
                if let value, request.httpMethod == "POST" {
                    request.httpBody = value.data(using: .utf8)
                    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                }
                _ = try? await URLSession.shared.data(for: request)
            }
        }

        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
        return .result()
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

    public init() {
        self.stateKey = "default"
    }

    public init(stateKey: String, webhookURL: String? = nil) {
        self.stateKey = stateKey
        self.webhookURL = webhookURL
    }

    public func perform() async throws -> some IntentResult {
        let newValue = FichaStateStore.shared.toggleBool(forKey: stateKey)
        if let rawURL = webhookURL?.trimmingCharacters(in: .whitespacesAndNewlines),
           let url = URL(string: rawURL) {
            var request = URLRequest(url: url, timeoutInterval: 8)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = "{\"key\":\"\(stateKey)\",\"value\":\(newValue)}".data(using: .utf8)
            _ = try? await URLSession.shared.data(for: request)
        }

        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
        return .result()
    }
}
