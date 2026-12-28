import SwiftUI
import FichaCore
import WidgetKit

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

struct WidgetEditorView: View {
    @Bindable var store: FichaStore

    @State private var document: WidgetDocument
    @State private var accentColor: Color
    @State private var jsonText: String
    @State private var sampleJSONText: String
    @State private var validationErrors: [FichaValidationError] = []
    @State private var previewData: [String: Any] = [:]
    @State private var previewImages: [String: Data] = [:]
    @State private var previewFamily: WidgetFamilyKind
    @State private var studioMode: StudioMode = .visual
    @State private var previewScheme: BuilderPreviewColorScheme = .dark
    @State private var previewBackdrop: BuilderPreviewBackdrop = .wallpaper
    @State private var selectedPath: [Int]?
    @State private var showingAddComponentSheet = false
    @State private var statusMessage: String?
    @State private var showingExportSheet = false
    @State private var showingSchemaHelp = false

    private let validator = FichaValidator()
    private let baseRefreshOptions = [5, 15, 30, 60, 120, 360, 720, 1440]

    /// Always includes the document's current interval (e.g. 45 from imported JSON) so the Picker
    /// never has a selection that matches no tag.
    private var refreshOptions: [Int] {
        Array(Set(baseRefreshOptions + [document.refreshMinutes])).sorted()
    }

    /// Layout currently being previewed/edited: family override if present, otherwise the shared root.
    private var activeRoot: WidgetNode {
        document.resolvedRoot(for: previewFamily)
    }

    init(store: FichaStore, document: WidgetDocument) {
        self.store = store
        self._document = State(initialValue: document)
        self._previewFamily = State(initialValue: document.family)
        self._accentColor = State(initialValue: Color(hex: document.accentHex) ?? .accentColor)
        let encoded = (try? store.exportJSON(document)) ?? "{}"
        self._jsonText = State(initialValue: encoded)
        self._sampleJSONText = State(initialValue: document.dataSource?.sampleJSON ?? "{\n  \"title\": \"Hello\"\n}")
    }

    var body: some View {
        VStack(spacing: 0) {
            BuilderPreviewCanvas(
                document: document,
                previewFamily: $previewFamily,
                colorScheme: $previewScheme,
                backdrop: $previewBackdrop,
                onAddOverride: { family in addOverride(for: family) },
                onRemoveOverride: { family in removeOverride(for: family) }
            ) { family in
                FichaDocumentView(
                    document: document,
                    family: family,
                    data: previewData,
                    images: previewImages
                )
            }
            .onChange(of: previewFamily) { _, _ in
                pruneSelection()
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
                ToolbarItem(placement: .topBarPinnedTrailing) {
                    Button("Save", systemImage: "checkmark", action: saveChanges)
                        .keyboardShortcut("s", modifiers: .command)
                        .disabled(!validationErrors.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Export JSON", systemImage: "square.and.arrow.up") {
                        showingExportSheet = true
                    }
                }
                ToolbarOverflowMenu {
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
        .sheet(isPresented: $showingAddComponentSheet) {
            BuilderAddComponentSheet { type in
                addComponent(type)
            }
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
                    selectedPath: $selectedPath,
                    onMoveUp: { path in moveNode(at: path, offset: -1) },
                    onMoveDown: { path in moveNode(at: path, offset: 1) },
                    onDuplicate: { path in duplicateNode(at: path) },
                    onWrap: { path, type in wrapNode(at: path, in: type) },
                    onDelete: { path in deleteNode(at: path) },
                    onAddComponent: { showingAddComponentSheet = true }
                )

                Section("Document") {
                    TextField("Widget Name", text: $document.name)
                        .onChange(of: document.name) { _, _ in syncDocumentToJSON() }

                    Picker("Widget Family", selection: $document.family) {
                        ForEach(WidgetFamilyKind.allCases) { family in
                            Text(family.displayName).tag(family)
                        }
                    }
                    .onChange(of: document.family) { _, newFamily in
                        previewFamily = newFamily
                        pruneSelection()
                        syncDocumentToJSON()
                    }

                    Picker("Refresh Interval", selection: $document.refreshMinutes) {
                        ForEach(refreshOptions, id: \.self) { mins in
                            Text(mins >= 60 ? "\(mins / 60)h" : "\(mins)m").tag(mins)
                        }
                    }
                    .onChange(of: document.refreshMinutes) { _, _ in syncDocumentToJSON() }

                    ColorPicker("Accent Color", selection: $accentColor, supportsOpacity: false)
                        .onChange(of: accentColor) { _, newColor in
                            // Ignore echoes of a color we just derived from the JSON (avoids rewriting the
                            // user's text and lossy re-quantizing of #RGB / #RRGGBBAA values).
                            let current = Color(hex: document.accentHex)?.toHexString()
                            guard current != newColor.toHexString() else { return }
                            document.accentHex = newColor.toHexString()
                            syncDocumentToJSON()
                        }
                }
            } else {
                BuilderJSONEditor(
                    jsonText: $jsonText,
                    validationErrors: validationErrors,
                    sampleJSONText: $sampleJSONText,
                    documentName: document.name,
                    onJSONChange: validateAndApplyJSON,
                    onSampleJSONChange: applySampleJSON,
                    onFormat: formatJSON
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

    private var exportSheet: some View {
        NavigationStack {
            ScrollView {
                Text(jsonText)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .navigationTitle("Export JSON")
            .toolbar {
                #if os(iOS) && compiler(>=6.4)
                if #available(iOS 27.0, *) {
                    ToolbarItem(placement: .topBarLeading) {
                        exportShareLink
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
        }
        .formPresentationSizing()
    }

    @ToolbarContentBuilder
    private var editorFallbackToolbar: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button("Save", systemImage: "checkmark", action: saveChanges)
                .keyboardShortcut("s", modifiers: .command)
                .disabled(!validationErrors.isEmpty)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("JSON Schema", systemImage: "doc.text.magnifyingglass") {
                showingSchemaHelp = true
            }
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Export JSON", systemImage: "square.and.arrow.up") {
                showingExportSheet = true
            }
        }
    }

    @ToolbarContentBuilder
    private var exportSheetFallbackToolbar: some ToolbarContent {
        #if os(iOS)
        ToolbarItem(placement: .topBarLeading) {
            exportShareLink
        }
        #else
        ToolbarItem(placement: .cancellationAction) {
            exportShareLink
        }
        #endif
        ToolbarItem(placement: .confirmationAction) {
            Button("Done", systemImage: "checkmark") { showingExportSheet = false }
                .keyboardShortcut(.defaultAction)
        }
    }

    private var exportShareLink: some View {
        ShareLink(item: jsonText, subject: Text(document.name)) {
            Label("Share", systemImage: "square.and.arrow.up")
        }
    }

    // MARK: - Family Layouts

    private func addOverride(for family: WidgetFamilyKind) {
        guard family != document.family else { return }
        var layouts = document.familyLayouts ?? [:]
        guard layouts[family] == nil else { return }
        layouts[family] = document.resolvedRoot(for: family)
        document.familyLayouts = layouts
        syncDocumentToJSON()
    }

    private func removeOverride(for family: WidgetFamilyKind) {
        guard var layouts = document.familyLayouts, layouts[family] != nil else { return }
        layouts.removeValue(forKey: family)
        document.familyLayouts = layouts.isEmpty ? nil : layouts
        syncDocumentToJSON()
        pruneSelection()
    }

    // MARK: - Visual Tree Mutations

    private func activeNode(at path: [Int]) -> WidgetNode? {
        var node = activeRoot
        for index in path {
            guard let children = node.children, children.indices.contains(index) else { return nil }
            node = children[index]
        }
        return node
    }

    private func pruneSelection() {
        guard let selectedPath else { return }
        if activeNode(at: selectedPath) == nil {
            self.selectedPath = nil
        }
    }

    private func updateActiveRoot(_ transform: (inout WidgetNode) -> Void) {
        var root = activeRoot
        transform(&root)
        if document.familyLayouts?[previewFamily] != nil {
            var layouts = document.familyLayouts ?? [:]
            layouts[previewFamily] = root
            document.familyLayouts = layouts
        } else {
            document.root = root
        }
        syncDocumentToJSON()
    }

    private static func mutateNode(
        _ node: inout WidgetNode,
        at path: [Int],
        _ transform: (inout WidgetNode) -> Void
    ) {
        guard let first = path.first else {
            transform(&node)
            return
        }
        guard var children = node.children, children.indices.contains(first) else { return }
        var child = children[first]
        mutateNode(&child, at: Array(path.dropFirst()), transform)
        children[first] = child
        node.children = children
    }

    private static func duplicatedNode(_ node: WidgetNode) -> WidgetNode {
        var copy = node
        copy.id = UUID().uuidString
        copy.children = node.children?.map(duplicatedNode)
        return copy
    }

    private static func isContainer(_ type: WidgetNodeType) -> Bool {
        switch type {
        case .vstack, .hstack, .zstack, .grid:
            return true
        default:
            return false
        }
    }

    private func moveNode(at path: [Int], offset: Int) {
        guard let index = path.last, !path.isEmpty else { return }
        let parentPath = Array(path.dropLast())
        let target = index + offset
        guard target >= 0 else { return }
        var moved = false
        updateActiveRoot { root in
            Self.mutateNode(&root, at: parentPath) { parent in
                guard var children = parent.children,
                      children.indices.contains(index),
                      children.indices.contains(target) else { return }
                children.swapAt(index, target)
                parent.children = children
                moved = true
            }
        }
        if moved, selectedPath == path {
            selectedPath = parentPath + [target]
        }
    }

    private func duplicateNode(at path: [Int]) {
        guard let index = path.last, !path.isEmpty else { return }
        let parentPath = Array(path.dropLast())
        var inserted = false
        updateActiveRoot { root in
            Self.mutateNode(&root, at: parentPath) { parent in
                guard var children = parent.children, children.indices.contains(index) else { return }
                let copy = Self.duplicatedNode(children[index])
                children.insert(copy, at: index + 1)
                parent.children = children
                inserted = true
            }
        }
        if inserted {
            selectedPath = parentPath + [index + 1]
        }
    }

    private func wrapNode(at path: [Int], in type: WidgetNodeType) {
        guard !path.isEmpty else { return }
        updateActiveRoot { root in
            Self.mutateNode(&root, at: path) { node in
                node = WidgetNode(id: UUID().uuidString, type: type, children: [node])
            }
        }
        pruneSelection()
    }

    private func deleteNode(at path: [Int]) {
        guard let index = path.last, !path.isEmpty else { return }
        let parentPath = Array(path.dropLast())
        var deleted = false
        updateActiveRoot { root in
            Self.mutateNode(&root, at: parentPath) { parent in
                guard var children = parent.children, children.indices.contains(index) else { return }
                children.remove(at: index)
                parent.children = children.isEmpty ? nil : children
                deleted = true
            }
        }
        if deleted {
            selectedPath = parentPath
        }
    }

    private func addComponent(_ type: WidgetNodeType) {
        let newNode = BuilderNodeDefaults.node(for: type)
        let containerPath: [Int]
        if let selectedPath,
           let selected = activeNode(at: selectedPath),
           Self.isContainer(selected.type) {
            containerPath = selectedPath
        } else {
            containerPath = []
        }
        var childIndex = 0
        updateActiveRoot { root in
            Self.mutateNode(&root, at: containerPath) { parent in
                var children = parent.children ?? []
                children.append(newNode)
                childIndex = children.count - 1
                parent.children = children
            }
        }
        selectedPath = containerPath + [childIndex]
    }

    // MARK: - JSON Sync

    private func syncDocumentToJSON() {
        validationErrors = validator.validate(document)
        // If the text already describes exactly this document (e.g. we just decoded it from the text the user
        // is typing), do not rewrite it: reformatting mid-edit moves the cursor and discards their layout.
        if case .success(let current) = validator.validateJSON(jsonText), current == document {
            return
        }
        if let updated = try? store.exportJSON(document) {
            jsonText = updated
        }
    }

    private func validateAndApplyJSON(_ raw: String) {
        switch validator.validateJSON(raw) {
        case .success(let decoded):
            validationErrors = []
            document = decoded
            accentColor = Color(hex: decoded.accentHex) ?? accentColor
            if let sample = decoded.dataSource?.sampleJSON, sample != sampleJSONText {
                sampleJSONText = sample
            }
            pruneSelection()
            refreshPreviewData()
        case .failure(let failure):
            validationErrors = failure.errors
        }
    }

    private func applySampleJSON(_ newText: String) {
        var source = document.dataSource ?? WidgetDataSource()
        guard source.sampleJSON != newText else { return }
        source.sampleJSON = newText
        document.dataSource = source
        refreshPreviewData()
        syncDocumentToJSON()
    }

    private func formatJSON() {
        guard case .success(let decoded) = validator.validateJSON(jsonText) else {
            validateAndApplyJSON(jsonText)
            return
        }
        if let formatted = try? store.exportJSON(decoded) {
            jsonText = formatted
        }
        validationErrors = validator.validate(decoded)
    }

    // MARK: - Preview Data & Saving

    private func refreshPreviewData() {
        var merged: [String: Any] = [:]
        if let data = sampleJSONText.data(using: .utf8),
           let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            merged = dict
        }
        let stateValues = FichaStateStore.shared.allValues()
        if !stateValues.isEmpty {
            var stateDict = (merged["state"] as? [String: Any]) ?? [:]
            for (k, v) in stateValues {
                stateDict[k] = v
            }
            merged["state"] = stateDict
        }
        previewData = merged
    }

    private func refreshPreviewDataAndImages() async {
        refreshPreviewData()
        previewImages = await FichaDataFetcher().prefetchImages(for: document, data: previewData)
    }

    private func saveChanges() {
        validationErrors = validator.validate(document)
        guard validationErrors.isEmpty else { return }
        store.upsert(document)
        WidgetCenter.shared.reloadAllTimelines()
        statusMessage = "Saved at \(Date().formatted(date: .omitted, time: .shortened))"
    }
}
