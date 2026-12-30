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
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    filterBar
                    resultSummaryBar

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
                                    preferredFamily: filter.selectedFamily.preferredFamily(for: entry.document),
                                    isLiquidGlass: catalogIndex.liquidGlassIDs.contains(entry.document.id),
                                    isInteractive: catalogIndex.interactiveIDs.contains(entry.document.id),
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
            ForEach(FichaFamilyFilter.allCases) { item in
                Text(compact ? item.shortTitle : item.title).tag(item)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .accessibilityLabel(Text("Widget family filter"))
    }

    private var resultSummaryBar: some View {
        HStack(spacing: 10) {
            Text(
                filter.hasActiveFilters
                    ? "Showing \(filteredEntries.count) of \(FichaPresets.catalog.count) presets"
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
                categoryChip(for: category)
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
        mergedSampleData(for: preset)
    }

    init(
        entry: PresetCatalogEntry,
        preferredFamily: WidgetFamilyKind,
        isLiquidGlass: Bool,
        isInteractive: Bool,
        onUse: @escaping (WidgetDocument) -> Void,
        onCustomize: @escaping (WidgetDocument) -> Void,
        onInspectAllSizes: @escaping () -> Void
    ) {
        self.entry = entry
        self.preferredFamily = preferredFamily
        self.isLiquidGlass = isLiquidGlass
        self.isInteractive = isInteractive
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

            HStack(spacing: 8) {
                Button("Use Preset", systemImage: "plus.square.on.square") {
                    onUse(effectiveDocument)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityLabel(Text("Use \(preset.name) preset"))

                Button("Customize", systemImage: "slider.horizontal.3") {
                    onCustomize(effectiveDocument)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel(Text("Customize \(preset.name)"))

                Spacer(minLength: 0)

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
            .controlSize(.small)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onChange(of: preferredFamily) { _, newFamily in
            previewFamily = newFamily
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

private enum GalleryPreviewAppearance: String, CaseIterable, Identifiable {
    case dark
    case light
    case standBy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dark: "Dark"
        case .light: "Light"
        case .standBy: "StandBy"
        }
    }

    var colorScheme: ColorScheme {
        switch self {
        case .dark, .standBy: .dark
        case .light: .light
        }
    }
}

/// Multi-family Widgetsmith-style preview sheet rendering every supported size of a preset
/// with live appearance (Dark/Light/StandBy), live theme switching, and sizing audit status.
private struct PresetAllSizesPreviewSheet: View {
    let entry: PresetCatalogEntry
    let onUse: (WidgetDocument) -> Void
    let onCustomize: (WidgetDocument) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var appearance: GalleryPreviewAppearance = .dark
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
        mergedSampleData(for: preset)
    }

    var body: some View {
        let auditFindings = FichaLayoutAuditor().audit(effectiveDocument)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if !entry.subtitle.isEmpty {
                        Text(entry.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 10) {
                        Picker("Appearance", selection: $appearance) {
                            ForEach(GalleryPreviewAppearance.allCases) { mode in
                                Text(mode.title).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                        .accessibilityLabel(Text("Preview appearance"))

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
                        .buttonStyle(.bordered)
                    }

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) {
                            auditStatusLabel(findingsCount: auditFindings.count)
                            Spacer(minLength: 0)
                            actionButtons
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            auditStatusLabel(findingsCount: auditFindings.count)
                            actionButtons
                        }
                    }

                    ForEach(families) { family in
                        let size = family.previewSize
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(family.displayName)
                                    .font(.headline)
                                Spacer(minLength: 0)
                                Text("\(Int(size.width)) × \(Int(size.height)) pt")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }

                            WidgetPreviewFrame(
                                document: effectiveDocument,
                                family: family,
                                data: sampleData,
                                maxWidth: family == .extraLarge ? 560 : 364,
                                colorScheme: appearance.colorScheme
                            )
                            .padding(14)
                            .frame(maxWidth: .infinity)
                            .background {
                                previewCanvasBackdrop
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(preset.name)
            .duoDisableVerticalToolbar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        dismiss()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func auditStatusLabel(findingsCount: Int) -> some View {
        if findingsCount == 0 {
            Label("All \(families.count) sizes pass sizing audit", systemImage: "checkmark.shield.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.green)
        } else {
            Label("\(findingsCount) sizing audit notes", systemImage: "exclamationmark.triangle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.orange)
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 8) {
            Button("Use Preset", systemImage: "plus.square.on.square") {
                onUse(effectiveDocument)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)

            Button("Customize", systemImage: "slider.horizontal.3") {
                onCustomize(effectiveDocument)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    @ViewBuilder
    private var previewCanvasBackdrop: some View {
        switch appearance {
        case .dark:
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.14, blue: 0.30),
                    Color(red: 0.22, green: 0.13, blue: 0.34),
                    Color(red: 0.07, green: 0.22, blue: 0.28)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .light:
            LinearGradient(
                colors: [
                    Color(red: 0.84, green: 0.90, blue: 0.98),
                    Color(red: 0.92, green: 0.88, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .standBy:
            LinearGradient(
                colors: [
                    Color(red: 0.01, green: 0.01, blue: 0.02),
                    Color(red: 0.09, green: 0.02, blue: 0.03),
                    Color(red: 0.01, green: 0.01, blue: 0.02)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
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

private func mergedSampleData(for preset: WidgetDocument) -> [String: Any] {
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
