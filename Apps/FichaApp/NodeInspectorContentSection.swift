import SwiftUI
import FichaCore

/// Type-specific content controls and template/symbol field helpers extracted from `NodeInspectorView`,
/// adding live HTTPS image URL validation and interactive state-key hygiene hints.
extension NodeInspectorView {
    @ViewBuilder
    var contentSection: some View {
        switch node.type {
        case .vstack, .hstack, .zstack:
            Section("Stack") {
                InspectorNumberField(title: "Spacing", value: bind(\.spacing), placeholder: "8")
                alignmentPicker
            }

        case .grid:
            Section("Grid") {
                InspectorIntField(title: "Columns", value: bind(\.columns), placeholder: "2")
                if let columns = node.columns, columns > 4 {
                    Label("WidgetKit layouts work best with 4 or fewer grid columns.", systemImage: "info.circle")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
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
                if let rawImageURL = node.imageURL?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !rawImageURL.isEmpty,
                   !rawImageURL.contains("{{") {
                    if FichaURLPolicy.remoteURL(from: rawImageURL) != nil {
                        Label("Valid public HTTPS image URL", systemImage: "checkmark.shield.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    } else {
                        Label("Remote images must use public https:// (local/private hosts blocked).", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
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
                if let rawStateKey = node.stateKey, !rawStateKey.isEmpty,
                   FichaStateStore.sanitizedKey(rawStateKey) == nil {
                    Label("Use letters, digits, underscores, dots, or hyphens.", systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
                symbolNameField("SF Symbol")
                Toggle("Default On", isOn: defaultOnBinding)
            }
        }
    }

    // MARK: Field helpers

    private var alignmentPicker: some View {
        Picker("Alignment", selection: bindEnum(\.alignment, default: .center)) {
            ForEach(WidgetAlignment.allCases, id: \.self) { alignment in
                Text(alignment.rawValue.capitalized).tag(alignment)
            }
        }
    }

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

    private func liveDateStyleTitle(_ style: WidgetLiveDateStyle) -> String {
        switch style {
        case .timer: "Timer"
        case .relative: "Relative"
        case .offset: "Offset"
        case .time: "Time"
        case .date: "Date"
        }
    }

    private func gaugeStyleTitle(_ style: WidgetGaugeStyle) -> String {
        switch style {
        case .linear: "Linear"
        case .circular: "Circular"
        case .circularCapacity: "Circular Capacity"
        case .linearCapacity: "Linear Capacity"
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
