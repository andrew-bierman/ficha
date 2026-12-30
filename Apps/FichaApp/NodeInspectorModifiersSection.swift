import SwiftUI
import FichaCore

/// Text style, appearance, and border/frame modifier sections extracted from `NodeInspectorView`.
extension NodeInspectorView {
    var textStyleSection: some View {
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

    var appearanceSection: some View {
        Section("Appearance") {
            InspectorHexColorPicker(
                title: "Foreground",
                hex: modHex(\.foregroundHex, fallback: accentHex),
                fallback: accentHex,
                onClear: node.modifiers?.foregroundHex != nil
                    ? { updateModifiers { $0.foregroundHex = nil } }
                    : nil
            )
            Toggle("Liquid Glass Surface", isOn: liquidGlassSurfaceBinding)
            if node.modifiers?.surface == .liquidGlass {
                Text("Liquid Glass surface overrides solid background and applies default padding & corner radius.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                InspectorHexColorPicker(
                    title: "Background",
                    hex: modHex(\.background, fallback: "#1E293B"),
                    fallback: "#1E293B",
                    onClear: node.modifiers?.background != nil
                        ? { updateModifiers { $0.background = nil } }
                        : nil
                )
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Opacity")
                    Spacer()
                    Text("\(Int(round((node.modifiers?.opacity ?? 1.0) * 100)))%")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Slider(value: opacitySliderBinding, in: 0...1, step: 0.05)
                    .accessibilityLabel(Text("Opacity"))
            }
            InspectorNumberField(title: "Corner Radius", value: modOptional(\.cornerRadius), placeholder: "0")
            InspectorNumberField(title: "Padding", value: modOptional(\.padding), placeholder: "0")
            Toggle("Widget Accentable", isOn: accentableBinding)
            if node.modifiers != nil {
                Button("Reset All Modifiers", systemImage: "arrow.counterclockwise", role: .destructive) {
                    node.modifiers = nil
                    onChange()
                }
            }
        }
    }

    var borderFrameSection: some View {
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
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button("Fill Width") {
                        applyFramePreset(maxWidth: "infinity", maxHeight: node.modifiers?.frame?.maxHeight)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button("Fill Both") {
                        applyFramePreset(maxWidth: "infinity", maxHeight: "infinity")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    if node.modifiers?.frame != nil {
                        Button("Auto Size") {
                            updateModifiers { $0.frame = nil }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
            }
        }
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

    private func applyFramePreset(maxWidth: String?, maxHeight: String?) {
        updateModifiers { modifiers in
            var frame = modifiers.frame ?? WidgetFrame()
            frame.maxWidth = maxWidth
            frame.maxHeight = maxHeight
            let isEmpty = frame.width == nil && frame.height == nil
                && frame.maxWidth == nil && frame.maxHeight == nil
            modifiers.frame = isEmpty ? nil : frame
        }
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

    private var liquidGlassSurfaceBinding: Binding<Bool> {
        Binding(
            get: { node.modifiers?.surface == .liquidGlass },
            set: { isOn in
                updateModifiers { modifiers in
                    if isOn {
                        modifiers.surface = .liquidGlass
                        if (modifiers.padding ?? 0) <= 0 {
                            modifiers.padding = 12
                        }
                        if (modifiers.cornerRadius ?? 0) <= 0 {
                            modifiers.cornerRadius = 16
                        }
                    } else {
                        modifiers.surface = nil
                    }
                }
            }
        )
    }

    private var opacitySliderBinding: Binding<Double> {
        Binding(
            get: { min(max(node.modifiers?.opacity ?? 1.0, 0), 1) },
            set: { newValue in
                let clamped = (min(max(newValue, 0), 1) * 20).rounded() / 20
                updateModifiers { modifiers in
                    modifiers.opacity = clamped >= 1.0 ? nil : clamped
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
