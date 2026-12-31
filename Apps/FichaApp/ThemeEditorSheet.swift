import Foundation
import SwiftUI
import FichaCore

/// Live visual editor for creating or customizing a `WidgetTheme` with real-time `FichaDocumentView`
/// preview, WCAG 2.1 contrast auditing, and `FichaValidator` validation.
struct ThemeEditorSheet: View {
    let onSave: (WidgetTheme) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: WidgetTheme

    init(theme: WidgetTheme, onSave: @escaping (WidgetTheme) -> Void) {
        self._draft = State(initialValue: theme)
        self.onSave = onSave
    }

    private var previewDocument: WidgetDocument {
        var doc = FichaPresets.minimalClock
        doc.theme = draft
        return doc
    }

    private var validationErrors: [FichaValidationError] {
        FichaValidator().validateTheme(draft)
    }

    private var accentHexBinding: Binding<String?> {
        Binding(
            get: { draft.accentHex },
            set: { newValue in
                guard let newValue else { return }
                draft.accentHex = newValue
            }
        )
    }

    private var backgroundTypeBinding: Binding<WidgetBackground.Kind> {
        Binding(
            get: { draft.background.type },
            set: { newType in
                var bg = draft.background
                bg.type = newType
                switch newType {
                case .solid:
                    if bg.hex == nil { bg.hex = bg.startHex ?? "#0F172A" }
                case .gradient:
                    if bg.startHex == nil { bg.startHex = bg.hex ?? "#0F172A" }
                    if bg.endHex == nil { bg.endHex = "#1E293B" }
                    if bg.direction == nil { bg.direction = .topLeadingToBottomTrailing }
                case .system, .liquidGlass:
                    break
                }
                draft.background = bg
            }
        )
    }

    private func backgroundHexBinding(
        _ keyPath: WritableKeyPath<WidgetBackground, String?>,
        fallback: String
    ) -> Binding<String?> {
        Binding(
            get: { draft.background[keyPath: keyPath] ?? fallback },
            set: { newValue in
                guard let newValue else { return }
                draft.background[keyPath: keyPath] = newValue
            }
        )
    }

    private var gradientDirectionBinding: Binding<WidgetGradientDirection> {
        Binding(
            get: { draft.background.direction ?? .topLeadingToBottomTrailing },
            set: { draft.background.direction = $0 }
        )
    }

    var body: some View {
        let contrast = FichaThemeContrastAuditor.audit(draft)
        let errors = validationErrors
        NavigationStack {
            Form {
                Section("Live Preview") {
                    HStack {
                        Spacer(minLength: 0)
                        FichaDocumentView(
                            document: previewDocument,
                            family: .small,
                            data: [:],
                            now: FichaScreenshotConfig.fixedReferenceDate
                        )
                        .frame(width: 170, height: 170)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: .black.opacity(0.24), radius: 10, y: 4)
                        .padding(14)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.18, green: 0.35, blue: 0.72),
                                    Color(red: 0.52, green: 0.30, blue: 0.70),
                                    Color(red: 0.13, green: 0.54, blue: 0.62)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                        )
                        Spacer(minLength: 0)
                    }
                    .listRowBackground(Color.clear)

                    LabeledContent("Foreground Contrast") {
                        contrastLabel(grade: contrast.foregroundGrade, ratio: contrast.minimumForegroundContrast)
                    }
                    if draft.background.type == .solid || draft.background.type == .gradient {
                        LabeledContent("Accent Contrast") {
                            contrastLabel(grade: contrast.accentGrade, ratio: contrast.minimumAccentContrast)
                        }
                    }
                }

                Section("Identity") {
                    TextField("Theme Name", text: $draft.name)
                }

                Section("Background") {
                    Picker("Style", selection: backgroundTypeBinding) {
                        Text("Liquid Glass").tag(WidgetBackground.Kind.liquidGlass)
                        Text("Solid").tag(WidgetBackground.Kind.solid)
                        Text("Gradient").tag(WidgetBackground.Kind.gradient)
                        Text("System").tag(WidgetBackground.Kind.system)
                    }
                    switch draft.background.type {
                    case .solid:
                        InspectorHexColorPicker(
                            title: "Background Color",
                            hex: backgroundHexBinding(\.hex, fallback: "#0F172A"),
                            fallback: "#0F172A"
                        )
                    case .gradient:
                        InspectorHexColorPicker(
                            title: "Start Color",
                            hex: backgroundHexBinding(\.startHex, fallback: "#0F172A"),
                            fallback: "#0F172A"
                        )
                        InspectorHexColorPicker(
                            title: "End Color",
                            hex: backgroundHexBinding(\.endHex, fallback: "#1E293B"),
                            fallback: "#1E293B"
                        )
                        Picker("Direction", selection: gradientDirectionBinding) {
                            Text("Top to Bottom").tag(WidgetGradientDirection.topToBottom)
                            Text("Leading to Trailing").tag(WidgetGradientDirection.leadingToTrailing)
                            Text("Diagonal").tag(WidgetGradientDirection.topLeadingToBottomTrailing)
                        }
                    case .liquidGlass:
                        Text("Native iOS 26 / macOS 26 Liquid Glass with frosted fallback on earlier OS releases.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    case .system:
                        Text("Uses the system widget backdrop.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Colors") {
                    InspectorHexColorPicker(
                        title: "Accent Color",
                        hex: accentHexBinding,
                        fallback: draft.accentHex
                    )
                    InspectorHexColorPicker(
                        title: "Foreground Color",
                        hex: $draft.foregroundHex,
                        fallback: "#F8FAFC",
                        onClear: draft.foregroundHex == nil ? nil : { draft.foregroundHex = nil }
                    )
                }

                Section("Typography & Shape") {
                    Picker("Font Design", selection: $draft.fontDesign) {
                        Text("Auto").tag(WidgetFontDesign?.none)
                        ForEach(WidgetFontDesign.allCases, id: \.self) { design in
                            Text(design.rawValue.capitalized).tag(WidgetFontDesign?.some(design))
                        }
                    }
                    Picker("Font Weight", selection: $draft.fontWeight) {
                        Text("Auto").tag(WidgetFontWeight?.none)
                        ForEach(WidgetFontWeight.allCases, id: \.self) { weight in
                            Text(weight.rawValue.capitalized).tag(WidgetFontWeight?.some(weight))
                        }
                    }
                    InspectorNumberField(title: "Corner Radius", value: $draft.cornerRadius, placeholder: "18")
                }

                if let firstError = errors.first {
                    Section {
                        Label(firstError.localizedDescription, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Edit Theme")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .duoDisableVerticalToolbar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        onSave(draft)
                        dismiss()
                    }
                    .disabled(!errors.isEmpty)
                    .keyboardShortcut(.defaultAction)
                }
            }
        }
    }

    @ViewBuilder
    private func contrastLabel(grade: FichaContrastGrade, ratio: Double?) -> some View {
        let ratioText = ratio.map { String(format: "%.1f:1", $0) }
        Group {
        switch grade {
        case .aaa:
            Label(ratioText.map { "WCAG AAA · \($0)" } ?? "WCAG AAA", systemImage: "checkmark.seal.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.green)
                .monospacedDigit()
        case .aa:
            Label(ratioText.map { "WCAG AA · \($0)" } ?? "WCAG AA", systemImage: "checkmark.circle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.green)
                .monospacedDigit()
        case .aaLarge:
            Label(ratioText.map { "Large Text · \($0)" } ?? "Large Text", systemImage: "exclamationmark.circle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.orange)
                .monospacedDigit()
        case .low:
            Label(ratioText.map { "Low Contrast · \($0)" } ?? "Low Contrast", systemImage: "exclamationmark.triangle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.red)
                .monospacedDigit()
        case .dynamic:
            Label("Adaptive Surface", systemImage: "sparkles")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        }
        .labelStyle(InlineValueLabelStyle())
    }
}
