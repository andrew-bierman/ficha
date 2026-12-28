import SwiftUI
import FichaCore
import WidgetKit

struct GalleryView: View {
    @Bindable var store: FichaStore
    var onAdded: () -> Void
    var onCustomize: (WidgetDocument) -> Void = { _ in }

    @State private var addedToast: String?
    @State private var searchText = ""
    @State private var selectedCategory: GalleryCategory?
    @State private var selectedFamily: FamilyFilter = .all

    private var filteredEntries: [GalleryEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return galleryEntries.filter { entry in
            let matchesCategory = selectedCategory == nil || entry.category == selectedCategory
            let matchesFamily = selectedFamily.matches(entry.document)
            let matchesSearch: Bool
            if query.isEmpty {
                matchesSearch = true
            } else {
                let haystack = [entry.document.name, entry.subtitle, entry.category.title]
                    + entry.tags
                matchesSearch = haystack.contains { $0.localizedCaseInsensitiveContains(query) }
            }
            return matchesCategory && matchesFamily && matchesSearch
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
                                    onUse: { usePreset(entry.document) },
                                    onCustomize: { customizePreset(entry.document) }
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
            .searchable(text: $searchText, prompt: "Search presets")
            .overlay(alignment: .bottom) {
                if let addedToast {
                    Text("Added \"\(addedToast)\"")
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.bottom, 12)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .accessibilityAddTraits(.isStaticText)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: addedToast)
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
                HStack(spacing: 8) {
                    categoryChip(for: nil)
                    ForEach(GalleryCategory.allCases) { category in
                        categoryChip(for: category)
                    }
                }
                .padding(.horizontal, 1)
            }
            .accessibilityLabel(Text("Preset categories"))

            Picker("Widget Family", selection: $selectedFamily) {
                ForEach(FamilyFilter.allCases) { filter in
                    Text(filter.title).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .duoHorizontalAxisBehavior()
            .accessibilityLabel(Text("Widget family filter"))
        }
    }

    private func categoryChip(for category: GalleryCategory?) -> some View {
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
                .background(
                    isSelected ? Color.accentColor : Color.secondary.opacity(0.14),
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func clearFilters() {
        searchText = ""
        selectedCategory = nil
        selectedFamily = .all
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
        onAdded()
    }

    private func customizePreset(_ preset: WidgetDocument) {
        let copy = makeCopy(of: preset)
        onCustomize(copy)
    }
}

// MARK: - Temporary catalog adapters

// Until FichaCore's PresetCatalogEntry/PresetCategory lands, derive gallery metadata from `FichaPresets.all`
// so the gallery upgrades can compile and land independently. Replace with FichaPresets.catalog once available.

private enum GalleryCategory: String, CaseIterable, Identifiable {
    case clocks
    case countdowns
    case habits
    case launchers
    case developer
    case weather
    case finance
    case notesPhotos
    case lockScreen

    var id: String { rawValue }

    var title: String {
        switch self {
        case .clocks: "Clocks & Time"
        case .countdowns: "Countdowns & Progress"
        case .habits: "Habits & Checklists"
        case .launchers: "Launchers & Smart Home"
        case .developer: "Developer & API"
        case .weather: "Weather & Environment"
        case .finance: "Finance & Markets"
        case .notesPhotos: "Quotes, Notes & Photos"
        case .lockScreen: "Lock Screen & StandBy"
        }
    }

    var systemImage: String {
        switch self {
        case .clocks: "clock.fill"
        case .countdowns: "timer"
        case .habits: "checklist"
        case .launchers: "square.grid.2x2.fill"
        case .developer: "chevron.left.forwardslash.chevron.right"
        case .weather: "cloud.sun.fill"
        case .finance: "chart.line.uptrend.xyaxis"
        case .notesPhotos: "quote.bubble.fill"
        case .lockScreen: "lock.fill"
        }
    }
}

private struct GalleryEntry: Identifiable {
    let id: UUID
    let document: WidgetDocument
    let category: GalleryCategory
    let subtitle: String
    let tags: [String]
}

private let galleryEntries: [GalleryEntry] = FichaPresets.all.map(makeGalleryEntry)

private func makeGalleryEntry(for document: WidgetDocument) -> GalleryEntry {
    let category: GalleryCategory
    let subtitle: String
    let tags: [String]
    switch document.name {
    case "Minimal Clock":
        category = .clocks
        subtitle = "Rounded time and date on a dark gradient"
        tags = ["clock", "time", "minimal"]
    case "API Metric Card":
        category = .developer
        subtitle = "Service status, req/min KPI, and delta pill"
        tags = ["api", "metrics", "developer"]
    case "Launch Countdown":
        category = .countdowns
        subtitle = "Days left plus readiness gauge"
        tags = ["countdown", "launch"]
    case "Sparkline Monitor":
        category = .developer
        subtitle = "Cluster latency sparkline"
        tags = ["sparkline", "monitor", "developer"]
    case "Daily Focus":
        category = .launchers
        subtitle = "Top priorities and daily progress"
        tags = ["focus", "productivity"]
    case "Interactive Habit Counter":
        category = .habits
        subtitle = "Hydration counter with buttons and reminder"
        tags = ["habit", "counter", "hydration"]
    case "Lock Screen Focus":
        category = .lockScreen
        subtitle = "Ticking timer across Lock Screen families"
        tags = ["lock screen", "timer"]
    case "Live Launch Timer":
        category = .countdowns
        subtitle = "Ticking relative timer with widget URL"
        tags = ["timer", "launch"]
    case "Weekly Metrics & Grid":
        category = .developer
        subtitle = "Bar chart and three-stat grid"
        tags = ["weekly", "chart", "metrics"]
    default:
        category = .clocks
        subtitle = "Curated preset"
        tags = ["preset"]
    }
    return GalleryEntry(
        id: document.id,
        document: document,
        category: category,
        subtitle: subtitle,
        tags: tags
    )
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

private struct PresetCard: View {
    let entry: GalleryEntry
    let onUse: () -> Void
    let onCustomize: () -> Void

    @State private var sampleData: [String: Any] = [:]
    @State private var prefetchedImages: [String: Data] = [:]
    @State private var previewFamily: WidgetFamilyKind

    private var preset: WidgetDocument { entry.document }
    private var families: [WidgetFamilyKind] { availableFamilies(for: preset) }

    init(
        entry: GalleryEntry,
        onUse: @escaping () -> Void,
        onCustomize: @escaping () -> Void
    ) {
        self.entry = entry
        self.onUse = onUse
        self.onCustomize = onCustomize
        self._previewFamily = State(initialValue: entry.document.family)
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
                            .lineLimit(2)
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
                    .duoHorizontalAxisBehavior()
                    .accessibilityLabel(Text("Preview family for \(preset.name)"))
                }
            }

            WidgetPreviewFrame(
                document: preset,
                family: previewFamily,
                data: sampleData,
                images: prefetchedImages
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
        .task(id: preset.id) {
            // Gallery previews must never hit the network; use bundled sampleJSON only.
            let payload = await FichaDataFetcher().fetchWidgetPayload(for: preset, allowNetwork: false)
            sampleData = payload.data
            prefetchedImages = payload.images
        }
    }
}
