import SwiftUI
import Observation
import FichaCore
import WidgetKit
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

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
    @State private var searchText = ""
    @State private var familyFilter: WidgetFamilyKind?
    @State private var liquidGlassOnly = false
    #if os(iOS)
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic
    #endif

    private var hasActiveFilter: Bool {
        familyFilter != nil || liquidGlassOnly
    }

    private func computeAvailableFamilies() -> [WidgetFamilyKind] {
        var present: Set<WidgetFamilyKind> = []
        present.reserveCapacity(WidgetFamilyKind.allCases.count)
        for doc in store.documents {
            present.insert(doc.family)
            if let layouts = doc.familyLayouts {
                for family in layouts.keys {
                    present.insert(family)
                }
            }
            if present.count == WidgetFamilyKind.allCases.count {
                return WidgetFamilyKind.allCases
            }
        }
        return WidgetFamilyKind.allCases.filter { present.contains($0) }
    }

    /// The Mac has no Lock Screen, so its sizes are not offered as filters there.
    private func computeFilterFamilies() -> [WidgetFamilyKind] {
        #if os(macOS)
        computeAvailableFamilies().filter { !$0.isAccessory }
        #else
        computeAvailableFamilies()
        #endif
    }

    private func computeFilteredDocuments() -> [WidgetDocument] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let filterFamily = familyFilter
        let glassOnly = liquidGlassOnly
        if query.isEmpty, filterFamily == nil, !glassOnly {
            return store.documents
        }
        return store.documents.filter { doc in
            if let filterFamily, !Self.supportsFamily(doc, filterFamily) {
                return false
            }
            if glassOnly && doc.resolvedBackground.type != .liquidGlass {
                return false
            }
            guard !query.isEmpty else { return true }
            if doc.name.localizedCaseInsensitiveContains(query) { return true }
            if doc.family.displayName.localizedCaseInsensitiveContains(query) { return true }
            if let themeName = doc.theme?.name, themeName.localizedCaseInsensitiveContains(query) {
                return true
            }
            return false
        }
    }

    private nonisolated static func supportsFamily(_ doc: WidgetDocument, _ family: WidgetFamilyKind) -> Bool {
        doc.family == family || doc.familyLayouts?[family] != nil
    }

    fileprivate nonisolated static func supportedFamilyCount(for doc: WidgetDocument) -> Int {
        guard let layouts = doc.familyLayouts, !layouts.isEmpty else { return 1 }
        var count = 1
        for family in layouts.keys where family != doc.family {
            count += 1
        }
        return count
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

    @ViewBuilder
    private var splitView: some View {
        #if os(macOS)
        // Never a NavigationSplitView here: nested in the app's `.sidebarAdaptable` TabView, which is a split
        // view itself, the two resize each other until AppKit gives up and throws ("more Update Constraints in
        // Window passes than there are views"), which crashes when this tab is showing at launch. Its detail
        // column is also inset by the app sidebar's width a second time, leaving a wide gap beside the list.
        HSplitView {
            sidebar
                .frame(minWidth: 220, idealWidth: 260, maxWidth: 360, maxHeight: .infinity)
            detail
                .frame(minWidth: 380, maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle("My Widgets")
        #else
        NavigationSplitView(columnVisibility: $columnVisibility) {
            sidebar
                .navigationTitle("My Widgets")
                // Omit `max:` on iOS so fold-aligned poses on iPhone Duo can widen the sidebar to the fold.
                .navigationSplitViewColumnWidth(min: 240, ideal: 300)
        } detail: {
            detail
        }
        .navigationSplitViewStyle(.balanced)
        #endif
    }

    @ViewBuilder
    private var detail: some View {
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

    var body: some View {
        splitView
        #if os(iOS)
        .onChange(of: horizontalSizeClass) { _, newSizeClass in
            if newSizeClass == .regular, selectedID == nil {
                selectedID = store.documents.first?.id
            }
        }
        #endif
        .sheet(isPresented: $showingImportSheet) {
            WidgetImportSheet(store: store) { importedID in
                selectedID = importedID
            }
        }
    }

    // MARK: Sidebar

    private var sidebar: some View {
        let visibleDocuments = computeFilteredDocuments()
        let families = computeFilterFamilies()
        return List(selection: $selectedID) {
            ForEach(visibleDocuments) { doc in
                WidgetRow(document: doc)
                    .equatable()
                    .tag(doc.id)
                    .contextMenu {
                        Button("Duplicate", systemImage: "plus.square.on.square") {
                            duplicate(doc)
                        }
                        Button("Copy JSON", systemImage: "doc.on.doc") {
                            copyJSON(for: doc)
                        }
                        if Self.supportedFamilyCount(for: doc) < WidgetFamilyKind.allCases.count {
                            Button("Generate All 7 Sizes", systemImage: "square.grid.2x2.fill") {
                                expandAllSizes(doc)
                            }
                        }
                        Divider()
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            delete(ids: [doc.id])
                        }
                    }
            }
            .onDelete { offsets in
                delete(ids: offsets.map { visibleDocuments[$0].id })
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
            } else if visibleDocuments.isEmpty {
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
                if families.count > 1 || !store.documents.isEmpty {
                    Menu {
                        Button {
                            liquidGlassOnly.toggle()
                        } label: {
                            Label(
                                "Liquid Glass Only",
                                systemImage: liquidGlassOnly ? "checkmark.circle.fill" : "sparkles"
                            )
                        }
                        if families.count > 1 {
                            Divider()
                            Button {
                                familyFilter = nil
                            } label: {
                                Label("All Sizes", systemImage: familyFilter == nil ? "checkmark" : "square.grid.2x2")
                            }
                            ForEach(families) { family in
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
                        if hasActiveFilter {
                            Divider()
                            Button("Clear Filters", systemImage: "xmark.circle") {
                                familyFilter = nil
                                liquidGlassOnly = false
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
                showingImportSheet = true
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])
        } label: {
            Label("Add Widget", systemImage: "plus")
        }
        .accessibilityHint(Text("Create a Liquid Glass widget, blank widget, or import widget JSON"))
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

    private func copyJSON(for document: WidgetDocument) {
        guard let json = try? store.exportJSON(document) else { return }
        #if canImport(UIKit)
        UIPasteboard.general.string = json
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(json, forType: .string)
        #endif
        AccessibilityNotification.Announcement("Copied \(document.name) JSON to clipboard.").post()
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

private struct WidgetRow: View, Equatable {
    let document: WidgetDocument
    @ScaledMetric(relativeTo: .headline) private var barWidth: CGFloat = 10
    @ScaledMetric(relativeTo: .headline) private var barHeight: CGFloat = 36
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.document.id == rhs.document.id
            && lhs.document.name == rhs.document.name
            && lhs.document.family == rhs.document.family
            && lhs.document.refreshMinutes == rhs.document.refreshMinutes
            && lhs.document.resolvedAccentHex == rhs.document.resolvedAccentHex
            && lhs.document.resolvedBackground.type == rhs.document.resolvedBackground.type
            && lhs.document.theme?.name == rhs.document.theme?.name
            && MyWidgetsView.supportedFamilyCount(for: lhs.document)
                == MyWidgetsView.supportedFamilyCount(for: rhs.document)
    }

    var body: some View {
        let familyCount = MyWidgetsView.supportedFamilyCount(for: document)
        let isGlass = document.resolvedBackground.type == .liquidGlass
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
                    if isGlass {
                        Image(systemName: "sparkles")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }
                }
                Text(subtitleText(supportedFamilyCount: familyCount))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(accessibilitySummary(supportedFamilyCount: familyCount, isLiquidGlass: isGlass)))
    }

    private func subtitleText(supportedFamilyCount: Int) -> String {
        let sizePart = supportedFamilyCount > 1
            ? "\(document.family.displayName) +\(supportedFamilyCount - 1)"
            : document.family.displayName
        let base = "\(sizePart) · Every \(document.refreshMinutes)m"
        if let themeName = document.theme?.name, !themeName.isEmpty {
            return "\(base) · \(themeName)"
        }
        return base
    }

    private func accessibilitySummary(supportedFamilyCount: Int, isLiquidGlass: Bool) -> String {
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
