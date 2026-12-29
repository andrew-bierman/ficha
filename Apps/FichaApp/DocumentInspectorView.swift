import SwiftUI
import FichaCore

/// Sheet-ready inspector for document-level settings: identity, schedule, background, accent,
/// deep link, remote/sample data source with Test Fetch, entries path, and Smart Stack relevance.
struct DocumentInspectorView: View {
    @Binding var document: WidgetDocument
    var onChange: () -> Void = {}
    var onSampleJSONChange: (String) -> Void = { _ in }
    var onFetchResult: ([String: Any]) -> Void = { _ in }
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @Environment(\.dismiss) private var dismiss
    @State private var newHeaderKey = ""
    @State private var newHeaderValue = ""
    @State private var fetchStatus: String?
    @State private var isFetching = false
    @State private var themeStore = FichaThemeStore()

    private let baseRefreshOptions = [5, 15, 30, 60, 120, 360, 720, 1440]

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

    /// Always includes the document's current interval (e.g. 45 from imported JSON) so the Picker
    /// never has a selection that matches no tag.
    private var refreshOptions: [Int] {
        Array(Set(baseRefreshOptions + [document.refreshMinutes])).sorted()
    }

    private var headerKeys: [String] {
        (document.dataSource?.headers ?? [:]).keys.sorted()
    }

    var body: some View {
        NavigationStack {
            Form {
                identitySection
                themeSection
                backgroundSection
                Section("Accent") {
                    InspectorHexColorPicker(
                        title: "Accent Color",
                        hex: accentBinding,
                        fallback: document.accentHex
                    )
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

    private var themeSection: some View {
        Section("Theme") {
            Picker("Preset Theme", selection: themeSelectionBinding) {
                Text("None (Custom)").tag(UUID?.none)
                ForEach(themeStore.allThemes) { theme in
                    Text(theme.name).tag(UUID?.some(theme.id))
                }
            }
            if let activeTheme = document.theme {
                LabeledContent("Foreground", value: activeTheme.foregroundHex ?? "Inherited")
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

    private var themeSelectionBinding: Binding<UUID?> {
        Binding(
            get: { document.theme?.id },
            set: { selectedID in
                if let selectedID,
                   let chosen = themeStore.allThemes.first(where: { $0.id == selectedID }) {
                    document.theme = chosen
                } else {
                    document.theme = nil
                }
                onChange()
            }
        )
    }

    private var backgroundSection: some View {
        Section("Background") {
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
        }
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
                if isFetching {
                    ProgressView()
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
        Section("Timeline & Smart Stack") {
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

    // MARK: Bindings

    private func docBinding<T: Equatable>(_ keyPath: WritableKeyPath<WidgetDocument, T>) -> Binding<T> {
        Binding(
            get: { document[keyPath: keyPath] },
            set: { newValue in
                guard document[keyPath: keyPath] != newValue else { return }
                document[keyPath: keyPath] = newValue
                onChange()
            }
        )
    }

    private func optionalBinding(_ keyPath: WritableKeyPath<WidgetDocument, String?>) -> Binding<String> {
        Binding(
            get: { document[keyPath: keyPath] ?? "" },
            set: { raw in
                let newValue: String? = raw.isEmpty ? nil : raw
                guard document[keyPath: keyPath] != newValue else { return }
                document[keyPath: keyPath] = newValue
                onChange()
            }
        )
    }

    private var accentBinding: Binding<String?> {
        Binding(
            get: { document.accentHex },
            set: { newValue in
                guard let newValue, newValue != document.accentHex else { return }
                document.accentHex = newValue
                onChange()
            }
        )
    }

    private var backgroundTypeBinding: Binding<WidgetBackground.Kind> {
        Binding(
            get: { document.background.type },
            set: { newType in
                guard document.background.type != newType else { return }
                var background = document.background
                background.type = newType
                switch newType {
                case .solid:
                    if background.hex == nil {
                        background.hex = background.startHex ?? "#111827"
                    }
                case .gradient:
                    if background.startHex == nil { background.startHex = background.hex ?? "#0F172A" }
                    if background.endHex == nil { background.endHex = "#1E293B" }
                    if background.direction == nil { background.direction = .topLeadingToBottomTrailing }
                case .system, .liquidGlass:
                    break
                }
                document.background = background
                onChange()
            }
        )
    }

    private func backgroundHexBinding(
        _ keyPath: WritableKeyPath<WidgetBackground, String?>,
        fallback: String
    ) -> Binding<String?> {
        Binding(
            get: { document.background[keyPath: keyPath] ?? fallback },
            set: { newValue in
                guard let newValue else { return }
                var background = document.background
                guard background[keyPath: keyPath] != newValue else { return }
                background[keyPath: keyPath] = newValue
                document.background = background
                onChange()
            }
        )
    }

    private var backgroundDirectionBinding: Binding<WidgetGradientDirection> {
        Binding(
            get: { document.background.direction ?? .topLeadingToBottomTrailing },
            set: { newDirection in
                let current = document.background.direction ?? .topLeadingToBottomTrailing
                guard current != newDirection else { return }
                var background = document.background
                background.direction = newDirection
                document.background = background
                onChange()
            }
        )
    }

    private var dataSourceURLBinding: Binding<String> {
        Binding(
            get: { document.dataSource?.url ?? "" },
            set: { raw in
                let newValue: String? = raw.isEmpty ? nil : raw
                guard document.dataSource?.url != newValue else { return }
                var source = document.dataSource ?? WidgetDataSource()
                source.url = newValue
                commitDataSource(source)
            }
        )
    }

    private var sampleJSONBinding: Binding<String> {
        Binding(
            get: { document.dataSource?.sampleJSON ?? "" },
            set: { newValue in
                guard (document.dataSource?.sampleJSON ?? "") != newValue else { return }
                var source = document.dataSource ?? WidgetDataSource()
                source.sampleJSON = newValue.isEmpty ? nil : newValue
                commitDataSource(source)
                onSampleJSONChange(newValue)
            }
        )
    }

    private func headerValueBinding(_ key: String) -> Binding<String> {
        Binding(
            get: { document.dataSource?.headers?[key] ?? "" },
            set: { raw in
                guard (document.dataSource?.headers?[key] ?? "") != raw else { return }
                var source = document.dataSource ?? WidgetDataSource()
                var headers = source.headers ?? [:]
                headers[key] = raw
                source.headers = headers
                commitDataSource(source)
            }
        )
    }

    private var relevanceEnabledBinding: Binding<Bool> {
        Binding(
            get: { document.relevance != nil },
            set: { isOn in
                if isOn {
                    guard document.relevance == nil else { return }
                    document.relevance = WidgetRelevance(score: 50, durationMinutes: 60)
                } else {
                    guard document.relevance != nil else { return }
                    document.relevance = nil
                }
                onChange()
            }
        )
    }

    private var relevanceScoreBinding: Binding<Double?> {
        Binding(
            get: { document.relevance?.score },
            set: { newValue in
                guard let newValue else { return }
                guard document.relevance?.score != newValue else { return }
                var relevance = document.relevance ?? WidgetRelevance(score: newValue, durationMinutes: 60)
                relevance.score = newValue
                document.relevance = relevance
                onChange()
            }
        )
    }

    private var relevanceDurationBinding: Binding<Int?> {
        Binding(
            get: { document.relevance?.durationMinutes },
            set: { newValue in
                guard document.relevance?.durationMinutes != newValue else { return }
                var relevance = document.relevance ?? WidgetRelevance(score: 50, durationMinutes: newValue)
                relevance.durationMinutes = newValue
                document.relevance = relevance
                onChange()
            }
        )
    }

    // MARK: Actions

    private func commitDataSource(_ source: WidgetDataSource) {
        let isEmpty = source.url == nil && source.headers == nil && source.sampleJSON == nil
        document.dataSource = isEmpty ? nil : source
        onChange()
    }

    private func addHeader() {
        let key = newHeaderKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return }
        var source = document.dataSource ?? WidgetDataSource()
        var headers = source.headers ?? [:]
        headers[key] = newHeaderValue
        source.headers = headers
        newHeaderKey = ""
        newHeaderValue = ""
        commitDataSource(source)
    }

    private func removeHeader(_ key: String) {
        var source = document.dataSource ?? WidgetDataSource()
        var headers = source.headers ?? [:]
        guard headers.removeValue(forKey: key) != nil else { return }
        source.headers = headers.isEmpty ? nil : headers
        commitDataSource(source)
    }

    @MainActor
    private func testFetch() async {
        isFetching = true
        defer { isFetching = false }
        let source = document.dataSource ?? WidgetDataSource()
        let data = await FichaDataFetcher().fetchData(for: source, allowNetwork: true)
        let keys = data.keys.sorted()
        if keys.isEmpty {
            fetchStatus = "No data returned. Check the URL or add sample JSON."
        } else {
            let preview = keys.prefix(6).joined(separator: ", ")
            fetchStatus = "Loaded \(keys.count) key(s): \(preview)"
            onFetchResult(data)
        }
    }

    // MARK: Labels

    private func refreshLabel(_ minutes: Int) -> String {
        if minutes >= 60, minutes % 60 == 0 {
            return "\(minutes / 60)h"
        }
        return "\(minutes)m"
    }

    private func backgroundKindTitle(_ kind: WidgetBackground.Kind) -> String {
        switch kind {
        case .solid: "Solid"
        case .gradient: "Gradient"
        case .system: "System"
        case .liquidGlass: "Liquid Glass"
        }
    }

    private func gradientDirectionTitle(_ direction: WidgetGradientDirection) -> String {
        switch direction {
        case .topToBottom: "Top to Bottom"
        case .leadingToTrailing: "Leading to Trailing"
        case .topLeadingToBottomTrailing: "Diagonal"
        }
    }
}
