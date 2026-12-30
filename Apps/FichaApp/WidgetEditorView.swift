import SwiftUI
import FichaCore
import WidgetKit

enum WidgetEditorStudioMode: String, CaseIterable, Identifiable {
    case visual
    case json

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .visual: "Visual"
        case .json: "JSON"
        }
    }
}

@MainActor
struct WidgetEditorView: View {
    @Bindable var store: FichaStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State var builder: WidgetBuilderState
    @State var savedDocument: WidgetDocument
    @State private var themeStore = FichaThemeStore()
    @State var sampleJSONText: String
    @State private var previewData: [String: Any] = [:]
    @State private var previewImages: [String: Data] = [:]
    @State var studioMode: WidgetEditorStudioMode = .visual
    @State private var previewScheme: BuilderPreviewColorScheme = .dark
    @State private var previewBackdrop: BuilderPreviewBackdrop = .wallpaper
    @State private var statusMessage: String?
    @State var showingExportSheet = false
    @State var copiedExportJSON = false
    @State var copyExportFeedbackToken = 0
    @State var showingSchemaHelp = false
    @State var showingDocumentInspector = false
    @State var showingNodeInspector = false
    @State var showingAddComponentSheet = false

    private let onUnsavedChangesChange: (Bool) -> Void

    init(store: FichaStore, document: WidgetDocument, onUnsavedChangesChange: @escaping (Bool) -> Void = { _ in }) {
        self.store = store
        self.onUnsavedChangesChange = onUnsavedChangesChange
        let screenshotConfig = FichaScreenshotConfig.current
        let initialBuilder = WidgetBuilderState(document: document)
        if screenshotConfig.isEnabled, let selectedPath = screenshotConfig.selectedNodePath {
            initialBuilder.setSelection(selectedPath)
        }
        self._builder = State(initialValue: initialBuilder)
        self._savedDocument = State(initialValue: document)
        self._sampleJSONText = State(
            initialValue: document.dataSource?.sampleJSON ?? "{\n  \"title\": \"Hello\"\n}"
        )
        if screenshotConfig.isEnabled, screenshotConfig.appearance == .light {
            self._previewScheme = State(initialValue: .light)
        }
    }

    // MARK: - Derived Bindings

    var document: WidgetDocument {
        builder.document
    }

    var hasUnsavedChanges: Bool {
        builder.document != savedDocument
    }

    private var quickThemeBinding: Binding<UUID?> {
        Binding(
            get: { builder.document.theme?.id },
            set: { selectedID in
                let chosen = selectedID.flatMap { id in
                    themeStore.allThemes.first(where: { $0.id == id })
                }
                _ = builder.updateDocument { $0.theme = chosen }
            }
        )
    }

    private var activeRoot: WidgetNode {
        builder.activeRoot
    }

    private var selectedNode: WidgetNode? {
        guard let selectedPath = builder.selectedPath else { return nil }
        return builder.node(at: selectedPath)
    }

    private var previewFamilyBinding: Binding<WidgetFamilyKind> {
        Binding(
            get: { builder.activeFamily },
            set: { family in builder.setActiveFamily(family) }
        )
    }

    private var selectionBinding: Binding<[Int]?> {
        Binding(
            get: { builder.selectedPath },
            set: { path in builder.setSelection(path) }
        )
    }

    private var jsonTextBinding: Binding<String> {
        Binding(
            get: { builder.jsonText },
            set: { newText in _ = builder.setJSONText(newText) }
        )
    }

    private var documentBinding: Binding<WidgetDocument> {
        Binding(
            get: { builder.document },
            set: { newDocument in
                let previousFamily = builder.document.family
                guard newDocument != builder.document else { return }
                _ = builder.setDocument(newDocument)
                if newDocument.family != previousFamily {
                    builder.setActiveFamily(newDocument.family)
                }
            }
        )
    }

    func nodeBinding(at path: [Int], fallback: WidgetNode) -> Binding<WidgetNode> {
        Binding(
            get: { builder.node(at: path) ?? fallback },
            set: { newNode in
                _ = builder.setNode(newNode, at: path)
            }
        )
    }

    // MARK: - Body

    var body: some View {
        let previewDocument = builder.document
        let selectedPath = builder.selectedPath
        VStack(spacing: 0) {
            BuilderPreviewCanvas(
                document: previewDocument,
                previewFamily: previewFamilyBinding,
                colorScheme: $previewScheme,
                backdrop: $previewBackdrop,
                onAddOverride: { family in
                    guard family != builder.document.family else { return }
                    if builder.addAdaptedOverride(for: family) {
                        statusMessage = "Adapted layout for \(family.displayName)"
                    }
                },
                onRemoveOverride: { family in
                    _ = builder.removeOverride(for: family)
                },
                onApplyAutofix: { fixedDocument in
                    if builder.setDocument(fixedDocument) {
                        statusMessage = "Applied layout auto-fixes"
                    }
                }
            ) { family in
                FichaDocumentView(
                    document: previewDocument,
                    family: family,
                    data: previewData,
                    images: previewImages,
                    now: FichaScreenshotConfig.current.referenceDate,
                    selectedPath: selectedPath
                )
            }

            Picker("Editor Mode", selection: $studioMode) {
                ForEach(WidgetEditorStudioMode.allCases) { mode in
                    Text(mode.displayName).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .accessibilityLabel(Text("Editor mode"))

            editorForm
        }
        .frame(maxWidth: 900)
        .frame(maxWidth: .infinity)
        .navigationTitle(document.name.isEmpty ? "Edit Widget" : document.name)
        .duoPrefersToolbarItemsCompression()
        // Invalid JSON never reaches `builder.document`, but the typed text is still lost with the editor.
        .onChange(of: hasUnsavedChanges || !builder.jsonErrors.isEmpty, initial: true) { _, value in
            onUnsavedChangesChange(value)
        }
        .toolbar {
            editorToolbarContent
        }
        .sheet(isPresented: $showingExportSheet) {
            exportSheet
        }
        .sheet(isPresented: $showingSchemaHelp) {
            SchemaHelpSheet()
                .formPresentationSizing()
        }
        .sheet(isPresented: $showingDocumentInspector) {
            DocumentInspectorView(
                document: documentBinding,
                onChange: {
                    syncSampleJSONTextFromDocument()
                },
                onSampleJSONChange: { newText in
                    sampleJSONText = newText
                    refreshPreviewData()
                },
                onFetchResult: { fetched in
                    applyFetchedPreviewData(fetched)
                }
            )
            .formPresentationSizing()
        }
        .onChange(of: showingDocumentInspector) { _, isShowing in
            if !isShowing {
                themeStore.loadThemes()
            }
        }
        .sheet(isPresented: $showingNodeInspector) {
            nodeInspectorSheet
        }
        .sheet(isPresented: $showingAddComponentSheet) {
            ComponentPaletteSheet { node in
                _ = builder.addComponent(node)
            }
            .formPresentationSizing()
        }
        .task {
            await refreshPreviewDataAndImages()
        }
    }

    // MARK: - Editor Content

    @ViewBuilder
    private var editorForm: some View {
        let activeFindingsByPath = studioMode == .visual ? builder.activeFamilyFindingsByPath : [:]
        Form {
            if studioMode == .visual {
                BuilderLayerTree(
                    root: activeRoot,
                    selectedPath: selectionBinding,
                    onMoveUp: { path in _ = builder.moveUp(at: path) },
                    onMoveDown: { path in _ = builder.moveDown(at: path) },
                    onDuplicate: { path in _ = builder.duplicate(at: path) },
                    onWrap: { path, type in _ = builder.wrap(at: path, in: type) },
                    onDelete: { path in _ = builder.delete(at: path) },
                    onAddComponent: { showingAddComponentSheet = true },
                    findingsByPath: activeFindingsByPath
                )

                if let selectedNode {
                    let selectedFindings = builder.selectedPath.flatMap { activeFindingsByPath[$0] } ?? []
                    Section("Selected Node") {
                        HStack(spacing: 8) {
                            Image(systemName: selectedNode.type.layerSystemImage)
                                .foregroundStyle(.tint)
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(selectedNode.type.layerDisplayName)
                                    .font(.body.weight(.medium))
                                let summary = BuilderLayerTree.previewText(for: selectedNode)
                                if !summary.isEmpty {
                                    Text(summary)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                                }
                            }
                        }
                        ForEach(Array(selectedFindings.prefix(3).enumerated()), id: \.offset) { _, finding in
                            Label(
                                finding.message,
                                systemImage: finding.severity == .error ? "xmark.octagon.fill" : "exclamationmark.triangle.fill"
                            )
                            .font(.caption)
                            .foregroundStyle(finding.severity == .error ? .red : .orange)
                        }
                        Button("Edit Selected Node", systemImage: "slider.horizontal.3") {
                            showingNodeInspector = true
                        }
                    }
                }

                Section("Document") {
                    Picker("Theme", selection: quickThemeBinding) {
                        Text("None (Custom)").tag(UUID?.none)
                        ForEach(themeStore.allThemes) { theme in
                            Text(theme.name).tag(UUID?.some(theme.id))
                        }
                    }
                    Button("Document Inspector", systemImage: "slider.horizontal.3") {
                        showingDocumentInspector = true
                    }
                    if !hasAllWidgetFamilies {
                        Button("Generate All 7 Sizes", systemImage: "square.grid.2x2.fill") {
                            generateAllWidgetSizes()
                        }
                    }
                }
            } else {
                BuilderJSONEditor(
                    jsonText: jsonTextBinding,
                    validationErrors: builder.jsonErrors,
                    sampleJSONText: $sampleJSONText,
                    documentName: document.name,
                    onJSONChange: handleJSONChange,
                    onSampleJSONChange: applySampleJSON,
                    onFormat: { builder.formatJSON() }
                )
            }

            if let statusMessage {
                Section {
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .frame(maxWidth: .infinity)
        #if os(iOS)
        .scrollDismissesKeyboard(.interactively)
        #endif
    }

    // MARK: - JSON Editing

    private func handleJSONChange(_ raw: String) {
        _ = builder.setJSONText(raw)
        guard builder.jsonErrors.isEmpty else { return }
        syncSampleJSONTextFromDocument()
        refreshPreviewData()
    }

    private func applySampleJSON(_ newText: String) {
        let value: String? = newText.isEmpty ? nil : newText
        if builder.updateSampleJSON(value) {
            refreshPreviewData()
        }
    }

    private func syncSampleJSONTextFromDocument() {
        guard let sample = builder.document.dataSource?.sampleJSON, sample != sampleJSONText else { return }
        sampleJSONText = sample
        refreshPreviewData()
    }

    // MARK: - Preview Data & Saving

    private func mergingStateValues(into base: [String: Any]) -> [String: Any] {
        var merged = FichaScreenshotConfig.current.isEnabled
            ? FichaScreenshotConfig.mergingSeededState(into: base)
            : base
        let stateValues = FichaStateStore.shared.allValues()
        if !stateValues.isEmpty {
            var stateDict = (merged["state"] as? [String: Any]) ?? [:]
            for (key, value) in stateValues {
                stateDict[key] = value
            }
            merged["state"] = stateDict
        }
        return merged
    }

    private func refreshPreviewData() {
        var merged: [String: Any] = [:]
        if let data = sampleJSONText.data(using: .utf8),
           let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            merged = dict
        }
        previewData = mergingStateValues(into: merged)
    }

    private func applyFetchedPreviewData(_ fetched: [String: Any]) {
        previewData = mergingStateValues(into: fetched)
    }

    func refreshPreviewDataAndImages() async {
        refreshPreviewData()
        guard !FichaScreenshotConfig.current.isEnabled else { return }
        previewImages = await FichaDataFetcher().prefetchImages(for: document, data: previewData)
    }

    var hasAllWidgetFamilies: Bool {
        FichaTimelinePlanner.supportedFamilies(for: builder.document).count >= WidgetFamilyKind.allCases.count
    }

    func generateAllWidgetSizes() {
        let before = FichaTimelinePlanner.supportedFamilies(for: builder.document).count
        if builder.generateMissingFamilyLayouts() {
            let added = FichaTimelinePlanner.supportedFamilies(for: builder.document).count - before
            statusMessage = added > 0
                ? "Generated \(added) adapted widget \(added == 1 ? "size" : "sizes")"
                : "Updated family layouts"
        }
    }

    func revertChanges() {
        guard hasUnsavedChanges else { return }
        _ = builder.setDocument(savedDocument)
        builder.setActiveFamily(savedDocument.family)
        sampleJSONText = savedDocument.dataSource?.sampleJSON ?? "{\n  \"title\": \"Hello\"\n}"
        refreshPreviewData()
        statusMessage = "Reverted unsaved changes"
    }

    func saveChanges() {
        let documentErrors = FichaValidator().validate(builder.document)
        guard builder.jsonErrors.isEmpty, documentErrors.isEmpty else { return }
        store.upsert(builder.document)
        savedDocument = builder.document
        WidgetCenter.shared.reloadAllTimelines()
        statusMessage = "Saved at \(Date().formatted(date: .omitted, time: .shortened))"
    }
}
