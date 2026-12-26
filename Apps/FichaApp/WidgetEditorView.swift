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
    @State private var statusMessage: String?
    @State private var showingExportSheet = false

    private let validator = FichaValidator()
    private let refreshOptions = [5, 15, 30, 60, 120, 360, 720, 1440]

    init(store: FichaStore, document: WidgetDocument) {
        self.store = store
        self._document = State(initialValue: document)
        self._accentColor = State(initialValue: Color(hex: document.accentHex) ?? .accentColor)
        let encoded = (try? store.exportJSON(document)) ?? "{}"
        self._jsonText = State(initialValue: encoded)
        self._sampleJSONText = State(initialValue: document.dataSource?.sampleJSON ?? "{\n  \"title\": \"Hello\"\n}")
    }

    var body: some View {
        Form {
            Section("Live Preview") {
                HStack {
                    Spacer()
                    FichaDocumentView(document: document, data: previewData)
                        .frame(
                            width: min(document.family.previewSize.width, 320),
                            height: min(document.family.previewSize.height, 320)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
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
                .onChange(of: document.family) { _, _ in syncDocumentToJSON() }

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
        .task {
            refreshPreviewData()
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
        if let data = sampleJSONText.data(using: .utf8),
           let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            previewData = dict
        } else {
            previewData = [:]
        }
    }

    private func saveChanges() {
        validationErrors = validator.validate(document)
        guard validationErrors.isEmpty else { return }
        store.upsert(document)
        WidgetCenter.shared.reloadAllTimelines()
        statusMessage = "Saved at \(Date().formatted(date: .omitted, time: .shortened))"
    }
}
