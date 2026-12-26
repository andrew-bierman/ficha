import SwiftUI
import FichaCore
import WidgetKit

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
    @State private var statusMessage: String?
    @State private var showingExportSheet = false
    @State private var showingSchemaHelp = false

    private let validator = FichaValidator()
    private let refreshOptions = [5, 15, 30, 60, 120, 360, 720, 1440]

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
        Form {
            Section("Live Preview") {
                if let layouts = document.familyLayouts, !layouts.isEmpty {
                    Picker("Preview Family", selection: $previewFamily) {
                        Text(document.family.displayName).tag(document.family)
                        ForEach(Array(layouts.keys).sorted(by: { $0.rawValue < $1.rawValue })) { key in
                            if key != document.family {
                                Text(key.displayName).tag(key)
                            }
                        }
                    }
                }
                HStack {
                    Spacer()
                    let size = clampedPreviewSize(for: previewFamily)
                    FichaDocumentView(
                        document: document,
                        family: previewFamily,
                        data: previewData,
                        images: previewImages
                    )
                    .frame(width: size.width, height: size.height)
                    .background(previewFamily.isAccessory ? Color.black.opacity(0.85) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: previewFamily.previewCornerRadius, style: .continuous))
                    .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
                    Spacer()
                }
                .padding(.vertical, 8)
            }

            Section("Theme & Schedule") {
                TextField("Widget Name", text: $document.name)
                    .onChange(of: document.name) { _, _ in syncDocumentToJSON() }

                Picker("Widget Family", selection: $document.family) {
                    ForEach(WidgetFamilyKind.allCases) { family in
                        Text(family.displayName).tag(family)
                    }
                }
                .onChange(of: document.family) { _, newFamily in
                    previewFamily = newFamily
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
                        document.accentHex = newColor.toHexString()
                        syncDocumentToJSON()
                    }
            }

            Section("Sample Data Tester") {
                TextEditor(text: $sampleJSONText)
                    .font(.system(.caption, design: .monospaced))
                    .frame(minHeight: 100)
                    .onChange(of: sampleJSONText) { _, newText in
                        var source = document.dataSource ?? WidgetDataSource()
                        source.sampleJSON = newText
                        document.dataSource = source
                        refreshPreviewData()
                        syncDocumentToJSON()
                    }
            }

            Section("Declarative JSON Spec") {
                TextEditor(text: $jsonText)
                    .font(.system(.caption, design: .monospaced))
                    .frame(minHeight: 220)
                    .onChange(of: jsonText) { _, newJSON in
                        validateAndApplyJSON(newJSON)
                    }

                if !validationErrors.isEmpty {
                    ForEach(Array(validationErrors.enumerated()), id: \.offset) { _, error in
                        Label(error.localizedDescription, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                } else {
                    Label("Valid Ficha JSON spec", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            if let statusMessage {
                Section {
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(document.name.isEmpty ? "Edit Widget" : document.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Save") {
                    saveChanges()
                }
                .disabled(!validationErrors.isEmpty)
            }
            ToolbarItem(placement: .secondaryAction) {
                Button {
                    showingSchemaHelp = true
                } label: {
                    Label("JSON Schema", systemImage: "doc.text.magnifyingglass")
                }
            }
            ToolbarItem(placement: .secondaryAction) {
                Button {
                    showingExportSheet = true
                } label: {
                    Label("Export JSON", systemImage: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showingExportSheet) {
            NavigationStack {
                ScrollView {
                    Text(jsonText)
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)
                        .padding()
                }
                .navigationTitle("Export JSON")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showingExportSheet = false }
                    }
                }
            }
            .formPresentationSizing()
        }
        .sheet(isPresented: $showingSchemaHelp) {
            SchemaHelpSheet()
                .formPresentationSizing()
        }
        .task {
            await refreshPreviewDataAndImages()
        }
    }

    private func syncDocumentToJSON() {
        validationErrors = validator.validate(document)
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
            refreshPreviewData()
        case .failure(let failure):
            validationErrors = failure.errors
        }
    }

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

    private func clampedPreviewSize(for family: WidgetFamilyKind) -> CGSize {
        let base = family.previewSize
        let maxWidth: CGFloat = 320
        guard base.width > maxWidth else { return base }
        let scale = maxWidth / base.width
        return CGSize(width: maxWidth, height: base.height * scale)
    }

    private func saveChanges() {
        validationErrors = validator.validate(document)
        guard validationErrors.isEmpty else { return }
        store.upsert(document)
        WidgetCenter.shared.reloadAllTimelines()
        statusMessage = "Saved at \(Date().formatted(date: .omitted, time: .shortened))"
    }
}

private struct SchemaHelpSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Widget Families") {
                    Text("small, medium, large, extraLarge, accessoryCircular, accessoryRectangular, accessoryInline")
                        .font(.system(.caption, design: .monospaced))
                    Text("Add \"familyLayouts\": { \"small\": { ... }, \"accessoryCircular\": { ... } } to adapt one document across sizes.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Node Types") {
                    Text("Layout: vstack, hstack, zstack, grid (columns, spacing), spacer, divider")
                        .font(.system(.caption, design: .monospaced))
                    Text("Content: text, liveDate (targetDate, dateStyle: timer|relative|offset|time|date), symbol, image (imageURL, contentMode: fit|fill), badge, shape (shapeKind: circle|capsule|roundedRectangle|rectangle)")
                        .font(.system(.caption, design: .monospaced))
                    Text("Data: gauge, sparkline, chart (chartType: bar|line|area, valuesKey, labelsKey, showAxes)")
                        .font(.system(.caption, design: .monospaced))
                    Text("Interactive: button (action: refresh|toggleState|incrementState|setState|webhook), toggle (stateKey), or url on any node for Link")
                        .font(.system(.caption, design: .monospaced))
                }

                Section("Document Options") {
                    Text("widgetURL: Deep link URL when tapping the widget")
                        .font(.caption)
                    Text("entriesPath: Key path to array of timeline entries with optional \"date\" field")
                        .font(.caption)
                    Text("relevance: { \"score\": 80, \"durationMinutes\": 60 } for Smart Stack")
                        .font(.caption)
                }

                Section("Modifiers & Templates") {
                    Text("modifiers: padding, background, foregroundHex, cornerRadius, frame, font, weight, design, lineLimit, opacity, border, accentable (for Lock Screen tinting)")
                        .font(.system(.caption, design: .monospaced))
                    Text("Templates: {{key.path | fallback}}, {{state.myKey}}, {{date.time}}, {{date.short}}, {{countdown.2026-12-31}}")
                        .font(.system(.caption, design: .monospaced))
                }
            }
            .navigationTitle("Ficha JSON Schema")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
