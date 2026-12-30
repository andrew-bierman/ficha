import SwiftUI
import FichaCore

/// Hex-backed `ColorPicker` used by the builder inspectors. Writes canonical `#RRGGBB` strings and
/// ignores echoes of the value it just derived so the user's hex formatting is never rewritten.
struct InspectorHexColorPicker: View {
    let title: String
    @Binding var hex: String?
    var fallback: String = "#000000"
    var onClear: (() -> Void)? = nil

    private var colorBinding: Binding<Color> {
        Binding(
            get: { Color(hex: hex ?? fallback) ?? .black },
            set: { newValue in
                let newHex = newValue.toHexString()
                guard hex != newHex else { return }
                hex = newHex
            }
        )
    }

    var body: some View {
        if let onClear {
            HStack(spacing: 8) {
                ColorPicker(title, selection: colorBinding, supportsOpacity: false)
                Button("Reset", systemImage: "arrow.counterclockwise", action: onClear)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel(Text("Reset \(title.lowercased()) color"))
            }
        } else {
            ColorPicker(title, selection: colorBinding, supportsOpacity: false)
        }
    }
}

/// Optional numeric text field that keeps the user's intermediate typing ("1.", "-") intact while
/// committing only finite parsed values.
struct InspectorNumberField: View {
    let title: String
    @Binding var value: Double?
    var placeholder: String = ""
    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(title, text: $text, prompt: Text(placeholder))
            .focused($isFocused)
            .autocorrectionDisabled()
            #if os(iOS)
            .keyboardType(.numbersAndPunctuation)
            #endif
            .onAppear { text = Self.format(value) }
            .onChange(of: value) { _, newValue in
                if !isFocused { text = Self.format(newValue) }
            }
            .onChange(of: text) { _, newText in
                let trimmed = newText.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    if value != nil { value = nil }
                } else if let parsed = Double(trimmed), parsed.isFinite {
                    if value != parsed { value = parsed }
                }
            }
    }

    static func format(_ value: Double?) -> String {
        guard let value else { return "" }
        if value == value.rounded(), value >= Double(Int.min), value <= Double(Int.max) {
            return String(Int(value))
        }
        return String(value)
    }
}

/// Optional integer text field used for grid columns and line limits.
struct InspectorIntField: View {
    let title: String
    @Binding var value: Int?
    var placeholder: String = ""
    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(title, text: $text, prompt: Text(placeholder))
            .focused($isFocused)
            .autocorrectionDisabled()
            #if os(iOS)
            .keyboardType(.numberPad)
            #endif
            .onAppear { text = value.map { String($0) } ?? "" }
            .onChange(of: value) { _, newValue in
                if !isFocused { text = newValue.map { String($0) } ?? "" }
            }
            .onChange(of: text) { _, newText in
                let trimmed = newText.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    if value != nil { value = nil }
                } else if let parsed = Int(trimmed) {
                    if value != parsed { value = parsed }
                }
            }
    }
}

/// Comma-separated numeric series editor for sparkline/chart `values`.
struct InspectorSeriesField: View {
    let title: String
    @Binding var values: [Double]?
    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(title, text: $text, prompt: Text("0.2, 0.5, 0.4, 0.8"))
            .focused($isFocused)
            .autocorrectionDisabled()
            #if os(iOS)
            .keyboardType(.numbersAndPunctuation)
            #endif
            .onAppear { text = Self.format(values) }
            .onChange(of: values) { _, newValue in
                if !isFocused { text = Self.format(newValue) }
            }
            .onChange(of: text) { _, newText in
                let trimmed = newText.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    if values != nil { values = nil }
                    return
                }
                var parsed: [Double] = []
                for part in trimmed.split(separator: ",") {
                    let token = part.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard let number = Double(token), number.isFinite else { return }
                    parsed.append(number)
                }
                guard !parsed.isEmpty else { return }
                if values != parsed { values = parsed }
            }
    }

    static func format(_ values: [Double]?) -> String {
        guard let values, !values.isEmpty else { return "" }
        return values.map { InspectorNumberField.format($0) }.joined(separator: ", ")
    }
}

/// Comma-separated string list editor for chart `labels`.
struct InspectorStringListField: View {
    let title: String
    @Binding var values: [String]?
    var placeholder: String = "Mon, Tue, Wed"
    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(title, text: $text, prompt: Text(placeholder))
            .focused($isFocused)
            .autocorrectionDisabled()
            .onAppear { text = (values ?? []).joined(separator: ", ") }
            .onChange(of: values) { _, newValue in
                if !isFocused { text = (newValue ?? []).joined(separator: ", ") }
            }
            .onChange(of: text) { _, newText in
                let trimmed = newText.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    if values != nil { values = nil }
                    return
                }
                var parsed: [String] = []
                for part in trimmed.split(separator: ",") {
                    let token = part.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !token.isEmpty { parsed.append(token) }
                }
                let newValue: [String]? = parsed.isEmpty ? nil : parsed
                if values != newValue { values = newValue }
            }
    }
}
