import SwiftUI
import FichaCore
import WidgetKit

struct GalleryView: View {
    @Bindable var store: FichaStore
    var onAdded: (WidgetDocument) -> Void
    var onCustomize: (WidgetDocument) -> Void = { _ in }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var addedToast: String?
    @State private var filter = FichaCatalogFilter()
    @State private var allSizesEntry: PresetCatalogEntry?
    @State private var showingGlassShowcase = false

    private let catalogIndex = FichaCatalogIndex.shared

    private var filteredEntries: [PresetCatalogEntry] {
        filter.filter(FichaPresets.catalog, index: catalogIndex)
    }

    var body: some View {
        let entries = filteredEntries
        let sharedStateValues = FichaStateStore.shared.allValues()
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    filterBar
                    resultSummaryBar(filteredCount: entries.count)

                    if entries.isEmpty {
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
                            ForEach(entries) { entry in
                                PresetCard(
                                    entry: entry,
                                    preferredFamily: filter.selectedFamily.preferredFamily(for: entry.document),
                                    isLiquidGlass: catalogIndex.liquidGlassIDs.contains(entry.document.id),
                                    isInteractive: catalogIndex.interactiveIDs.contains(entry.document.id),
                                    sharedStateValues: sharedStateValues,
                                    onUse: { document in usePreset(document) },
                                    onCustomize: { document in customizePreset(document) },
                                    onInspectAllSizes: { allSizesEntry = entry }
                                )
                            }
                        }
                    }
                }
                .padding()
            }
            .frame(maxWidth: 1400)
            .frame(maxWidth: .infinity)
            .navigationTitle("Preset Gallery")
            .searchable(text: $filter.searchText, prompt: "Search presets")
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Showcase", systemImage: "sparkles.rectangle.stack") {
                        showingGlassShowcase = true
                    }
                    .accessibilityHint(Text("Preview the curated Liquid Glass and StandBy widget showcase"))
                }
            }
            .sheet(isPresented: $showingGlassShowcase) {
                LiquidGlassShowcaseSheet()
                    .formPresentationSizing()
            }
            .sheet(item: $allSizesEntry) { entry in
                PresetAllSizesPreviewSheet(
                    entry: entry,
                    sharedStateValues: sharedStateValues,
                    onUse: { document in
                        usePreset(document)
                        allSizesEntry = nil
                    },
                    onCustomize: { document in
                        customizePreset(document)
                        allSizesEntry = nil
                    }
                )
                .formPresentationSizing()
            }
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
                // Dismiss confirmation toast automatically after a short readable delay.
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

            ViewThatFits(in: .horizontal) {
                familyPicker(compact: false)
                familyPicker(compact: true)
            }
        }
    }

    private func familyPicker(compact: Bool) -> some View {
        Picker("Widget Family", selection: $filter.selectedFamily) {
            ForEach(FichaFamilyFilter.offered) { item in
                Text(compact ? item.shortTitle : item.title).tag(item)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .accessibilityLabel(Text("Widget family filter"))
    }

    private func resultSummaryBar(filteredCount: Int) -> some View {
        HStack(spacing: 10) {
            Text(
                filter.hasActiveFilters
                    ? "Showing \(filteredCount) of \(FichaPresets.catalog.count) presets"
                    : "\(FichaPresets.catalog.count) presets · \(catalogIndex.liquidGlassIDs.count) Liquid Glass · \(catalogIndex.multiFamilyIDs.count) multi-size"
            )
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .monospacedDigit()

            Spacer(minLength: 0)

            Menu {
                ForEach(FichaCatalogSortOrder.allCases) { order in
                    Button(order.title, systemImage: filter.sortOrder == order ? "checkmark.circle.fill" : order.systemImage) {
                        filter.sortOrder = order
                    }
                }
            } label: {
                Label(filter.sortOrder.title, systemImage: "arrow.up.arrow.down")
                    .font(.caption.weight(.semibold))
            }
            .accessibilityLabel(Text("Sort presets: \(filter.sortOrder.title)"))

            if filter.hasActiveFilters {
                Button("Clear Filters", systemImage: "arrow.counterclockwise", action: clearFilters)
                    .font(.caption.weight(.semibold))
                    .buttonStyle(.borderless)
            }
        }
    }

    private var categoryChipRow: some View {
        HStack(spacing: 8) {
            categoryChip(for: nil)
            toggleChip(
                title: "Liquid Glass (\(catalogIndex.liquidGlassIDs.count))",
                systemImage: "sparkles",
                isSelected: filter.liquidGlassOnly
            ) {
                filter.liquidGlassOnly.toggle()
            }
            toggleChip(
                title: "Interactive (\(catalogIndex.interactiveIDs.count))",
                systemImage: "hand.tap.fill",
                isSelected: filter.interactiveOnly
            ) {
                filter.interactiveOnly.toggle()
            }
            ForEach(catalogIndex.categoriesWithPresets) { category in
                #if os(macOS)
                if category != .lockScreenStandBy {
                    categoryChip(for: category)
                }
                #else
                categoryChip(for: category)
                #endif
            }
        }
    }

    private func toggleChip(
        title: String,
        systemImage: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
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

    private func categoryChip(for category: PresetCategory?) -> some View {
        let isSelected = filter.selectedCategory == category
        let title = category?.title ?? "All"
        let systemImage = category?.systemImage ?? "square.grid.2x2"
        return toggleChip(title: title, systemImage: systemImage, isSelected: isSelected) {
            filter.selectedCategory = category
        }
    }

    private func clearFilters() {
        filter.reset()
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

private struct PresetCard: View {
    let entry: PresetCatalogEntry
    let preferredFamily: WidgetFamilyKind
    let isLiquidGlass: Bool
    let isInteractive: Bool
    let sharedStateValues: [String: Any]
    let onUse: (WidgetDocument) -> Void
    let onCustomize: (WidgetDocument) -> Void
    let onInspectAllSizes: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var previewFamily: WidgetFamilyKind
    @State private var previewTheme: WidgetTheme?

    private var preset: WidgetDocument { entry.document }
    private var families: [WidgetFamilyKind] { FichaTimelinePlanner.supportedFamilies(for: preset) }

    private var effectiveDocument: WidgetDocument {
        guard let previewTheme else { return preset }
        var themed = preset
        themed.theme = previewTheme
        return themed
    }

    private var sampleData: [String: Any] {
        mergedGallerySampleData(for: preset, stateValues: sharedStateValues)
    }

    init(
        entry: PresetCatalogEntry,
        preferredFamily: WidgetFamilyKind,
        isLiquidGlass: Bool,
        isInteractive: Bool,
        sharedStateValues: [String: Any],
        onUse: @escaping (WidgetDocument) -> Void,
        onCustomize: @escaping (WidgetDocument) -> Void,
        onInspectAllSizes: @escaping () -> Void
    ) {
        self.entry = entry
        self.preferredFamily = preferredFamily
        self.isLiquidGlass = isLiquidGlass
        self.isInteractive = isInteractive
        self.sharedStateValues = sharedStateValues
        self.onUse = onUse
        self.onCustomize = onCustomize
        self.onInspectAllSizes = onInspectAllSizes
        self._previewFamily = State(initialValue: preferredFamily)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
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
                    if isLiquidGlass || isInteractive {
                        HStack(spacing: 6) {
                            if isLiquidGlass {
                                capabilityPill("Liquid Glass", systemImage: "sparkles")
                            }
                            if isInteractive {
                                capabilityPill("Interactive", systemImage: "hand.tap.fill")
                            }
                        }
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
                document: effectiveDocument,
                family: previewFamily,
                data: sampleData
            )

            // Full labels where they fit; on narrow screens the secondary actions shrink to icons
            // so the primary buttons are never squeezed into wrapped, truncated text.
            ViewThatFits(in: .horizontal) {
                actionRow(compact: false)
                actionRow(compact: true)
            }
            .controlSize(.small)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onChange(of: preferredFamily) { _, newFamily in
            previewFamily = newFamily
        }
    }

    private func actionRow(compact: Bool) -> some View {
        HStack(spacing: 8) {
            Button("Use Preset", systemImage: "plus.square.on.square") {
                onUse(effectiveDocument)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityLabel(Text("Use \(preset.name) preset"))
            .fixedSize()

            Button("Customize", systemImage: "slider.horizontal.3") {
                onCustomize(effectiveDocument)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(Text("Customize \(preset.name)"))
            .fixedSize()

            Spacer(minLength: 0)

            Group {
                if families.count > 1 {
                    Button("All Sizes", systemImage: "rectangle.3.group", action: onInspectAllSizes)
                        .buttonStyle(.bordered)
                        .accessibilityLabel(Text("Preview all \(families.count) sizes of \(preset.name)"))
                }

                Menu {
                    Button("Original Style", systemImage: previewTheme == nil ? "checkmark.circle.fill" : "arrow.uturn.backward") {
                        previewTheme = nil
                    }
                    Divider()
                    ForEach(FichaThemes.all) { theme in
                        Button(theme.name, systemImage: previewTheme?.id == theme.id ? "checkmark.circle.fill" : "paintpalette") {
                            previewTheme = theme
                        }
                    }
                } label: {
                    Label(previewTheme?.name ?? "Theme", systemImage: "paintpalette")
                }
                .accessibilityLabel(Text("Preview theme for \(preset.name)"))
            }
            .labelStyle(SecondaryActionLabelStyle(compact: compact))
            .fixedSize()
        }
    }

    private func capabilityPill(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .foregroundStyle(.secondary)
            .background(Color.secondary.opacity(0.14), in: Capsule())
    }
}

private struct SecondaryActionLabelStyle: LabelStyle {
    let compact: Bool

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
            if !compact {
                configuration.title
            }
        }
    }
}

private struct LiquidGlassShowcaseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var backdrop: FichaCollageBackdrop = .wallpaper
    @State private var isDarkAppearance = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    Picker("Backdrop", selection: $backdrop) {
                        Text("Wallpaper").tag(FichaCollageBackdrop.wallpaper)
                        Text("StandBy").tag(FichaCollageBackdrop.standBy)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .accessibilityLabel(Text("Showcase backdrop"))

                    if backdrop == .wallpaper {
                        Picker("Appearance", selection: $isDarkAppearance) {
                            Text("Dark").tag(true)
                            Text("Light").tag(false)
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                        .frame(maxWidth: 160)
                        .accessibilityLabel(Text("Showcase appearance"))
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)

                ScrollView([.horizontal, .vertical]) {
                    FichaLiquidGlassCollageView(
                        colorScheme: isDarkAppearance ? .dark : .light,
                        backdrop: backdrop
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .padding()
                }
            }
            .navigationTitle("Liquid Glass Showcase")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .duoDisableVerticalToolbar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        dismiss()
                    }
                    .keyboardShortcut(.defaultAction)
                }
            }
        }
    }
}
