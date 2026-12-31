import Foundation
import SwiftUI
import FichaCore

/// Sheet-ready inspector for document-level settings: identity, schedule, background, accent,
/// deep link, remote/sample data source with Test Fetch, entries path, and Smart Stack relevance.
struct DocumentInspectorView: View {
    @Binding var document: WidgetDocument
    var onChange: () -> Void = {}
    var onSampleJSONChange: (String) -> Void = { _ in }
    var onFetchResult: ([String: Any]) -> Void = { _ in }
    @Environment(\.dynamicTypeSize) var dynamicTypeSize

    @Environment(\.dismiss) var dismiss
    @State var newHeaderKey = ""
    @State var newHeaderValue = ""
    @State var fetchStatus: String?
    @State var lastFetchedSampleJSON: String?
    @State var isFetching = false
    @State var themeStore = FichaThemeStore()

    let baseRefreshOptions = [5, 15, 30, 60, 120, 360, 720, 1440]

    init(
        document: Binding<WidgetDocument>,
        onChange: @escaping () -> Void = {},
        onSampleJSONChange: @escaping (String) -> Void = { _ in },
        onFetchResult: @escaping ([String: Any]) -> Void = { _ in }
    ) {
        self._document = document
        self.onChange = onChange
        self.onSampleJSONChange = onSampleJSONChange
        self.onFetchResult = onFetchResult
    }

    var body: some View {
        let quality = FichaCatalogQualityAnalyzer.analyze(document)
        NavigationStack {
            Form {
                identitySection
                widgetKitReadinessSection(quality: quality)
                themeSection
                backgroundSection
                Section("Accent") {
                    InspectorHexColorPicker(
                        title: "Accent Color",
                        hex: accentBinding,
                        fallback: document.accentHex
                    )
                    .disabled(document.theme != nil)
                    if document.theme == nil,
                       document.background.type == .solid || document.background.type == .gradient {
                        let customContrast = FichaThemeContrastAuditor.audit(
                            WidgetTheme(
                                name: document.name,
                                background: document.background,
                                accentHex: document.accentHex
                            )
                        )
                        LabeledContent("Accent Contrast") {
                            contrastLabel(
                                grade: customContrast.accentGrade,
                                ratio: customContrast.minimumAccentContrast
                            )
                        }
                    }
                }
                Section("Deep Link") {
                    TextField("widgetURL", text: optionalBinding(\.widgetURL), prompt: Text("myapp://widget"))
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        #endif
                }
                dataSourceSection
                timelineSection
            }
            .formStyle(.grouped)
            .navigationTitle("Document Inspector")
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
        }
    }

    // MARK: Sections

    private var identitySection: some View {
        Section("Identity") {
            TextField("Name", text: docBinding(\.name))
            Picker("Primary Family", selection: docBinding(\.family)) {
                ForEach(WidgetFamilyKind.allCases) { family in
                    Text(family.displayName).tag(family)
                }
            }
            Picker("Refresh Interval", selection: docBinding(\.refreshMinutes)) {
                ForEach(refreshOptions, id: \.self) { minutes in
                    Text(refreshLabel(minutes)).tag(minutes)
                }
            }
        }
    }

    private func widgetKitReadinessSection(quality: FichaDocumentQualityScore) -> some View {
        let capabilities: [String] = [
            quality.isLiquidGlass ? "Liquid Glass" : nil,
            quality.isInteractive ? "Interactive" : nil,
            quality.isMultiFamily ? "Multi-Family" : nil
        ].compactMap { $0 }

        return Section("WidgetKit & Sizing") {
            LabeledContent("Supported Sizes") {
                Text(quality.supportedFamilies.map(\.displayName).joined(separator: ", "))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
            }
            LabeledContent("Capabilities") {
                Text(capabilities.isEmpty ? "Standard" : capabilities.joined(separator: " · "))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
            }
            LabeledContent("Health") {
                if quality.isProductionReady {
                    Label("Production Ready", systemImage: "checkmark.shield.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.green)
                        .labelStyle(InlineValueLabelStyle())
                } else {
                    Label(
                        "\(quality.validationErrorCount) schema · \(quality.auditErrorCount) errors · \(quality.auditWarningCount) warnings",
                        systemImage: "exclamationmark.triangle.fill"
                    )
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle((quality.validationErrorCount + quality.auditErrorCount) > 0 ? .red : .orange)
                    .monospacedDigit()
                    .labelStyle(InlineValueLabelStyle())
                }
            }
        }
    }

    private var themeSection: some View {
        Section("Theme") {
            Picker("Preset Theme", selection: themeSelectionBinding) {
                Text("None (Custom)").tag(UUID?.none)
                ForEach(themeStore.allThemes) { theme in
                    Text(theme.name).tag(UUID?.some(theme.id))
                }
            }
            if let activeTheme = document.theme {
                LabeledContent("Surface", value: backgroundKindTitle(activeTheme.background.type))
                LabeledContent("Palette") {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color(hex: activeTheme.accentHex) ?? .accentColor)
                            .frame(width: 14, height: 14)
                            .overlay(Circle().strokeBorder(Color.primary.opacity(0.2), lineWidth: 0.5))
                        if let fg = activeTheme.foregroundHex {
                            Circle()
                                .fill(Color(hex: fg) ?? .primary)
                                .frame(width: 14, height: 14)
                                .overlay(Circle().strokeBorder(Color.primary.opacity(0.2), lineWidth: 0.5))
                        }
                        Text(activeTheme.accentHex)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }
                }
                let themeContrast = FichaThemeContrastAuditor.audit(activeTheme)
                LabeledContent("Readability") {
                    contrastLabel(
                        grade: themeContrast.foregroundGrade,
                        ratio: themeContrast.minimumForegroundContrast
                    )
                }
                if let design = activeTheme.fontDesign {
                    LabeledContent("Font Design", value: design.rawValue.capitalized)
                }
                Button("Save as Custom Theme", systemImage: "square.and.arrow.down") {
                    var custom = activeTheme
                    custom.id = UUID()
                    custom.name = "\(activeTheme.name) Copy"
                    themeStore.upsert(custom)
                    document.theme = custom
                    onChange()
                }
                Button("Clear Theme", systemImage: "xmark.circle", role: .destructive) {
                    document.theme = nil
                    onChange()
                }
            }
        }
    }

    private var backgroundSection: some View {
        Section {
            Picker("Style", selection: backgroundTypeBinding) {
                ForEach(WidgetBackground.Kind.allCases, id: \.self) { kind in
                    Text(backgroundKindTitle(kind)).tag(kind)
                }
            }

            switch document.background.type {
            case .solid:
                InspectorHexColorPicker(
                    title: "Background Color",
                    hex: backgroundHexBinding(\.hex, fallback: "#111827"),
                    fallback: "#111827"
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
                Picker("Direction", selection: backgroundDirectionBinding) {
                    ForEach(WidgetGradientDirection.allCases, id: \.self) { direction in
                        Text(gradientDirectionTitle(direction)).tag(direction)
                    }
                }
            case .system:
                Text("Uses the system widget background.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            case .liquidGlass:
                Text("Uses native Liquid Glass on iOS 26 and macOS 26, with a frosted material fallback on earlier systems.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Background")
        } footer: {
            if let theme = document.theme {
                Text("\(theme.name) sets the background and accent. Clear the theme to edit them.")
            }
        }
        .disabled(document.theme != nil)
    }

    private var dataSourceSection: some View {
        Section("Data Source") {
            TextField("URL", text: dataSourceURLBinding, prompt: Text("https://api.example.com/data.json"))
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                .keyboardType(.URL)
                #endif

            ForEach(headerKeys, id: \.self) { key in
                HStack(spacing: 8) {
                    Text(key)
                        .font(.caption.monospaced())
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                    TextField("Value", text: headerValueBinding(key))
                        .multilineTextAlignment(.trailing)
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                    Button(role: .destructive) {
                        removeHeader(key)
                    } label: {
                        Label("Delete Header", systemImage: "trash")
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .accessibilityLabel(Text("Delete header \(key)"))
                }
            }

            HStack(spacing: 8) {
                TextField("Header", text: $newHeaderKey)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                TextField("Value", text: $newHeaderValue)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                Button("Add Header", systemImage: "plus", action: addHeader)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .disabled(newHeaderKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel(Text("Add header"))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Sample JSON")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextEditor(text: sampleJSONBinding)
                    .font(.system(.caption, design: .monospaced))
                    .frame(minHeight: 120)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityLabel("Sample JSON")
            }

            HStack(spacing: 10) {
                Button("Test Fetch", systemImage: "arrow.down.circle") {
                    Task { await testFetch() }
                }
                .disabled(isFetching)
                if !(document.dataSource?.sampleJSON?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true) {
                    Button("Format JSON", systemImage: "text.alignleft") {
                        formatSampleJSON()
                    }
                    .disabled(isFetching)
                }
                if isFetching {
                    ProgressView()
                }
            }

            if lastFetchedSampleJSON != nil {
                Button("Save Fetched as Sample JSON", systemImage: "square.and.arrow.down") {
                    applyFetchedSampleJSON()
                }
            }

            if let fetchStatus {
                Text(fetchStatus)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var timelineSection: some View {
        let budget = FichaSmartStackAdvisor.analyze(document)
        return Section("Timeline & Smart Stack") {
            LabeledContent("Reload Budget") {
                reloadBudgetLabel(budget)
            }
            if let tip = budget.recommendations.first {
                Text(tip.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if budget.recommendedRefreshMinutes != document.refreshMinutes {
                Button(
                    "Use Recommended (\(refreshLabel(budget.recommendedRefreshMinutes)))",
                    systemImage: "wand.and.stars"
                ) {
                    document.refreshMinutes = budget.recommendedRefreshMinutes
                    onChange()
                }
            }
            if !budget.hasSmartStackRelevance && (budget.hasRemoteDataSource || budget.hasMultiEntryTimeline || budget.hasLiveDateNode) {
                Button("Enable Smart Stack Relevance", systemImage: "sparkles") {
                    document.relevance = WidgetRelevance(score: 75, durationMinutes: 60)
                    onChange()
                }
            }

            TextField("entriesPath", text: optionalBinding(\.entriesPath), prompt: Text("items"))
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif

            Toggle("Smart Stack Relevance", isOn: relevanceEnabledBinding)

            if document.relevance != nil {
                InspectorNumberField(title: "Score", value: relevanceScoreBinding, placeholder: "50")
                InspectorIntField(title: "Duration (minutes)", value: relevanceDurationBinding, placeholder: "60")
            }
        }
    }

    @ViewBuilder
    private func reloadBudgetLabel(_ advice: FichaSmartStackAdvice) -> some View {
        switch advice.budgetHealth {
        case .optimal:
            Label("Optimal · \(advice.estimatedDailyReloads)/day", systemImage: "checkmark.shield.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.green)
                .monospacedDigit()
        case .moderate:
            Label("Moderate · \(advice.estimatedDailyReloads)/day", systemImage: "clock.badge.exclamationmark")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.orange)
                .monospacedDigit()
        case .aggressive:
            Label("Aggressive · \(advice.estimatedDailyReloads)/day", systemImage: "exclamationmark.triangle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.red)
                .monospacedDigit()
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
