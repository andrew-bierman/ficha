import SwiftUI
import FichaCore

/// Sheet-ready, context-aware inspector for the selected `WidgetNode`: type-specific content
/// controls (template tokens, SF Symbols, gauge/chart/liveDate/action fields) plus shared modifiers.
struct NodeInspectorView: View {
    @Binding var node: WidgetNode
    var accentHex: String = "#38BDF8"
    var sampleJSON: String? = nil
    var onChange: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @State private var showingSymbolPicker = false

    private let textStyleNames = [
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
                    TextField("url", text: bindOptionalText(\.url), prompt: Text("myapp://detail"))
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        #endif
                }

                textStyleSection
                appearanceSection
                borderFrameSection
            }
            .formStyle(.grouped)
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
                templateField("Target Date", keyPath: \.targetDate, prompt: "2026-12-31T00:00:00Z")
                Text("Accepts ISO-8601, yyyy-MM-dd, epoch seconds, or a {{token}}.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

        case .symbol:
            Section("Symbol") {
                symbolNameField("SF Symbol")
                templateField("Label", keyPath: \.label, prompt: "Accessibility label")
            }

        case .image:
            Section("Image") {
                templateField("Image URL", keyPath: \.imageURL, prompt: "https://example.com/image.png")
                symbolNameField("Placeholder Symbol")
                Picker("Content Mode", selection: bindEnum(\.contentMode, default: .fit)) {
                    ForEach(WidgetImageContentMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue.capitalized).tag(mode)
                    }
                }
                templateField("Label", keyPath: \.label, prompt: "Accessibility label")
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
                templateField("Value Template", keyPath: \.valueTemplate, prompt: "{{state.level}}")
                InspectorNumberField(title: "Min Value", value: bind(\.minValue), placeholder: "0")
                InspectorNumberField(title: "Max Value", value: bind(\.maxValue), placeholder: "1")
                templateField("Label", keyPath: \.label, prompt: "Progress")
            }

        case .sparkline:
            Section("Sparkline") {
                TextField("Values Key", text: bindOptionalText(\.valuesKey), prompt: Text("metrics.steps"))
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                InspectorSeriesField(title: "Values", values: bind(\.values))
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
                TextField("Labels Key", text: bindOptionalText(\.labelsKey), prompt: Text("metrics.days"))
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                InspectorSeriesField(title: "Values", values: bind(\.values))
                InspectorStringListField(title: "Labels", values: bind(\.labels))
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

    private var alignmentPicker: some View {
        Picker("Alignment", selection: bindEnum(\.alignment, default: .center)) {
            ForEach(WidgetAlignment.allCases, id: \.self) { alignment in
                Text(alignment.rawValue.capitalized).tag(alignment)
            }
        }
    }

    private var actionSection: some View {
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

    // MARK: Modifiers

    private var textStyleSection: some View {
        Section("Text Style") {
            Picker("Font", selection: fontKindBinding) {
                ForEach(FontKind.allCases) { kind in
                    Text(kind.title).tag(kind)
                }
            }
            if fontKind == .size {
                InspectorNumberField(title: "Font Size", value: fontSizeBinding, placeholder: "16")
            } else if fontKind == .style {
                Picker("Text Style", selection: fontStyleBinding) {
                    ForEach(textStyleNames, id: \.self) { name in
                        Text(textStyleTitle(name)).tag(name)
                    }
                }
            }
            Picker("Weight", selection: weightBinding) {
                Text("Default").tag(WidgetFontWeight?.none)
                ForEach(WidgetFontWeight.allCases, id: \.self) { weight in
                    Text(weight.rawValue.capitalized).tag(Optional(weight))
                }
            }
            Picker("Design", selection: designBinding) {
                Text("Default").tag(WidgetFontDesign?.none)
                ForEach(WidgetFontDesign.allCases, id: \.self) { design in
                    Text(design.rawValue.capitalized).tag(Optional(design))
                }
            }
            Toggle("Monospaced Digits", isOn: monospacedDigitBinding)
        }
    }

    private var appearanceSection: some View {
        Section("Appearance") {
            InspectorHexColorPicker(
                title: "Foreground",
                hex: modHex(\.foregroundHex, fallback: accentHex),
                fallback: accentHex
            )
            InspectorHexColorPicker(
                title: "Background",
                hex: modHex(\.background, fallback: "#1E293B"),
                fallback: "#1E293B"
            )
            InspectorNumberField(title: "Opacity", value: modOptional(\.opacity), placeholder: "1")
            InspectorNumberField(title: "Corner Radius", value: modOptional(\.cornerRadius), placeholder: "0")
            InspectorNumberField(title: "Padding", value: modOptional(\.padding), placeholder: "0")
            Toggle("Widget Accentable", isOn: accentableBinding)
        }
    }

    private var borderFrameSection: some View {
        Section("Border & Frame") {
            Toggle("Border", isOn: borderEnabledBinding)
            if node.modifiers?.border != nil {
                InspectorHexColorPicker(title: "Border Color", hex: borderHexBinding, fallback: "#FFFFFF")
                InspectorNumberField(title: "Border Width", value: borderNumber(\.width), placeholder: "1")
                InspectorNumberField(title: "Border Radius", value: borderNumber(\.cornerRadius), placeholder: "8")
            }
            InspectorNumberField(title: "Width", value: frameNumber(\.width), placeholder: "Auto")
            InspectorNumberField(title: "Height", value: frameNumber(\.height), placeholder: "Auto")
            TextField("Max Width", text: frameText(\.maxWidth), prompt: Text("infinity"))
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif
            TextField("Max Height", text: frameText(\.maxHeight), prompt: Text("infinity"))
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif
        }
    }

    // MARK: Field helpers

    private func templateField(
        _ title: String,
        keyPath: WritableKeyPath<WidgetNode, String?>,
        prompt: String = ""
    ) -> some View {
        HStack(spacing: 8) {
            TextField(title, text: bindOptionalText(keyPath), prompt: Text(prompt))
                .autocorrectionDisabled()
            TemplateTokenMenu(sampleJSON: sampleJSON) { token in
                appendToken(token, to: keyPath)
            }
        }
    }

    private func symbolNameField(_ title: String) -> some View {
        HStack(spacing: 8) {
            TextField(title, text: bindOptionalText(\.systemName), prompt: Text("star.fill"))
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif
            Button("Browse Symbols", systemImage: "square.grid.2x2") {
                showingSymbolPicker = true
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .accessibilityLabel(Text("Browse SF Symbols"))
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

    // MARK: Modifier bindings

    private func updateModifiers(_ transform: (inout WidgetNodeModifiers) -> Void) {
        let old = node.modifiers
        var modifiers = old ?? WidgetNodeModifiers()
        transform(&modifiers)
        guard modifiers != old else { return }
        node.modifiers = modifiers == WidgetNodeModifiers() ? nil : modifiers
        onChange()
    }

    private func modOptional<T: Equatable>(
        _ keyPath: WritableKeyPath<WidgetNodeModifiers, T?>
    ) -> Binding<T?> {
        Binding(
            get: { node.modifiers?[keyPath: keyPath] },
            set: { newValue in
                updateModifiers { modifiers in
                    modifiers[keyPath: keyPath] = newValue
                }
            }
        )
    }

    private func modHex(
        _ keyPath: WritableKeyPath<WidgetNodeModifiers, String?>,
        fallback: String
    ) -> Binding<String?> {
        Binding(
            get: { node.modifiers?[keyPath: keyPath] ?? fallback },
            set: { newValue in
                guard let newValue else { return }
                updateModifiers { modifiers in
                    modifiers[keyPath: keyPath] = newValue
                }
            }
        )
    }

    private var accentableBinding: Binding<Bool> {
        Binding(
            get: { node.modifiers?.accentable ?? false },
            set: { isOn in
                updateModifiers { modifiers in
                    modifiers.accentable = isOn ? true : nil
                }
            }
        )
    }

    private var monospacedDigitBinding: Binding<Bool> {
        Binding(
            get: { node.modifiers?.monospacedDigit ?? false },
            set: { isOn in
                updateModifiers { modifiers in
                    modifiers.monospacedDigit = isOn ? true : nil
                }
            }
        )
    }

    private var borderEnabledBinding: Binding<Bool> {
        Binding(
            get: { node.modifiers?.border != nil },
            set: { isOn in
                updateModifiers { modifiers in
                    if isOn {
                        if modifiers.border == nil {
                            modifiers.border = WidgetBorder(hex: "#FFFFFF", width: 1, cornerRadius: 8)
                        }
                    } else {
                        modifiers.border = nil
                    }
                }
            }
        )
    }

    private var borderHexBinding: Binding<String?> {
        Binding(
            get: { node.modifiers?.border?.hex ?? "#FFFFFF" },
            set: { newValue in
                guard let newValue else { return }
                updateModifiers { modifiers in
                    var border = modifiers.border ?? WidgetBorder(hex: newValue, width: 1, cornerRadius: 8)
                    border.hex = newValue
                    modifiers.border = border
                }
            }
        )
    }

    private func borderNumber(_ keyPath: WritableKeyPath<WidgetBorder, Double?>) -> Binding<Double?> {
        Binding(
            get: { node.modifiers?.border?[keyPath: keyPath] },
            set: { newValue in
                updateModifiers { modifiers in
                    var border = modifiers.border ?? WidgetBorder(hex: "#FFFFFF", width: newValue, cornerRadius: newValue)
                    border[keyPath: keyPath] = newValue
                    modifiers.border = border
                }
            }
        )
    }

    private func frameNumber(_ keyPath: WritableKeyPath<WidgetFrame, Double?>) -> Binding<Double?> {
        Binding(
            get: { node.modifiers?.frame?[keyPath: keyPath] },
            set: { newValue in
                updateModifiers { modifiers in
                    var frame = modifiers.frame ?? WidgetFrame()
                    frame[keyPath: keyPath] = newValue
                    let isEmpty = frame.width == nil && frame.height == nil
                        && frame.maxWidth == nil && frame.maxHeight == nil
                    modifiers.frame = isEmpty ? nil : frame
                }
            }
        )
    }

    private func frameText(_ keyPath: WritableKeyPath<WidgetFrame, String?>) -> Binding<String> {
        Binding(
            get: { node.modifiers?.frame?[keyPath: keyPath] ?? "" },
            set: { raw in
                let newValue: String? = raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : raw
                updateModifiers { modifiers in
                    var frame = modifiers.frame ?? WidgetFrame()
                    frame[keyPath: keyPath] = newValue
                    let isEmpty = frame.width == nil && frame.height == nil
                        && frame.maxWidth == nil && frame.maxHeight == nil
                    modifiers.frame = isEmpty ? nil : frame
                }
            }
        )
    }

    // MARK: Font bindings

    private enum FontKind: String, CaseIterable, Identifiable {
        case systemDefault
        case size
        case style

        var id: String { rawValue }

        var title: String {
            switch self {
            case .systemDefault: "System"
            case .size: "Point Size"
            case .style: "Text Style"
            }
        }
    }

    private var fontKind: FontKind {
        switch node.modifiers?.font {
        case .size?: .size
        case .style?: .style
        case nil: .systemDefault
        }
    }

    private var fontKindBinding: Binding<FontKind> {
        Binding(
            get: { fontKind },
            set: { kind in
                updateModifiers { modifiers in
                    switch kind {
                    case .systemDefault:
                        modifiers.font = nil
                    case .size:
                        if case .size? = modifiers.font { return }
                        modifiers.font = .size(16)
                    case .style:
                        if case .style? = modifiers.font { return }
                        modifiers.font = .style("body")
                    }
                }
            }
        )
    }

    private var fontSizeBinding: Binding<Double?> {
        Binding(
            get: {
                if case .size(let value)? = node.modifiers?.font { return value }
                return nil
            },
            set: { newValue in
                guard let newValue, newValue.isFinite else { return }
                updateModifiers { modifiers in
                    modifiers.font = .size(newValue)
                }
            }
        )
    }

    private var fontStyleBinding: Binding<String> {
        Binding(
            get: {
                if case .style(let name)? = node.modifiers?.font { return name }
                return "body"
            },
            set: { name in
                updateModifiers { modifiers in
                    modifiers.font = .style(name)
                }
            }
        )
    }

    private var weightBinding: Binding<WidgetFontWeight?> {
        Binding(
            get: { node.modifiers?.weight },
            set: { newValue in
                updateModifiers { modifiers in
                    modifiers.weight = newValue
                }
            }
        )
    }

    private var designBinding: Binding<WidgetFontDesign?> {
        Binding(
            get: { node.modifiers?.design },
            set: { newValue in
                updateModifiers { modifiers in
                    modifiers.design = newValue
                }
            }
        )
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

    private func actionKindTitle(_ kind: WidgetActionKind) -> String {
        switch kind {
        case .refresh: "Refresh"
        case .toggleState: "Toggle State"
        case .incrementState: "Increment State"
        case .setState: "Set State"
        case .webhook: "Webhook"
        }
    }

    private func textStyleTitle(_ name: String) -> String {
        switch name {
        case "largeTitle": "Large Title"
        case "title": "Title"
        case "title2": "Title 2"
        case "title3": "Title 3"
        case "headline": "Headline"
        case "subheadline": "Subheadline"
        case "callout": "Callout"
        case "body": "Body"
        case "footnote": "Footnote"
        case "caption": "Caption"
        case "caption2": "Caption 2"
        default: name
        }
    }
}
