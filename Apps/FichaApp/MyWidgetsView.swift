import SwiftUI
import Observation
import FichaCore
import WidgetKit

struct MyWidgetsView: View {
    @Bindable var store: FichaStore
    /// Selection is tracked by id (not by document value) so it survives edits, and is bound to the
    /// app-level `activeWidgetID` so Gallery Customize and the Customizer tab stay in sync.
    @Binding var selectedID: UUID?
    @State private var showingImportSheet = false
    @State private var importJSONText = ""
    @State private var importError: String?
    @State private var searchText = ""
    @State private var familyFilter: WidgetFamilyKind?
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var availableFamilies: [WidgetFamilyKind] {
        let present = Set(store.documents.map(\.family))
        return WidgetFamilyKind.allCases.filter { present.contains($0) }
    }

    private var filteredDocuments: [WidgetDocument] {
        store.documents.filter { doc in
            if let familyFilter, doc.family != familyFilter {
                return false
            }
            guard !trimmedQuery.isEmpty else { return true }
            if doc.name.localizedCaseInsensitiveContains(trimmedQuery) { return true }
            if doc.family.displayName.localizedCaseInsensitiveContains(trimmedQuery) { return true }
            if let themeName = doc.theme?.name, themeName.localizedCaseInsensitiveContains(trimmedQuery) {
                return true
            }
            return false
        }
    }

    init(store: FichaStore, selectedID: Binding<UUID?>) {
        self._store = Bindable(wrappedValue: store)
        self._selectedID = selectedID
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            sidebar
                .navigationTitle("My Widgets")
                #if os(iOS)
                // Omit `max:` on iOS so fold-aligned poses on iPhone Duo can widen the sidebar to the fold.
                .navigationSplitViewColumnWidth(min: 240, ideal: 300)
                #else
                .navigationSplitViewColumnWidth(min: 240, ideal: 300, max: 420)
                #endif
        } detail: {
            if let selectedID, let document = store.document(id: selectedID) {
                WidgetEditorView(store: store, document: document)
                    .id(document.id)
            } else {
                ContentUnavailableView(
                    "Select a Widget",
                    systemImage: "rectangle.stack",
                    description: Text("Choose a widget from the sidebar or create a new one.")
                )
            }
        }
        .navigationSplitViewStyle(.balanced)
        .sheet(isPresented: $showingImportSheet) { importSheet }
    }

    // MARK: Sidebar

    private var sidebar: some View {
        List(selection: $selectedID) {
            ForEach(filteredDocuments) { doc in
                WidgetRow(document: doc)
                    .tag(doc.id)
                    .contextMenu {
                        Button {
                            duplicate(doc)
                        } label: {
                            Label("Duplicate", systemImage: "plus.square.on.square")
                        }
                        Button(role: .destructive) {
                            delete(ids: [doc.id])
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
            .onDelete { offsets in
                let visible = filteredDocuments
                delete(ids: offsets.map { visible[$0].id })
            }
        }
        .searchable(text: $searchText, prompt: "Search widgets")
        #if os(macOS)
        .onDeleteCommand {
            if let selectedID { delete(ids: [selectedID]) }
        }
        #endif
        .overlay {
            if store.documents.isEmpty {
                ContentUnavailableView {
                    Label("No Widgets", systemImage: "rectangle.stack.badge.plus")
                } description: {
                    Text("Create a blank widget, import JSON, or restore the starter presets.")
                } actions: {
                    Button("New Blank Widget", action: addBlankWidget)
                        .buttonStyle(.borderedProminent)
                    Button("Restore Presets") {
                        store.restorePresets()
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                }
            } else if filteredDocuments.isEmpty {
                ContentUnavailableView {
                    Label("No Matching Widgets", systemImage: "magnifyingglass")
                } description: {
                    Text("No widgets match your current search or family filter.")
                } actions: {
                    Button("Clear Filters") {
                        searchText = ""
                        familyFilter = nil
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                if availableFamilies.count > 1 {
                    Menu {
                        Button {
                            familyFilter = nil
                        } label: {
                            Label("All Sizes", systemImage: familyFilter == nil ? "checkmark" : "square.grid.2x2")
                        }
                        Divider()
                        ForEach(availableFamilies) { family in
                            Button {
                                familyFilter = family
                            } label: {
                                Label(
                                    family.displayName,
                                    systemImage: familyFilter == family ? "checkmark" : "rectangle"
                                )
                            }
                        }
                    } label: {
                        Label(
                            familyFilter?.displayName ?? "Filter",
                            systemImage: familyFilter == nil
                                ? "line.3.horizontal.decrease.circle"
                                : "line.3.horizontal.decrease.circle.fill"
                        )
                    }
                    .accessibilityLabel("Filter by widget size")
                    .accessibilityValue(familyFilter?.displayName ?? "All Sizes")
                }
            }
            #if os(iOS) && compiler(>=6.4)
            if #available(iOS 27.0, *) {
                ToolbarItem(placement: .topBarPinnedTrailing) {
                    addWidgetMenu
                }
            } else {
                ToolbarItem(placement: .primaryAction) {
                    addWidgetMenu
                }
            }
            #else
            ToolbarItem(placement: .primaryAction) {
                addWidgetMenu
            }
            #endif
        }
    }

    private var addWidgetMenu: some View {
        Menu {
            Button("New Blank Widget", systemImage: "plus", action: addBlankWidget)
                .keyboardShortcut("n", modifiers: .command)

            Button("Import JSON", systemImage: "square.and.arrow.down") {
                importJSONText = ""
                importError = nil
                showingImportSheet = true
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])
        } label: {
            Label("Add Widget", systemImage: "plus")
        }
    }

    // MARK: Import

    private var importSheet: some View {
        NavigationStack {
            Form {
                Section("Paste Widget JSON") {
                    TextEditor(text: $importJSONText)
                        .font(.system(.caption, design: .monospaced))
                        .frame(minHeight: 220)
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                        .accessibilityLabel("Widget JSON")

                    PasteButton(payloadType: String.self) { strings in
                        if let pasted = strings.first {
                            importJSONText = pasted
                            importError = nil
                        }
                    }
                }
                if let importError {
                    Section {
                        Label(importError, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Import JSON")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS) && compiler(>=6.4)
                if #available(iOS 27.0, *) {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", systemImage: "xmark") { showingImportSheet = false }
                            .keyboardShortcut(.cancelAction)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Import", systemImage: "square.and.arrow.down", action: importJSON)
                            .disabled(importJSONText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            .keyboardShortcut(.defaultAction)
                    }
                } else {
                    importSheetFallbackToolbar
                }
                #else
                importSheetFallbackToolbar
                #endif
            }
        }
        .formPresentationSizing()
    }

    @ToolbarContentBuilder
    private var importSheetFallbackToolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel", systemImage: "xmark") { showingImportSheet = false }
                .keyboardShortcut(.cancelAction)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Import", systemImage: "square.and.arrow.down", action: importJSON)
                .disabled(importJSONText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .keyboardShortcut(.defaultAction)
        }
    }

    private func importJSON() {
        do {
            let document = try store.importJSON(importJSONText)
            WidgetCenter.shared.reloadAllTimelines()
            selectedID = document.id
            showingImportSheet = false
        } catch {
            importError = error.localizedDescription
        }
    }

    // MARK: Actions

    private func addBlankWidget() {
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
        selectedID = blank.id
    }

    private func duplicate(_ document: WidgetDocument) {
        var copy = document
        copy.id = UUID()
        copy.name = "\(document.name) Copy"
        store.upsert(copy)
        WidgetCenter.shared.reloadAllTimelines()
        selectedID = copy.id
    }

    private func delete(ids: [UUID]) {
        for id in ids {
            store.delete(id: id)
        }
        if let selectedID, ids.contains(selectedID) {
            self.selectedID = nil
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}

private struct WidgetRow: View {
    let document: WidgetDocument
    @ScaledMetric(relativeTo: .headline) private var barHeight: CGFloat = 36
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(hex: document.resolvedAccentHex) ?? .accentColor)
                .frame(width: 10, height: barHeight)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(document.name)
                    .font(.headline)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                Text(subtitleText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var subtitleText: String {
        let base = "\(document.family.displayName) · Every \(document.refreshMinutes)m"
        if let themeName = document.theme?.name, !themeName.isEmpty {
            return "\(base) · \(themeName)"
        }
        return base
    }
}
