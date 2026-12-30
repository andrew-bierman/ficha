import SwiftUI
import FichaCore

enum GalleryPreviewAppearance: String, CaseIterable, Identifiable {
    case dark
    case light
    case standBy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dark: "Dark"
        case .light: "Light"
        case .standBy: "StandBy"
        }
    }

    var colorScheme: ColorScheme {
        switch self {
        case .dark, .standBy: .dark
        case .light: .light
        }
    }
}

/// Multi-family Widgetsmith-style preview sheet rendering every supported size of a preset
/// with live appearance (Dark/Light/StandBy), live theme switching, and cached sizing audit status.
struct PresetAllSizesPreviewSheet: View {
    let entry: PresetCatalogEntry
    let sharedStateValues: [String: Any]
    let onUse: (WidgetDocument) -> Void
    let onCustomize: (WidgetDocument) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var appearance: GalleryPreviewAppearance = .dark
    @State private var previewTheme: WidgetTheme?
    @State private var cachedAuditCount: Int

    private var preset: WidgetDocument { entry.document }
    private var families: [WidgetFamilyKind] { FichaTimelinePlanner.supportedFamilies(for: preset) }

    init(
        entry: PresetCatalogEntry,
        sharedStateValues: [String: Any],
        onUse: @escaping (WidgetDocument) -> Void,
        onCustomize: @escaping (WidgetDocument) -> Void
    ) {
        self.entry = entry
        self.sharedStateValues = sharedStateValues
        self.onUse = onUse
        self.onCustomize = onCustomize
        self._cachedAuditCount = State(initialValue: FichaLayoutAuditor().audit(entry.document).count)
    }

    private var effectiveDocument: WidgetDocument {
        Self.themedDocument(preset, theme: previewTheme)
    }

    private static func themedDocument(_ preset: WidgetDocument, theme: WidgetTheme?) -> WidgetDocument {
        guard let theme else { return preset }
        var themed = preset
        themed.theme = theme
        return themed
    }

    var body: some View {
        let document = effectiveDocument
        let sampleData = mergedGallerySampleData(for: preset, stateValues: sharedStateValues)
        let supportedFamilies = families
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if !entry.subtitle.isEmpty {
                        Text(entry.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 10) {
                        Picker("Appearance", selection: $appearance) {
                            ForEach(GalleryPreviewAppearance.allCases) { mode in
                                Text(mode.title).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                        .accessibilityLabel(Text("Preview appearance"))

                        Menu {
                            Button("Original Style", systemImage: previewTheme == nil ? "checkmark.circle.fill" : "arrow.uturn.backward") {
                                previewTheme = nil
                            }
                            Divider()
                            ForEach(FichaThemes.all) { theme in
                                Button(theme.name, systemImage: previewTheme?.id == theme.id ? "checkmark.circle.fill" : "paintpalette") {
                                    previewTheme = theme
                                }
                            }
                        } label: {
                            Label(previewTheme?.name ?? "Theme", systemImage: "paintpalette")
                        }
                        .buttonStyle(.bordered)
                    }

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) {
                            auditStatusLabel(findingsCount: cachedAuditCount, familyCount: supportedFamilies.count)
                            Spacer(minLength: 0)
                            actionButtons(document: document)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            auditStatusLabel(findingsCount: cachedAuditCount, familyCount: supportedFamilies.count)
                            actionButtons(document: document)
                        }
                    }

                    ForEach(supportedFamilies) { family in
                        let size = family.previewSize
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(family.displayName)
                                    .font(.headline)
                                Spacer(minLength: 0)
                                Text("\(Int(size.width)) × \(Int(size.height)) pt")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }

                            WidgetPreviewFrame(
                                document: document,
                                family: family,
                                data: sampleData,
                                maxWidth: family == .extraLarge ? 560 : 364,
                                colorScheme: appearance.colorScheme
                            )
                            .padding(14)
                            .frame(maxWidth: .infinity)
                            .background {
                                previewCanvasBackdrop
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(preset.name)
            .duoDisableVerticalToolbar()
            .onChange(of: previewTheme) { _, updatedTheme in
                cachedAuditCount = FichaLayoutAuditor().audit(Self.themedDocument(preset, theme: updatedTheme)).count
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        dismiss()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func auditStatusLabel(findingsCount: Int, familyCount: Int) -> some View {
        if findingsCount == 0 {
            Label("All \(familyCount) sizes pass sizing audit", systemImage: "checkmark.shield.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.green)
        } else {
            Label("\(findingsCount) sizing audit notes", systemImage: "exclamationmark.triangle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.orange)
        }
    }

    private func actionButtons(document: WidgetDocument) -> some View {
        HStack(spacing: 8) {
            Button("Use Preset", systemImage: "plus.square.on.square") {
                onUse(document)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)

            Button("Customize", systemImage: "slider.horizontal.3") {
                onCustomize(document)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    @ViewBuilder
    private var previewCanvasBackdrop: some View {
        switch appearance {
        case .dark:
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.14, blue: 0.30),
                    Color(red: 0.22, green: 0.13, blue: 0.34),
                    Color(red: 0.07, green: 0.22, blue: 0.28)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .light:
            LinearGradient(
                colors: [
                    Color(red: 0.84, green: 0.90, blue: 0.98),
                    Color(red: 0.92, green: 0.88, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .standBy:
            LinearGradient(
                colors: [
                    Color(red: 0.01, green: 0.01, blue: 0.02),
                    Color(red: 0.09, green: 0.02, blue: 0.03),
                    Color(red: 0.01, green: 0.01, blue: 0.02)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

func mergedGallerySampleData(for preset: WidgetDocument, stateValues: [String: Any]) -> [String: Any] {
    var data = FichaTimelinePlanner.sampleData(for: preset)
    if !stateValues.isEmpty {
        var mergedState = (data["state"] as? [String: Any]) ?? [:]
        for (key, value) in stateValues {
            mergedState[key] = value
        }
        data["state"] = mergedState
    }
    return data
}
