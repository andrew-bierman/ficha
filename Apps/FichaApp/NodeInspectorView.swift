import SwiftUI
import FichaCore
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Sheet-ready, context-aware inspector for the selected `WidgetNode`: type-specific content
/// controls (template tokens, SF Symbols, gauge/chart/liveDate/action fields) plus shared modifiers.
struct NodeInspectorView: View {
    @Binding var node: WidgetNode
    var accentHex: String = "#38BDF8"
    var sampleJSON: String? = nil
    var onChange: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showingSymbolPicker = false
    @State private var copiedNodeID = false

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
            .onDisappear { copiedNodeID = false }
        }
    }

    // MARK: Type-specific content

    @ViewBuilder
    private var contentSection: some View {
        switch node.type {
        case .vstack, .hstack, .zstack:
            Section("Stack") {
                InspectorNumberField(title: "Spacing", value: bind(\.spacing), placeholder: "8")
                alignmentPicker
            }

        case .grid:
            Section("Grid") {
                InspectorIntField(title: "Columns", value: bind(\.columns), placeholder: "2")
                InspectorNumberField(title: "Spacing", value: bind(\.spacing), placeholder: "8")
                alignmentPicker
            }

        case .spacer:
            Section("Spacer") {
                InspectorNumberField(title: "Min Length", value: bind(\.spacing), placeholder: "0")
                    .accessibilityLabel(Text("Minimum Length"))
            }

        case .divider:
            Section("Divider") {
                Text("Renders a thin separator rule.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

        case .text:
            Section("Text") {
                templateField("Text", keyPath: \.text, prompt: "Hello {{state.count}}")
                Picker("Alignment", selection: bindEnum(\.alignment, default: .leading)) {
                    ForEach(WidgetAlignment.allCases, id: \.self) { alignment in
                        Text(alignment.rawValue.capitalized).tag(alignment)
                    }
                }
            }

        case .liveDate:
            Section("Live Date") {
                Picker("Date Style", selection: bindEnum(\.dateStyle, default: .timer)) {
                    ForEach(WidgetLiveDateStyle.allCases, id: \.self) { style in
                        Text(liveDateStyleTitle(style)).tag(style)
                    }
                }
                templateField("Target Date", keyPath: \.targetDate, prompt: "2026-12-31T00:00:00Z", inputStyle: .code)
                Text("Accepts ISO-8601, yyyy-MM-dd, epoch seconds, or a {{token}}.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

        case .symbol:
            Section("Symbol") {
                symbolNameField("SF Symbol")
                templateField(
                    "Label",
                    keyPath: \.label,
                    prompt: "Accessibility label",
                    accessibilityHint: "Spoken by VoiceOver for this symbol in the widget"
                )
            }

        case .image:
            Section("Image") {
                templateField("Image URL", keyPath: \.imageURL, prompt: "https://example.com/image.png", inputStyle: .url)
                symbolNameField("Placeholder Symbol")
                Picker("Content Mode", selection: bindEnum(\.contentMode, default: .fit)) {
                    ForEach(WidgetImageContentMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue.capitalized).tag(mode)
                    }
                }
                templateField(
                    "Label",
                    keyPath: \.label,
                    prompt: "Accessibility label",
                    accessibilityHint: "Spoken by VoiceOver for this image in the widget"
                )
            }

        case .badge:
            Section("Badge") {
                templateField("Text", keyPath: \.text, prompt: "New")
                symbolNameField("SF Symbol")
            }

        case .gauge:
            Section("Gauge") {
                Picker("Gauge Style", selection: bindEnum(\.gaugeStyle, default: .linear)) {
                    ForEach(WidgetGaugeStyle.allCases, id: \.self) { style in
                        Text(gaugeStyleTitle(style)).tag(style)
                    }
                }
                InspectorNumberField(title: "Value", value: bind(\.value), placeholder: "0.5")
                templateField("Value Template", keyPath: \.valueTemplate, prompt: "{{state.level}}", inputStyle: .code)
                InspectorNumberField(title: "Min Value", value: bind(\.minValue), placeholder: "0")
                    .accessibilityLabel(Text("Minimum Value"))
                InspectorNumberField(title: "Max Value", value: bind(\.maxValue), placeholder: "1")
                    .accessibilityLabel(Text("Maximum Value"))
                templateField("Label", keyPath: \.label, prompt: "Progress")
            }

        case .sparkline:
            Section("Sparkline") {
                TextField("Values Key", text: bindOptionalText(\.valuesKey), prompt: Text("metrics.steps"))
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityHint(Text("Dot-separated JSON key path for an array of numbers"))
                InspectorSeriesField(title: "Values", values: bind(\.values))
                    .accessibilityHint(Text("Comma-separated numbers"))
            }

        case .chart:
            Section("Chart") {
                Picker("Chart Type", selection: bindEnum(\.chartType, default: .bar)) {
                    ForEach(WidgetChartType.allCases, id: \.self) { type in
                        Text(type.rawValue.capitalized).tag(type)
                    }
                }
                TextField("Values Key", text: bindOptionalText(\.valuesKey), prompt: Text("metrics.steps"))
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityHint(Text("Dot-separated JSON key path for an array of numbers"))
                TextField("Labels Key", text: bindOptionalText(\.labelsKey), prompt: Text("metrics.days"))
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityHint(Text("Dot-separated JSON key path for an array of category labels"))
                InspectorSeriesField(title: "Values", values: bind(\.values))
                    .accessibilityHint(Text("Comma-separated numbers"))
                InspectorStringListField(title: "Labels", values: bind(\.labels))
                    .accessibilityHint(Text("Comma-separated labels"))
                Toggle("Show Axes", isOn: bindFlag(\.showAxes))
            }

        case .shape:
            Section("Shape") {
                Picker("Shape Kind", selection: bindEnum(\.shapeKind, default: .roundedRectangle)) {
                    ForEach(WidgetShapeKind.allCases, id: \.self) { kind in
                        Text(shapeKindTitle(kind)).tag(kind)
                    }
                }
                InspectorNumberField(title: "Corner Radius", value: bind(\.cornerRadius), placeholder: "8")
            }

        case .button:
            Section("Button") {
                templateField("Title", keyPath: \.label, prompt: "Refresh")
                templateField("Fallback Text", keyPath: \.text, prompt: "Action")
                symbolNameField("SF Symbol")
            }

        case .toggle:
            Section("Toggle") {
                templateField("Label", keyPath: \.label, prompt: "Enabled")
                TextField("State Key", text: bindOptionalText(\.stateKey), prompt: Text("enabled"))
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                symbolNameField("SF Symbol")
                Toggle("Default On", isOn: defaultOnBinding)
            }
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
    }

    private var alignmentPicker: some View {
        Picker("Alignment", selection: bindEnum(\.alignment, default: .center)) {
            ForEach(WidgetAlignment.allCases, id: \.self) { alignment in
                Text(alignment.rawValue.capitalized).tag(alignment)
            }
        }
    }

    // MARK: Field helpers

    private enum TemplateInputStyle {
        case text
        case code
        case url
    }

    private func templateField(
        _ title: String,
        keyPath: WritableKeyPath<WidgetNode, String?>,
        prompt: String = "",
        inputStyle: TemplateInputStyle = .text,
        accessibilityHint: String? = nil
    ) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            templateTextField(
                title,
                keyPath: keyPath,
                prompt: prompt,
                inputStyle: inputStyle,
                accessibilityHint: accessibilityHint
            )
            TemplateTokenMenu(sampleJSON: sampleJSON) { token in
                appendToken(token, to: keyPath)
            }
            .accessibilityLabel(Text("Insert template token into \(title)"))
        }
    }

    private func templateTextField(
        _ title: String,
        keyPath: WritableKeyPath<WidgetNode, String?>,
        prompt: String,
        inputStyle: TemplateInputStyle,
        accessibilityHint: String?
    ) -> some View {
        TextField(title, text: bindOptionalText(keyPath), prompt: Text(prompt))
            .autocorrectionDisabled()
            #if os(iOS)
            .textInputAutocapitalization(
                inputStyle == .text ? TextInputAutocapitalization.sentences : TextInputAutocapitalization.never
            )
            .keyboardType(inputStyle == .url ? .URL : .default)
            #endif
            .accessibilityHint(accessibilityHint.map(Text.init) ?? Text(""))
    }

    private func symbolNameField(_ title: String) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
        let currentSymbol = node.systemName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return layout {
            TextField(title, text: bindOptionalText(\.systemName), prompt: Text("star.fill"))
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif
            symbolBrowseButton(title: title, currentSymbol: currentSymbol)
        }
    }

    @ViewBuilder
    private func symbolBrowseButton(title: String, currentSymbol: String) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            Button("Browse Symbols", systemImage: "square.grid.2x2") {
                showingSymbolPicker = true
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(.borderless)
            .accessibilityLabel(Text("Browse SF Symbols for \(title)"))
            .accessibilityValue(Text(currentSymbol.isEmpty ? "None selected" : currentSymbol))
        } else {
            Button("Browse Symbols", systemImage: "square.grid.2x2") {
                showingSymbolPicker = true
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .accessibilityLabel(Text("Browse SF Symbols for \(title)"))
            .accessibilityValue(Text(currentSymbol.isEmpty ? "None selected" : currentSymbol))
        }
    }

    // MARK: Node bindings

    private func bind<T: Equatable>(_ keyPath: WritableKeyPath<WidgetNode, T>) -> Binding<T> {
        Binding(
            get: { node[keyPath: keyPath] },
            set: { newValue in
                guard node[keyPath: keyPath] != newValue else { return }
                node[keyPath: keyPath] = newValue
                onChange()
            }
        )
    }

    private func bindOptionalText(_ keyPath: WritableKeyPath<WidgetNode, String?>) -> Binding<String> {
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

    private func bindEnum<T: Equatable>(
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

    private func bindFlag(_ keyPath: WritableKeyPath<WidgetNode, Bool?>) -> Binding<Bool> {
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

    private var defaultOnBinding: Binding<Bool> {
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

    private func appendToken(_ token: String, to keyPath: WritableKeyPath<WidgetNode, String?>) {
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

    private func gaugeStyleTitle(_ style: WidgetGaugeStyle) -> String {
        switch style {
        case .linear: "Linear"
        case .circular: "Circular"
        case .circularCapacity: "Circular Capacity"
        }
    }

    private func liveDateStyleTitle(_ style: WidgetLiveDateStyle) -> String {
        switch style {
        case .timer: "Timer"
        case .relative: "Relative"
        case .offset: "Offset"
        case .time: "Time"
        case .date: "Date"
        }
    }

    private func shapeKindTitle(_ kind: WidgetShapeKind) -> String {
        switch kind {
        case .circle: "Circle"
        case .capsule: "Capsule"
        case .roundedRectangle: "Rounded Rectangle"
        case .rectangle: "Rectangle"
        }
    }
}
