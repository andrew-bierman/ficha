import SwiftUI
import Observation
import FichaCore
import WidgetKit

struct MyWidgetsView: View {
    @Bindable var store: FichaStore
    /// Selection is tracked by id (not by document value) so it survives edits, and is bound to the
    /// app-level `activeWidgetID` so Gallery Customize and the Customizer tab stay in sync.
    @Binding var selectedID: UUID?
    private let onUnsavedChangesChange: (UUID, Bool) -> Void
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    @State private var showingImportSheet = false
    @State private var importJSONText = ""
    @State private var importOverwriteExisting = true
    @State private var importError: String?
    @State private var searchText = ""
    @State private var familyFilter: WidgetFamilyKind?
    @State private var liquidGlassOnly = false
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hasActiveFilter: Bool {
        familyFilter != nil || liquidGlassOnly
    }

    private var availableFamilies: [WidgetFamilyKind] {
        let present = Set(store.documents.flatMap { FichaTimelinePlanner.supportedFamilies(for: $0) })
        return WidgetFamilyKind.allCases.filter { present.contains($0) }
    }

    private var filteredDocuments: [WidgetDocument] {
        store.documents.filter { doc in
            if let familyFilter, !FichaTimelinePlanner.supportedFamilies(for: doc).contains(familyFilter) {
                return false
            }
            if liquidGlassOnly && doc.resolvedBackground.type != .liquidGlass {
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

    init(
        store: FichaStore,
        selectedID: Binding<UUID?>,
        onUnsavedChangesChange: @escaping (UUID, Bool) -> Void = { _, _ in }
    ) {
        self._store = Bindable(wrappedValue: store)
        self._selectedID = selectedID
        self.onUnsavedChangesChange = onUnsavedChangesChange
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
                WidgetEditorView(store: store, document: document) { hasUnsavedChanges in
                    onUnsavedChangesChange(document.id, hasUnsavedChanges)
                }
                    .id(document.id)
            } else {
                ContentUnavailableView {
                    Label("Select a Widget", systemImage: "rectangle.stack")
                } description: {
                    Text("Choose a widget from the sidebar or create a new one.")
                } actions: {
                    Button("New Blank Widget", systemImage: "plus", action: addBlankWidget)
                        .buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        #if os(iOS)
        .onChange(of: horizontalSizeClass) { _, newSizeClass in
            if newSizeClass == .regular, selectedID == nil {
                selectedID = store.documents.first?.id
            }
        }
        #endif
        .sheet(isPresented: $showingImportSheet) { importSheet }
    }

    // MARK: Sidebar

    private var sidebar: some View {
        List(selection: $selectedID) {
            ForEach(filteredDocuments) { doc in
                WidgetRow(document: doc)
                    .tag(doc.id)
                    .contextMenu {
                        Button("Duplicate", systemImage: "plus.square.on.square") {
                            duplicate(doc)
                        }
                        if FichaTimelinePlanner.supportedFamilies(for: doc).count < WidgetFamilyKind.allCases.count {
                            Button("Generate All 7 Sizes", systemImage: "square.grid.2x2.fill") {
                                expandAllSizes(doc)
                            }
                        }
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            delete(ids: [doc.id])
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
                    Button("New Blank Widget", systemImage: "plus", action: addBlankWidget)
                        .buttonStyle(.borderedProminent)
                    Button("Restore Presets", systemImage: "arrow.counterclockwise") {
                        store.restorePresets()
                        WidgetCenter.shared.reloadAllTimelines()
                        AccessibilityNotification.Announcement("Default presets restored.").post()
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
                        liquidGlassOnly = false
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                if availableFamilies.count > 1 || !store.documents.isEmpty {
                    Menu {
                        Button {
                            liquidGlassOnly.toggle()
                        } label: {
                            Label(
                                "Liquid Glass Only",
                                systemImage: liquidGlassOnly ? "checkmark.circle.fill" : "sparkles"
                            )
                        }
                        if availableFamilies.count > 1 {
                            Divider()
                            Button {
                                familyFilter = nil
                            } label: {
                                Label("All Sizes", systemImage: familyFilter == nil ? "checkmark" : "square.grid.2x2")
                            }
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
                        }
                    } label: {
                        Label(
                            filterButtonTitle,
                            systemImage: hasActiveFilter
                                ? "line.3.horizontal.decrease.circle.fill"
                                : "line.3.horizontal.decrease.circle"
                        )
                    }
                    .accessibilityLabel("Filter widgets")
                    .accessibilityValue(filterButtonTitle)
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

    private var filterButtonTitle: String {
        switch (familyFilter, liquidGlassOnly) {
        case (let family?, true): return "\(family.displayName) · Glass"
        case (let family?, false): return family.displayName
        case (nil, true): return "Liquid Glass"
        case (nil, false): return "Filter"
        }
    }

    private var addWidgetMenu: some View {
        Menu {
            Button("New Liquid Glass Widget", systemImage: "sparkles", action: addLiquidGlassWidget)
                .keyboardShortcut("g", modifiers: [.command, .shift])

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
        .accessibilityHint(Text("Create a Liquid Glass widget, blank widget, or import widget JSON"))
    }

    // MARK: Import

    private var importSheet: some View {
        let isPackPayload = FichaCatalogPackCodec.looksLikePackJSON(importJSONText)
        let decodedPack: FichaCatalogPack? = isPackPayload ? (try? FichaCatalogPackCodec().decode(importJSONText)) : nil
        return NavigationStack {
            Form {
                Section("Paste Widget or Pack JSON") {
                    TextEditor(text: $importJSONText)
                        .font(.system(.caption, design: .monospaced))
                        .frame(minHeight: 220)
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                        .accessibilityLabel(Text("Widget or pack JSON"))
                        .accessibilityHint(Text("Paste a Ficha widget JSON document or a .ficha-pack.json catalog pack"))

                    PasteButton(payloadType: String.self) { strings in
                        if let pasted = strings.first {
                            importJSONText = pasted
                            importError = nil
                        }
                    }
                    .accessibilityHint(Text("Pastes widget or pack JSON from the clipboard"))
                }
                if isPackPayload {
                    Section("Catalog Pack") {
                        if let decodedPack {
                            let preflight = FichaCatalogPackCodec().preflight(decodedPack)
                            LabeledContent("Pack", value: decodedPack.name)
                            LabeledContent(
                                "Contents",
                                value: "\(decodedPack.documents.count) widgets · \(decodedPack.themes.count) themes"
                            )
                            LabeledContent("Sizing Health") {
                                if preflight.isProductionReady {
                                    Label("Production Ready", systemImage: "checkmark.seal.fill")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(.green)
                                } else {
                                    Label(
                                        "\(preflight.layoutReport.errorCount)E · \(preflight.layoutReport.warningCount)W",
                                        systemImage: "exclamationmark.triangle.fill"
                                    )
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(preflight.layoutReport.errorCount > 0 ? .red : .orange)
                                    .monospacedDigit()
                                }
                            }
                        } else {
                            Text("Detected .ficha-pack.json bundle. Tap Import to validate.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Toggle("Overwrite Existing Widgets", isOn: $importOverwriteExisting)
                    }
                }
                if let importError {
                    Section {
                        Label(importError, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                            .font(.footnote)
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(Text("Import error: \(importError)"))
                    }
                }
            }
            .formStyle(.grouped)
            #if os(iOS)
            .scrollDismissesKeyboard(.interactively)
            #endif
            .navigationTitle(isPackPayload ? "Import Pack" : "Import JSON")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { showingImportSheet = false }
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(
                        isPackPayload ? "Import Pack" : "Import",
                        systemImage: "square.and.arrow.down",
                        action: importJSON
                    )
                    .disabled(importJSONText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .keyboardShortcut(.defaultAction)
                }
            }
            .duoDisableVerticalToolbar()
            .task(id: importError) {
                guard let importError else { return }
                AccessibilityNotification.Announcement("Import error: \(importError)").post()
            }
        }
        .formPresentationSizing()
    }

    private func importJSON() {
        do {
            if FichaCatalogPackCodec.looksLikePackJSON(importJSONText) {
                let summary = try FichaCatalogPackCodec().importPack(
                    importJSONText,
                    into: store,
                    themeStore: FichaThemeStore(),
                    overwriteExisting: importOverwriteExisting
                )
                WidgetCenter.shared.reloadAllTimelines()
                if let firstID = summary.importedDocumentIDs.first {
                    selectedID = firstID
                }
                let importedCount = summary.importedDocumentIDs.count
                AccessibilityNotification.Announcement(
                    "Imported \(importedCount) \(importedCount == 1 ? "widget" : "widgets") from \(summary.packName)."
                ).post()
                showingImportSheet = false
            } else {
                let document = try store.importJSON(importJSONText)
                WidgetCenter.shared.reloadAllTimelines()
                selectedID = document.id
                showingImportSheet = false
            }
        } catch {
            importError = error.localizedDescription
        }
    }

    // MARK: Actions

    private func addLiquidGlassWidget() {
        let glassWidget = WidgetDocument(
            name: "Liquid Glass Studio",
            family: .small,
            refreshMinutes: 30,
            accentHex: "#38BDF8",
            background: .liquidGlass,
            root: WidgetNode(
                type: .vstack,
                spacing: 8,
                alignment: .leading,
                children: [
                    WidgetNode(
                        type: .hstack,
                        spacing: 5,
                        alignment: .center,
                        children: [
                            WidgetNode(
                                type: .symbol,
                                systemName: "sparkles",
                                modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", font: .size(12), weight: .semibold, accentable: true)
                            ),
                            WidgetNode(
                                type: .text,
                                text: "{{date.greeting}}",
                                modifiers: WidgetNodeModifiers(foregroundHex: "#E2E8F0", font: .size(12), weight: .semibold, design: .rounded, lineLimit: 1)
                            )
                        ]
                    ),
                    WidgetNode(
                        type: .text,
                        text: "{{date.time}}",
                        modifiers: WidgetNodeModifiers(foregroundHex: "#FFFFFF", font: .size(30), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)
                    ),
                    WidgetNode(type: .spacer),
                    WidgetNode(
                        type: .hstack,
                        spacing: 6,
                        alignment: .center,
                        children: [
                            WidgetNode(
                                type: .text,
                                text: "{{date.weekday}} · {{date.month}} {{date.day}}",
                                modifiers: WidgetNodeModifiers(foregroundHex: "#F8FAFC", font: .size(11), weight: .medium, design: .rounded, lineLimit: 1)
                            )
                        ],
                        modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12)
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            ),
            familyLayouts: [
                .medium: WidgetNode(
                    type: .hstack,
                    spacing: 14,
                    alignment: .center,
                    children: [
                        WidgetNode(
                            type: .vstack,
                            spacing: 6,
                            alignment: .leading,
                            children: [
                                WidgetNode(
                                    type: .text,
                                    text: "{{date.greeting}}",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", font: .size(13), weight: .semibold, design: .rounded, lineLimit: 1, accentable: true)
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{date.time}}",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#FFFFFF", font: .size(38), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{date.weekday}}, {{date.month}} {{date.day}}",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#CBD5E1", font: .size(12), weight: .medium, lineLimit: 1)
                                )
                            ]
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .vstack,
                            spacing: 6,
                            alignment: .center,
                            children: [
                                WidgetNode(
                                    type: .symbol,
                                    systemName: "sun.horizon.fill",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", font: .size(20), weight: .semibold, accentable: true)
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{date.dayPercent}}%",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#FFFFFF", font: .size(15), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "Day Elapsed",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#94A3B8", font: .size(10), weight: .medium, lineLimit: 1)
                                )
                            ],
                            modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 16)
                        )
                    ],
                    modifiers: WidgetNodeModifiers(padding: 16)
                )
            ]
        )
        store.upsert(glassWidget)
        WidgetCenter.shared.reloadAllTimelines()
        selectedID = glassWidget.id
    }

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

    private func expandAllSizes(_ document: WidgetDocument) {
        let expanded = FichaFamilyLayoutAdapter.expanding(document, overwriteExisting: false)
        store.upsert(expanded)
        WidgetCenter.shared.reloadAllTimelines()
        selectedID = expanded.id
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
    @ScaledMetric(relativeTo: .headline) private var barWidth: CGFloat = 10
    @ScaledMetric(relativeTo: .headline) private var barHeight: CGFloat = 36
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 12) {
            Capsule(style: .continuous)
                .fill(Color(hex: document.resolvedAccentHex) ?? .accentColor)
                .frame(width: min(barWidth, 14), height: barHeight)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(document.name)
                        .font(.headline)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                    if isLiquidGlass {
                        Image(systemName: "sparkles")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }
                }
                Text(subtitleText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(accessibilitySummary))
    }

    private var isLiquidGlass: Bool {
        document.resolvedBackground.type == .liquidGlass
    }

    private var supportedFamilyCount: Int {
        FichaTimelinePlanner.supportedFamilies(for: document).count
    }

    private var subtitleText: String {
        let sizePart = supportedFamilyCount > 1
            ? "\(document.family.displayName) +\(supportedFamilyCount - 1)"
            : document.family.displayName
        let base = "\(sizePart) · Every \(document.refreshMinutes)m"
        if let themeName = document.theme?.name, !themeName.isEmpty {
            return "\(base) · \(themeName)"
        }
        return base
    }

    private var accessibilitySummary: String {
        let minutes = document.refreshMinutes
        let refreshText = minutes == 1 ? "refreshes every minute" : "refreshes every \(minutes) minutes"
        var parts = [document.name, document.family.displayName]
        if supportedFamilyCount > 1 {
            parts.append("\(supportedFamilyCount) supported sizes")
        }
        if isLiquidGlass {
            parts.append("Liquid Glass")
        }
        parts.append(refreshText)
        if let themeName = document.theme?.name, !themeName.isEmpty {
            parts.append("\(themeName) theme")
        }
        return parts.joined(separator: ", ")
    }
}
