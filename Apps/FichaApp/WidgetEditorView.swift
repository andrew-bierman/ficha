import SwiftUI
import FichaCore
import WidgetKit
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

private enum StudioMode: String, CaseIterable, Identifiable {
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

    @State private var builder: WidgetBuilderState
    @State private var savedDocument: WidgetDocument
    @State private var themeStore = FichaThemeStore()
    @State private var sampleJSONText: String
    @State private var previewData: [String: Any] = [:]
    @State private var previewImages: [String: Data] = [:]
    @State private var studioMode: StudioMode = .visual
    @State private var previewScheme: BuilderPreviewColorScheme = .dark
    @State private var previewBackdrop: BuilderPreviewBackdrop = .wallpaper
    @State private var statusMessage: String?
    @State private var showingExportSheet = false
    @State private var copiedExportJSON = false
    @State private var showingSchemaHelp = false
    @State private var showingDocumentInspector = false
    @State private var showingNodeInspector = false
    @State private var showingAddComponentSheet = false

    init(store: FichaStore, document: WidgetDocument) {
        self.store = store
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

    private var document: WidgetDocument {
        builder.document
    }

    private var hasUnsavedChanges: Bool {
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

    private func nodeBinding(at path: [Int], fallback: WidgetNode) -> Binding<WidgetNode> {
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
                    _ = builder.addOverride(for: family)
                },
                onRemoveOverride: { family in
                    _ = builder.removeOverride(for: family)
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
                ForEach(StudioMode.allCases) { mode in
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
        .toolbar {
            #if os(iOS) && compiler(>=6.4)
            if #available(iOS 27.0, *) {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button("Undo", systemImage: "arrow.uturn.backward") {
                        builder.undo()
                    }
                    .keyboardShortcut("z", modifiers: .command)
                    .disabled(!builder.canUndo)
                    Button("Redo", systemImage: "arrow.uturn.forward") {
                        builder.redo()
                    }
                    .keyboardShortcut("z", modifiers: [.command, .shift])
                    .disabled(!builder.canRedo)
                }
                ToolbarItem(placement: .topBarPinnedTrailing) {
                    Button(
                        "Save",
                        systemImage: hasUnsavedChanges ? "checkmark.circle.fill" : "checkmark",
                        action: saveChanges
                    )
                    .keyboardShortcut("s", modifiers: .command)
                    .disabled(!builder.jsonErrors.isEmpty)
                    .accessibilityValue(hasUnsavedChanges ? "Unsaved changes" : "Saved")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Export JSON", systemImage: "square.and.arrow.up") {
                        showingExportSheet = true
                    }
                    .keyboardShortcut("e", modifiers: .command)
                }
                ToolbarOverflowMenu {
                    Button("Add Component", systemImage: "plus.rectangle.on.rectangle") {
                        showingAddComponentSheet = true
                    }
                    .keyboardShortcut("a", modifiers: [.command, .shift])
                    Button("Document Inspector", systemImage: "slider.horizontal.3") {
                        showingDocumentInspector = true
                    }
                    .keyboardShortcut("i", modifiers: .command)
                    Button("Visual Mode", systemImage: "rectangle.3.group") {
                        studioMode = .visual
                    }
                    .keyboardShortcut("1", modifiers: .command)
                    Button("JSON Mode", systemImage: "curlybraces") {
                        studioMode = .json
                    }
                    .keyboardShortcut("2", modifiers: .command)
                    Button("JSON Schema", systemImage: "doc.text.magnifyingglass") {
                        showingSchemaHelp = true
                    }
                }
            } else {
                editorFallbackToolbar
            }
            #else
            editorFallbackToolbar
            #endif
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
                themeStore = FichaThemeStore()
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
                    onAddComponent: { showingAddComponentSheet = true }
                )

                if let selectedNode {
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

    @ViewBuilder
    private var nodeInspectorSheet: some View {
        if let path = builder.selectedPath, let node = builder.node(at: path) {
            NodeInspectorView(
                node: nodeBinding(at: path, fallback: node),
                accentHex: builder.document.resolvedAccentHex,
                sampleJSON: sampleJSONText,
                onChange: {}
            )
            .formPresentationSizing()
        } else {
            NavigationStack {
                ContentUnavailableView(
                    "No Layer Selected",
                    systemImage: "square.stack.3d.up",
                    description: Text("Select a layer in Visual mode to edit its properties.")
                )
                .navigationTitle("Node Inspector")
                #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
                #endif
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark") { showingNodeInspector = false }
                            .keyboardShortcut(.defaultAction)
                    }
                }
                .duoDisableVerticalToolbar()
            }
            .formPresentationSizing()
        }
    }

    private var exportSheet: some View {
        NavigationStack {
            ScrollView {
                Text(builder.jsonText)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .navigationTitle("Export JSON")
            .toolbar {
                #if os(iOS) && compiler(>=6.4)
                if #available(iOS 27.0, *) {
                    ToolbarItemGroup(placement: .topBarLeading) {
                        exportShareLink
                        exportCopyButton
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark") { showingExportSheet = false }
                            .keyboardShortcut(.defaultAction)
                    }
                } else {
                    exportSheetFallbackToolbar
                }
                #else
                exportSheetFallbackToolbar
                #endif
            }
            .onDisappear { copiedExportJSON = false }
        }
        .formPresentationSizing()
    }

    @ToolbarContentBuilder
    private var editorFallbackToolbar: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button(
                "Save",
                systemImage: hasUnsavedChanges ? "checkmark.circle.fill" : "checkmark",
                action: saveChanges
            )
            .keyboardShortcut("s", modifiers: .command)
            .disabled(!builder.jsonErrors.isEmpty)
            .accessibilityValue(hasUnsavedChanges ? "Unsaved changes" : "Saved")
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Undo", systemImage: "arrow.uturn.backward") {
                builder.undo()
            }
            .keyboardShortcut("z", modifiers: .command)
            .disabled(!builder.canUndo)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Redo", systemImage: "arrow.uturn.forward") {
                builder.redo()
            }
            .keyboardShortcut("z", modifiers: [.command, .shift])
            .disabled(!builder.canRedo)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Add Component", systemImage: "plus.rectangle.on.rectangle") {
                showingAddComponentSheet = true
            }
            .keyboardShortcut("a", modifiers: [.command, .shift])
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Export JSON", systemImage: "square.and.arrow.up") {
                showingExportSheet = true
            }
            .keyboardShortcut("e", modifiers: .command)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Document Inspector", systemImage: "slider.horizontal.3") {
                showingDocumentInspector = true
            }
            .keyboardShortcut("i", modifiers: .command)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Visual Mode", systemImage: "rectangle.3.group") {
                studioMode = .visual
            }
            .keyboardShortcut("1", modifiers: .command)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("JSON Mode", systemImage: "curlybraces") {
                studioMode = .json
            }
            .keyboardShortcut("2", modifiers: .command)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("JSON Schema", systemImage: "doc.text.magnifyingglass") {
                showingSchemaHelp = true
            }
        }
    }

    @ToolbarContentBuilder
    private var exportSheetFallbackToolbar: some ToolbarContent {
        #if os(iOS)
        ToolbarItemGroup(placement: .topBarLeading) {
            exportShareLink
            exportCopyButton
        }
        #else
        ToolbarItemGroup(placement: .cancellationAction) {
            exportShareLink
            exportCopyButton
        }
        #endif
        ToolbarItem(placement: .confirmationAction) {
            Button("Done", systemImage: "checkmark") { showingExportSheet = false }
                .keyboardShortcut(.defaultAction)
        }
    }

    private var exportShareLink: some View {
        ShareLink(item: builder.jsonText, subject: Text(builder.document.name)) {
            Label("Share", systemImage: "square.and.arrow.up")
        }
    }

    private var exportCopyButton: some View {
        Button(
            copiedExportJSON ? "Copied" : "Copy",
            systemImage: copiedExportJSON ? "checkmark" : "doc.on.doc"
        ) {
            copyExportJSONToPasteboard()
        }
    }

    private func copyExportJSONToPasteboard() {
        #if canImport(UIKit)
        UIPasteboard.general.string = builder.jsonText
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(builder.jsonText, forType: .string)
        #endif
        copiedExportJSON = true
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

    private func refreshPreviewDataAndImages() async {
        refreshPreviewData()
        guard !FichaScreenshotConfig.current.isEnabled else { return }
        previewImages = await FichaDataFetcher().prefetchImages(for: document, data: previewData)
    }

    private func saveChanges() {
        let documentErrors = FichaValidator().validate(builder.document)
        guard builder.jsonErrors.isEmpty, documentErrors.isEmpty else { return }
        store.upsert(builder.document)
        savedDocument = builder.document
        WidgetCenter.shared.reloadAllTimelines()
        statusMessage = "Saved at \(Date().formatted(date: .omitted, time: .shortened))"
    }
}
