import SwiftUI
import FichaCore
import WidgetKit

struct GalleryView: View {
    @Bindable var store: FichaStore
    var onAdded: (WidgetDocument) -> Void
    var onCustomize: (WidgetDocument) -> Void = { _ in }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var addedToast: String?
    @State private var searchText = ""
    @State private var selectedCategory: PresetCategory?
    @State private var selectedFamily: FamilyFilter = .all
    @State private var liquidGlassOnly = false

    /// Categories that actually have presets; excludes a sentinel `.all` case if the enum defines one.
    private static let catalogCategories: [PresetCategory] = PresetCategory.allCases.filter { category in
        FichaPresets.catalog.contains { $0.category == category }
    }

    private static let liquidGlassPresetIDs: Set<UUID> = Set(
        FichaPresets.catalog.compactMap { entry in
            let doc = entry.document
            if doc.background.type == .liquidGlass || nodeUsesLiquidGlass(doc.root) {
                return doc.id
            }
            if doc.familyLayouts?.values.contains(where: { nodeUsesLiquidGlass($0) }) == true {
                return doc.id
            }
            return nil
        }
    )

    private static func nodeUsesLiquidGlass(_ node: WidgetNode) -> Bool {
        if node.modifiers?.surface == .liquidGlass { return true }
        return node.children?.contains(where: { nodeUsesLiquidGlass($0) }) == true
    }

    private var filteredEntries: [PresetCatalogEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return FichaPresets.catalog.filter { entry in
            if let selectedCategory, entry.category != selectedCategory { return false }
            if liquidGlassOnly && !Self.liquidGlassPresetIDs.contains(entry.document.id) { return false }
            guard selectedFamily.matches(entry.document) else { return false }
            return query.isEmpty || entry.searchableText.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    filterBar

                    if filteredEntries.isEmpty {
                        ContentUnavailableView {
                            Label("No Presets Found", systemImage: "magnifyingglass")
                        } description: {
                            Text("Try another search, category, or widget family.")
                        } actions: {
                            Button("Clear Filters", systemImage: "arrow.counterclockwise", action: clearFilters)
                                .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 20)], spacing: 20) {
                            ForEach(filteredEntries) { entry in
                                PresetCard(
                                    entry: entry,
                                    preferredFamily: selectedFamily.preferredFamily(for: entry.document),
                                    onUse: { usePreset(entry.document) },
                                    onCustomize: { customizePreset(entry.document) }
                                )
                                .equatable()
                            }
                        }
                    }
                }
                .padding()
            }
            .frame(maxWidth: 1400)
            .frame(maxWidth: .infinity)
            .navigationTitle("Preset Gallery")
            .searchable(text: $searchText, prompt: "Search presets")
            .overlay(alignment: .bottom) {
                if let addedToast {
                    Text("Added \"\(addedToast)\"")
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .modifier(LiquidGlassCapsuleModifier())
                        .padding(.bottom, 12)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .accessibilityAddTraits(.isStaticText)
                }
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: addedToast)
            .task(id: addedToast) {
                // The toast previously stayed on screen forever; dismiss it after a short delay.
                guard let current = addedToast else { return }
                AccessibilityNotification.Announcement("Added \(current)").post()
                try? await Task.sleep(for: .seconds(2.5))
                if !Task.isCancelled { addedToast = nil }
            }
        }
    }

    // MARK: Filters

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                if #available(iOS 26.0, macOS 26.0, *) {
                    GlassEffectContainer(spacing: 8) {
                        categoryChipRow
                    }
                    .padding(.horizontal, 1)
                } else {
                    categoryChipRow
                        .padding(.horizontal, 1)
                }
            }
            .accessibilityLabel(Text("Preset categories"))

            Picker("Widget Family", selection: $selectedFamily) {
                ForEach(FamilyFilter.allCases) { filter in
                    Text(filter.title).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .accessibilityLabel(Text("Widget family filter"))
        }
    }

    private var categoryChipRow: some View {
        HStack(spacing: 8) {
            categoryChip(for: nil)
            Button {
                liquidGlassOnly.toggle()
            } label: {
                Label("Liquid Glass", systemImage: "sparkles")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .foregroundStyle(liquidGlassOnly ? Color.white : Color.primary)
                    .modifier(LiquidGlassChipModifier(isSelected: liquidGlassOnly))
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(liquidGlassOnly ? .isSelected : [])
            ForEach(Self.catalogCategories) { category in
                categoryChip(for: category)
            }
        }
    }

    private func categoryChip(for category: PresetCategory?) -> some View {
        let isSelected = selectedCategory == category
        let title = category?.title ?? "All"
        let systemImage = category?.systemImage ?? "square.grid.2x2"
        return Button {
            selectedCategory = category
        } label: {
            Label(title, systemImage: systemImage)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .modifier(LiquidGlassChipModifier(isSelected: isSelected))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func clearFilters() {
        searchText = ""
        selectedCategory = nil
        selectedFamily = .all
        liquidGlassOnly = false
    }

    // MARK: Actions

    private func makeCopy(of preset: WidgetDocument) -> WidgetDocument {
        var copy = preset
        copy.id = UUID()
        copy.name = "\(preset.name) Copy"
        store.upsert(copy)
        WidgetCenter.shared.reloadAllTimelines()
        return copy
    }

    private func usePreset(_ preset: WidgetDocument) {
        let copy = makeCopy(of: preset)
        addedToast = copy.name
        onAdded(copy)
    }

    private func customizePreset(_ preset: WidgetDocument) {
        let copy = makeCopy(of: preset)
        onCustomize(copy)
    }
}

private enum FamilyFilter: String, CaseIterable, Identifiable {
    case all
    case small
    case medium
    case large
    case lockScreen

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .small: "Small"
        case .medium: "Medium"
        case .large: "Large"
        case .lockScreen: "Lock Screen"
        }
    }

    func matches(_ document: WidgetDocument) -> Bool {
        switch self {
        case .all:
            return true
        case .small:
            return availableFamilies(for: document).contains(.small)
        case .medium:
            return availableFamilies(for: document).contains(.medium)
        case .large:
            return availableFamilies(for: document).contains(.large)
        case .lockScreen:
            return availableFamilies(for: document).contains { $0.isAccessory }
        }
    }

    func preferredFamily(for document: WidgetDocument) -> WidgetFamilyKind {
        let families = availableFamilies(for: document)
        switch self {
        case .all:
            return document.family
        case .small:
            return families.contains(.small) ? .small : document.family
        case .medium:
            return families.contains(.medium) ? .medium : document.family
        case .large:
            return families.contains(.large) ? .large : document.family
        case .lockScreen:
            return families.first { $0.isAccessory } ?? document.family
        }
    }
}

/// Every family a document can render: its primary family plus any `familyLayouts` overrides.
private func availableFamilies(for document: WidgetDocument) -> [WidgetFamilyKind] {
    var families: [WidgetFamilyKind] = [document.family]
    if let layouts = document.familyLayouts {
        for family in layouts.keys.sorted(by: { $0.rawValue < $1.rawValue })
        where !families.contains(family) {
            families.append(family)
        }
    }
    return families
}

private struct PresetCard: View, Equatable {
    let entry: PresetCatalogEntry
    let preferredFamily: WidgetFamilyKind
    let onUse: () -> Void
    let onCustomize: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var previewFamily: WidgetFamilyKind

    nonisolated static func == (lhs: PresetCard, rhs: PresetCard) -> Bool {
        lhs.entry.id == rhs.entry.id && lhs.preferredFamily == rhs.preferredFamily
    }

    private var preset: WidgetDocument { entry.document }
    private var families: [WidgetFamilyKind] { availableFamilies(for: preset) }

    private var sampleData: [String: Any] {
        var data = FichaTimelinePlanner.sampleData(for: preset)
        let stateValues = FichaStateStore.shared.allValues()
        if !stateValues.isEmpty {
            var mergedState = (data["state"] as? [String: Any]) ?? [:]
            for (key, value) in stateValues {
                mergedState[key] = value
            }
            data["state"] = mergedState
        }
        return data
    }

    init(
        entry: PresetCatalogEntry,
        preferredFamily: WidgetFamilyKind,
        onUse: @escaping () -> Void,
        onCustomize: @escaping () -> Void
    ) {
        self.entry = entry
        self.preferredFamily = preferredFamily
        self.onUse = onUse
        self.onCustomize = onCustomize
        self._previewFamily = State(initialValue: preferredFamily)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(preset.name)
                        .font(.headline)
                    if !entry.subtitle.isEmpty {
                        Text("\(entry.category.title) · \(entry.subtitle)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                    } else {
                        Text(entry.category.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text("\(families.map(\.displayName).joined(separator: ", ")) · Refresh \(preset.refreshMinutes)m")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                Spacer(minLength: 0)
                if families.count > 1 {
                    Picker("Preview Family", selection: $previewFamily) {
                        ForEach(families) { family in
                            Text(family.displayName).tag(family)
                        }
                    }
                    .pickerStyle(.menu)
                    .accessibilityLabel(Text("Preview family for \(preset.name)"))
                }
            }

            WidgetPreviewFrame(
                document: preset,
                family: previewFamily,
                data: sampleData
            )

            HStack(spacing: 8) {
                Button("Use Preset", systemImage: "plus.square.on.square", action: onUse)
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel(Text("Use \(preset.name) preset"))
                Button("Customize", systemImage: "slider.horizontal.3", action: onCustomize)
                    .buttonStyle(.bordered)
                    .accessibilityLabel(Text("Customize \(preset.name)"))
            }
            .controlSize(.small)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onChange(of: preferredFamily) { _, newFamily in
            previewFamily = newFamily
        }
    }
}
