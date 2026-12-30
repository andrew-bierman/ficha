import SwiftUI
import FichaCore
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Sheet-ready, context-aware inspector for the selected `WidgetNode`: type-specific content
/// controls (in `NodeInspectorContentSection.swift`), action configuration (`NodeInspectorActionSection.swift`),
/// and shared modifiers (`NodeInspectorModifiersSection.swift`).
struct NodeInspectorView: View {
    @Binding var node: WidgetNode
    var accentHex: String = "#38BDF8"
    var sampleJSON: String? = nil
    var onChange: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) var dynamicTypeSize
    @State var showingSymbolPicker = false
    @State private var copiedNodeID = false
    @State private var copyNodeIDToken = 0

    let textStyleNames = [
        "largeTitle", "title", "title2", "title3", "headline",
        "subheadline", "callout", "body", "footnote", "caption", "caption2"
    ]

    init(
        node: Binding<WidgetNode>,
        accentHex: String = "#38BDF8",
        sampleJSON: String? = nil,
        onChange: @escaping () -> Void = {}
    ) {
        self._node = node
        self.accentHex = accentHex
        self.sampleJSON = sampleJSON
        self.onChange = onChange
    }

    var body: some View {
        NavigationStack {
            Form {
                contentSection

                if node.type == .button || node.type == .toggle {
                    actionSection
                }

                Section("Link") {
                    TextField("URL", text: bindOptionalText(\.url), prompt: Text("myapp://detail"))
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        #endif
                        .accessibilityLabel(Text("Link URL"))
                        .accessibilityHint(Text("Optional deep link opened when tapping this node"))
                }

                textStyleSection
                appearanceSection
                borderFrameSection
                identitySection
            }
            .formStyle(.grouped)
            #if os(iOS)
            .scrollDismissesKeyboard(.interactively)
            #endif
            .navigationTitle("\(typeDisplayName) Inspector")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                        .keyboardShortcut(.defaultAction)
                }
            }
            .duoDisableVerticalToolbar()
            .sheet(isPresented: $showingSymbolPicker) {
                SFSymbolPicker(selection: bindOptionalText(\.systemName))
                    .formPresentationSizing()
            }
            .task(id: copyNodeIDToken) {
                guard copiedNodeID else { return }
                try? await Task.sleep(for: .seconds(1.8))
                if !Task.isCancelled { copiedNodeID = false }
            }
            .onDisappear { copiedNodeID = false }
        }
    }

    private var identitySection: some View {
        Section("Node") {
            LabeledContent("Type", value: typeDisplayName)
            LabeledContent("ID") {
                HStack(spacing: 6) {
                    Text(node.id)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Button(
                        copiedNodeID ? "Copied" : "Copy ID",
                        systemImage: copiedNodeID ? "checkmark" : "doc.on.doc"
                    ) {
                        copyNodeID()
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .accessibilityLabel(Text(copiedNodeID ? "Copied node ID" : "Copy node ID"))
                }
            }
        }
    }

    private func copyNodeID() {
        #if canImport(UIKit)
        UIPasteboard.general.string = node.id
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(node.id, forType: .string)
        #endif
        copiedNodeID = true
        copyNodeIDToken += 1
    }

    // MARK: Node bindings

    func bind<T: Equatable>(_ keyPath: WritableKeyPath<WidgetNode, T>) -> Binding<T> {
        Binding(
            get: { node[keyPath: keyPath] },
            set: { newValue in
                guard node[keyPath: keyPath] != newValue else { return }
                node[keyPath: keyPath] = newValue
                onChange()
            }
        )
    }

    func bindOptionalText(_ keyPath: WritableKeyPath<WidgetNode, String?>) -> Binding<String> {
        Binding(
            get: { node[keyPath: keyPath] ?? "" },
            set: { raw in
                let newValue: String? = raw.isEmpty ? nil : raw
                guard node[keyPath: keyPath] != newValue else { return }
                node[keyPath: keyPath] = newValue
                onChange()
            }
        )
    }

    func bindEnum<T: Equatable>(
        _ keyPath: WritableKeyPath<WidgetNode, T?>,
        default defaultValue: T
    ) -> Binding<T> {
        Binding(
            get: { node[keyPath: keyPath] ?? defaultValue },
            set: { newValue in
                guard node[keyPath: keyPath] != newValue else { return }
                node[keyPath: keyPath] = newValue
                onChange()
            }
        )
    }

    func bindFlag(_ keyPath: WritableKeyPath<WidgetNode, Bool?>) -> Binding<Bool> {
        Binding(
            get: { node[keyPath: keyPath] ?? false },
            set: { newValue in
                let normalized: Bool? = newValue ? true : nil
                guard node[keyPath: keyPath] != normalized else { return }
                node[keyPath: keyPath] = normalized
                onChange()
            }
        )
    }

    var defaultOnBinding: Binding<Bool> {
        Binding(
            get: { (node.value ?? 0) != 0 },
            set: { isOn in
                let newValue: Double? = isOn ? 1 : nil
                guard node.value != newValue else { return }
                node.value = newValue
                onChange()
            }
        )
    }

    func appendToken(_ token: String, to keyPath: WritableKeyPath<WidgetNode, String?>) {
        let current = node[keyPath: keyPath] ?? ""
        let updated = current + token
        guard node[keyPath: keyPath] != updated else { return }
        node[keyPath: keyPath] = updated
        onChange()
    }

    // MARK: Labels

    private var typeDisplayName: String {
        switch node.type {
        case .vstack: "VStack"
        case .hstack: "HStack"
        case .zstack: "ZStack"
        case .grid: "Grid"
        case .spacer: "Spacer"
        case .divider: "Divider"
        case .text: "Text"
        case .liveDate: "Live Date"
        case .symbol: "Symbol"
        case .image: "Image"
        case .badge: "Badge"
        case .gauge: "Gauge"
        case .sparkline: "Sparkline"
        case .chart: "Chart"
        case .shape: "Shape"
        case .button: "Button"
        case .toggle: "Toggle"
        }
    }
}
