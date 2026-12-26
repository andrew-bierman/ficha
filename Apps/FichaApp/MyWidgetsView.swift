import SwiftUI
import FichaCore
import WidgetKit

struct MyWidgetsView: View {
    @Bindable var store: FichaStore

    @State private var showingImportSheet = false
    @State private var importJSONText = ""
    @State private var importError: String?
    @State private var selectedDocument: WidgetDocument?

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedDocument) {
                ForEach(store.documents) { doc in
                    NavigationLink(value: doc) {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color(hex: doc.accentHex) ?? .accentColor)
                                .frame(width: 10, height: 36)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(doc.name)
                                    .font(.headline)
                                Text("\(doc.family.displayName) · Every \(doc.refreshMinutes)m")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .tag(doc)
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("My Widgets")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            let blank = WidgetDocument(
                                name: "New Widget",
                                family: .small,
                                refreshMinutes: 30,
                                accentHex: "#38BDF8",
                                background: .solid("#0F172A"),
                                root: WidgetNode(
                                    type: .vstack,
                                    spacing: 6,
                                    alignment: .leading,
                                    children: [
                                        WidgetNode(
                                            type: .text,
                                            text: "{{date.time}}",
                                            modifiers: WidgetNodeModifiers(foregroundHex: "#F8FAFC", font: .size(28), weight: .bold)
                                        ),
                                        WidgetNode(
                                            type: .text,
                                            text: "Custom Ficha",
                                            modifiers: WidgetNodeModifiers(foregroundHex: "#94A3B8", font: .size(13))
                                        )
                                    ],
                                    modifiers: WidgetNodeModifiers(padding: 14)
                                )
                            )
                            store.upsert(blank)
                            WidgetCenter.shared.reloadAllTimelines()
                        } label: {
                            Label("New Blank Widget", systemImage: "plus")
                        }

                        Button {
                            importJSONText = ""
                            importError = nil
                            showingImportSheet = true
                        } label: {
                            Label("Import JSON", systemImage: "square.and.arrow.down")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingImportSheet) {
                NavigationStack {
                    Form {
                        Section("Paste Widget JSON") {
                            TextEditor(text: $importJSONText)
                                .font(.system(.caption, design: .monospaced))
                                .frame(minHeight: 220)
                        }
                        if let importError {
                            Section {
                                Text(importError)
                                    .foregroundStyle(.red)
                                    .font(.caption)
                            }
                        }
                    }
                    .navigationTitle("Import JSON")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showingImportSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Import") {
                                do {
                                    _ = try store.importJSON(importJSONText)
                                    WidgetCenter.shared.reloadAllTimelines()
                                    showingImportSheet = false
                                } catch {
                                    importError = error.localizedDescription
                                }
                            }
                        }
                    }
                }
                .formPresentationSizing()
            }
        } detail: {
            if let selectedDocument {
                WidgetEditorView(store: store, document: selectedDocument)
                    .id(selectedDocument.id)
            } else {
                ContentUnavailableView(
                    "Select a Widget",
                    systemImage: "rectangle.stack",
                    description: Text("Choose a widget from the sidebar or create a new one.")
                )
            }
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        for index in offsets {
            let id = store.documents[index].id
            store.delete(id: id)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
