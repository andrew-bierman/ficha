import SwiftUI
import FichaCore

/// Action configuration section (`button` / `toggle`) extracted from `NodeInspectorView`.
extension NodeInspectorView {
    var actionSection: some View {
        Section("Action") {
            Picker("Kind", selection: actionKindBinding) {
                ForEach(WidgetActionKind.allCases, id: \.self) { kind in
                    Text(actionKindTitle(kind)).tag(kind)
                }
            }
            TextField("State Key", text: actionStateKeyBinding, prompt: Text("count"))
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif
            InspectorNumberField(title: "Delta", value: actionDeltaBinding, placeholder: "1")
            TextField("Webhook URL", text: actionWebhookBinding, prompt: Text("https://example.com/hook"))
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                .keyboardType(.URL)
                #endif
            if actionKind == .setState {
                TextField("Value", text: actionValueBinding, prompt: Text("on"))
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
            }
            Text(actionSummary)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Action bindings

    private var currentAction: WidgetNodeAction {
        node.action ?? WidgetNodeAction(type: defaultActionKind, stateKey: node.stateKey)
    }

    private var defaultActionKind: WidgetActionKind {
        node.type == .toggle ? .toggleState : .refresh
    }

    private var actionKind: WidgetActionKind {
        currentAction.type
    }

    private var actionSummary: String {
        switch actionKind {
        case .refresh:
            return "Reloads the widget timeline."
        case .toggleState:
            return "Toggles a boolean state key such as \(currentAction.stateKey ?? node.stateKey ?? "enabled")."
        case .incrementState:
            return "Adds delta to a numeric state key such as \(currentAction.stateKey ?? "count")."
        case .setState:
            return "Sets a state key to a fixed value."
        case .webhook:
            return "Sends an HTTPS request via AppIntent."
        }
    }

    private var actionKindBinding: Binding<WidgetActionKind> {
        Binding(
            get: { actionKind },
            set: { kind in
                var action = currentAction
                action.type = kind
                if action.stateKey == nil,
                   kind == .toggleState || kind == .incrementState || kind == .setState {
                    action.stateKey = node.stateKey ?? "count"
                }
                guard node.action != action else { return }
                node.action = action
                onChange()
            }
        )
    }

    private var actionStateKeyBinding: Binding<String> {
        Binding(
            get: { currentAction.stateKey ?? "" },
            set: { raw in
                var action = currentAction
                let newValue: String? = raw.isEmpty ? nil : raw
                guard action.stateKey != newValue else { return }
                action.stateKey = newValue
                node.action = action
                onChange()
            }
        )
    }

    private var actionDeltaBinding: Binding<Double?> {
        Binding(
            get: { currentAction.delta },
            set: { newValue in
                var action = currentAction
                guard action.delta != newValue else { return }
                action.delta = newValue
                node.action = action
                onChange()
            }
        )
    }

    private var actionWebhookBinding: Binding<String> {
        Binding(
            get: { currentAction.webhookURL ?? "" },
            set: { raw in
                var action = currentAction
                let newValue: String? = raw.isEmpty ? nil : raw
                guard action.webhookURL != newValue else { return }
                action.webhookURL = newValue
                node.action = action
                onChange()
            }
        )
    }

    private var actionValueBinding: Binding<String> {
        Binding(
            get: { currentAction.value ?? "" },
            set: { raw in
                var action = currentAction
                let newValue: String? = raw.isEmpty ? nil : raw
                guard action.value != newValue else { return }
                action.value = newValue
                node.action = action
                onChange()
            }
        )
    }

    private func actionKindTitle(_ kind: WidgetActionKind) -> String {
        switch kind {
        case .refresh: "Refresh"
        case .toggleState: "Toggle State"
        case .incrementState: "Increment State"
        case .setState: "Set State"
        case .webhook: "Webhook"
        }
    }
}
