import SwiftUI
import FichaCore

/// Top-level palette grouping for Liquid Glass composite blocks and the 17 declarative `WidgetNodeType` primitives.
enum PaletteCategory: String, CaseIterable, Identifiable, Hashable {
    case glassBlocks
    case layout
    case content
    case dataViz
    case interactive

    var id: String { rawValue }

    var title: String {
        switch self {
        case .glassBlocks: "Glass Blocks"
        case .layout: "Layout"
        case .content: "Content"
        case .dataViz: "Data Viz"
        case .interactive: "Interactive"
        }
    }

    var nodeTypes: [WidgetNodeType] {
        switch self {
        case .glassBlocks: []
        case .layout: [.vstack, .hstack, .zstack, .grid, .spacer, .divider]
        case .content: [.text, .liveDate, .symbol, .image, .badge, .shape]
        case .dataViz: [.gauge, .sparkline, .chart]
        case .interactive: [.button, .toggle]
        }
    }
}

/// Catalog of palette categories, display metadata, and sensible default nodes for every primitive.
enum ComponentPaletteCatalog {
    static let categories: [PaletteCategory] = PaletteCategory.allCases

    /// All 17 `WidgetNodeType` primitives, grouped into Layout (6), Content (6), Data Viz (3), Interactive (2).
    static let allNodeTypes: [WidgetNodeType] = categories.flatMap(\.nodeTypes)

    /// Precomputed lowercase search haystack per node type so keystrokes avoid temporary `[String]` arrays.
    static let searchableTextByType: [WidgetNodeType: String] = {
        var index: [WidgetNodeType: String] = [:]
        index.reserveCapacity(allNodeTypes.count)
        for category in categories {
            for type in category.nodeTypes {
                index[type] = "\(displayName(for: type)) \(summary(for: type)) \(type.rawValue) \(category.title)".lowercased()
            }
        }
        return index
    }()

    static func displayName(for type: WidgetNodeType) -> String {
        switch type {
        case .vstack: "VStack"
        case .hstack: "HStack"
        case .zstack: "ZStack"
        case .grid: "Grid"
        case .spacer: "Spacer"
        case .divider: "Divider"
        case .text: "Text"
        case .liveDate: "Live Date"
        case .symbol: "Symbol"
        case .image: "Image"
        case .badge: "Badge"
        case .shape: "Shape"
        case .gauge: "Gauge"
        case .sparkline: "Sparkline"
        case .chart: "Chart"
        case .button: "Button"
        case .toggle: "Toggle"
        }
    }

    static func summary(for type: WidgetNodeType) -> String {
        switch type {
        case .vstack: "Vertical stack container"
        case .hstack: "Horizontal stack container"
        case .zstack: "Overlapping stack container"
        case .grid: "Columns of child nodes"
        case .spacer: "Flexible empty space"
        case .divider: "Thin separator rule"
        case .text: "Text with template tokens"
        case .liveDate: "Ticking date, time, or timer"
        case .symbol: "SF Symbol icon"
        case .image: "Remote image with fit/fill"
        case .badge: "Compact label with symbol"
        case .shape: "Circle, capsule, or rectangle"
        case .gauge: "Linear or circular gauge"
        case .sparkline: "Trend line with gradient fill"
        case .chart: "Bar, line, or area chart"
        case .button: "Interactive AppIntent action"
        case .toggle: "State-backed toggle switch"
        }
    }

    static func systemImage(for type: WidgetNodeType) -> String {
        switch type {
        case .vstack: "arrow.up.and.down"
        case .hstack: "arrow.left.and.right"
        case .zstack: "square.on.square"
        case .grid: "square.grid.2x2"
        case .spacer: "arrow.up.and.down.and.arrow.left.and.right"
        case .divider: "minus"
        case .text: "textformat"
        case .liveDate: "clock"
        case .symbol: "star"
        case .image: "photo"
        case .badge: "tag"
        case .shape: "circle"
        case .gauge: "gauge.medium"
        case .sparkline: "chart.xyaxis.line"
        case .chart: "chart.bar"
        case .button: "hand.tap"
        case .toggle: "switch.2"
        }
    }

    /// Default node inserted when a palette item is chosen.
    static func defaultNode(for type: WidgetNodeType) -> WidgetNode {
        switch type {
        case .vstack:
            return WidgetNode(
                type: .vstack,
                spacing: 8,
                alignment: .center,
                children: []
            )
        case .hstack:
            return WidgetNode(
                type: .hstack,
                spacing: 8,
                alignment: .center,
                children: []
            )
        case .zstack:
            return WidgetNode(
                type: .zstack,
                alignment: .center,
                children: []
            )
        case .grid:
            return WidgetNode(
                type: .grid,
                spacing: 8,
                alignment: .center,
                children: [],
                columns: 2
            )
        case .spacer:
            return WidgetNode(type: .spacer, spacing: 8)
        case .divider:
            return WidgetNode(type: .divider)
        case .text:
            return WidgetNode(
                type: .text,
                alignment: .leading,
                text: "{{date.time}}",
                modifiers: WidgetNodeModifiers(font: .size(18), weight: .semibold)
            )
        case .liveDate:
            return WidgetNode(
                type: .liveDate,
                dateStyle: .timer,
                modifiers: WidgetNodeModifiers(font: .size(20), weight: .semibold)
            )
        case .symbol:
            return WidgetNode(
                type: .symbol,
                systemName: "star.fill",
                modifiers: WidgetNodeModifiers(font: .size(28))
            )
        case .image:
            return WidgetNode(
                type: .image,
                systemName: "photo",
                contentMode: .fit
            )
        case .badge:
            return WidgetNode(
                type: .badge,
                text: "New",
                systemName: "sparkles",
                modifiers: WidgetNodeModifiers(font: .size(12), weight: .semibold)
            )
        case .gauge:
            return WidgetNode(
                type: .gauge,
                label: "Progress",
                value: 0.5,
                minValue: 0,
                maxValue: 1,
                gaugeStyle: .linear
            )
        case .sparkline:
            return WidgetNode(
                type: .sparkline,
                values: [0.2, 0.5, 0.4, 0.8, 0.6, 0.9]
            )
        case .chart:
            return WidgetNode(
                type: .chart,
                values: [0.2, 0.5, 0.4, 0.8, 0.6, 0.9],
                chartType: .bar,
                showAxes: false
            )
        case .shape:
            return WidgetNode(
                type: .shape,
                shapeKind: .roundedRectangle,
                cornerRadius: 12
            )
        case .button:
            return WidgetNode(
                type: .button,
                systemName: "arrow.clockwise",
                label: "Action",
                action: WidgetNodeAction(type: .refresh),
                modifiers: WidgetNodeModifiers(padding: 8, cornerRadius: 10)
            )
        case .toggle:
            return WidgetNode(
                type: .toggle,
                systemName: "bolt.fill",
                label: "Enabled",
                action: WidgetNodeAction(type: .toggleState, stateKey: "enabled"),
                stateKey: "enabled"
            )
        }
    }
}

private struct FilteredPaletteSection: Identifiable {
    let category: PaletteCategory
    let types: [WidgetNodeType]

    var id: String { category.rawValue }
}

/// Sheet listing all 17 node primitives grouped into Layout / Content / Data Viz / Interactive.
struct ComponentPaletteSheet: View {
    let onSelect: (WidgetNode) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var iconWidth: CGFloat = 24
    @State private var searchText = ""
    @State private var selectedCategory: PaletteCategory? = nil

    private var filteredSnippets: [FichaComponentSnippet] {
        guard selectedCategory == nil || selectedCategory == .glassBlocks else { return [] }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return FichaComponentSnippets.all }
        return FichaComponentSnippets.all.filter { $0.searchableText.contains(query) }
    }

    private var sections: [FilteredPaletteSection] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let categoriesToScan = selectedCategory.map { [$0] } ?? ComponentPaletteCatalog.categories
        return categoriesToScan.compactMap { category in
            let types = category.nodeTypes.filter { type in
                guard !query.isEmpty else { return true }
                return ComponentPaletteCatalog.searchableTextByType[type]?.contains(query) ?? false
            }
            return types.isEmpty ? nil : FilteredPaletteSection(category: category, types: types)
        }
    }

    var body: some View {
        let matchingSnippets = filteredSnippets
        let matchingSections = sections
        NavigationStack {
            List {
                Section {
                    categoryFilterBar
                        .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                        .listRowBackground(Color.clear)
                }

                if matchingSnippets.isEmpty && matchingSections.isEmpty {
                    ContentUnavailableView {
                        Label("No Components Found", systemImage: "magnifyingglass")
                    } description: {
                        Text("Try another component name, such as glass, gauge, or button.")
                    } actions: {
                        if !searchText.isEmpty || selectedCategory != nil {
                            Button("Clear Filters", systemImage: "xmark.circle") {
                                searchText = ""
                                selectedCategory = nil
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } else {
                    if !matchingSnippets.isEmpty {
                        Section {
                            ForEach(matchingSnippets) { snippet in
                                SnippetPaletteRow(
                                    snippet: snippet,
                                    isAccessibilitySize: dynamicTypeSize.isAccessibilitySize,
                                    iconWidth: iconWidth
                                ) {
                                    onSelect(snippet.makeNode())
                                    dismiss()
                                }
                            }
                        } header: {
                            HStack {
                                Text("Liquid Glass Blocks")
                                Spacer()
                                Text("\(matchingSnippets.count)")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    ForEach(matchingSections) { section in
                        Section {
                            ForEach(section.types, id: \.self) { type in
                                PaletteRow(
                                    type: type,
                                    isAccessibilitySize: dynamicTypeSize.isAccessibilitySize,
                                    iconWidth: iconWidth
                                ) {
                                    onSelect(ComponentPaletteCatalog.defaultNode(for: type))
                                    dismiss()
                                }
                                .equatable()
                            }
                        } header: {
                            HStack {
                                Text(section.category.title)
                                Spacer()
                                Text("\(section.types.count)")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Component")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            #endif
            .searchable(text: $searchText, prompt: "Search components")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                        .keyboardShortcut(.cancelAction)
                }
            }
            .duoDisableVerticalToolbar()
        }
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                categoryChip(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(ComponentPaletteCatalog.categories) { category in
                    categoryChip(title: category.title, isSelected: selectedCategory == category) {
                        selectedCategory = category
                    }
                }
            }
        }
    }

    private func categoryChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.14))
            )
            .foregroundStyle(isSelected ? .white : .primary)
            .buttonStyle(.plain)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct PaletteRow: View, Equatable {
    let type: WidgetNodeType
    let isAccessibilitySize: Bool
    let iconWidth: CGFloat
    let onSelect: () -> Void

    nonisolated static func == (lhs: PaletteRow, rhs: PaletteRow) -> Bool {
        lhs.type == rhs.type
            && lhs.isAccessibilitySize == rhs.isAccessibilitySize
            && lhs.iconWidth == rhs.iconWidth
    }

    var body: some View {
        let layout = isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(spacing: 12))
        Button(action: onSelect) {
            layout {
                Image(systemName: ComponentPaletteCatalog.systemImage(for: type))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.tint)
                    .frame(width: isAccessibilitySize ? nil : iconWidth, alignment: .center)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(ComponentPaletteCatalog.displayName(for: type))
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)
                    Text(ComponentPaletteCatalog.summary(for: type))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Add \(ComponentPaletteCatalog.displayName(for: type))"))
        .accessibilityHint(Text(ComponentPaletteCatalog.summary(for: type)))
    }
}

private struct SnippetPaletteRow: View {
    let snippet: FichaComponentSnippet
    let isAccessibilitySize: Bool
    let iconWidth: CGFloat
    let onSelect: () -> Void

    var body: some View {
        let layout = isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(spacing: 12))
        Button(action: onSelect) {
            layout {
                Image(systemName: snippet.systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.tint)
                    .frame(width: isAccessibilitySize ? nil : iconWidth, alignment: .center)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(snippet.title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)
                    Text(snippet.summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Add \(snippet.title)"))
        .accessibilityHint(Text(snippet.summary))
    }
}
