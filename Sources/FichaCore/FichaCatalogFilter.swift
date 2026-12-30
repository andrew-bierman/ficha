import Foundation

/// Sort order options exposed by the Preset Gallery.
public enum FichaCatalogSortOrder: String, CaseIterable, Identifiable, Sendable, Hashable {
    case featured
    case liquidGlassFirst
    case mostFlexible
    case alphabetical

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .featured: "Featured"
        case .liquidGlassFirst: "Liquid Glass First"
        case .mostFlexible: "Most Sizes"
        case .alphabetical: "A–Z"
        }
    }

    public var systemImage: String {
        switch self {
        case .featured: "star.fill"
        case .liquidGlassFirst: "sparkles"
        case .mostFlexible: "rectangle.3.group"
        case .alphabetical: "textformat.abc"
        }
    }
}

/// Summary counts over any filtered or full catalog slice.
public struct FichaCatalogQuickStats: Equatable, Sendable {
    public let total: Int
    public let liquidGlass: Int
    public let interactive: Int
    public let multiFamily: Int
    public let extraLarge: Int
    public let lockScreen: Int

    public init(
        total: Int,
        liquidGlass: Int,
        interactive: Int,
        multiFamily: Int,
        extraLarge: Int,
        lockScreen: Int
    ) {
        self.total = total
        self.liquidGlass = liquidGlass
        self.interactive = interactive
        self.multiFamily = multiFamily
        self.extraLarge = extraLarge
        self.lockScreen = lockScreen
    }
}

/// Family filter modes exposed by the Preset Gallery and catalog search.
public enum FichaFamilyFilter: String, CaseIterable, Identifiable, Sendable, Hashable {
    case all
    case small
    case medium
    case large
    case extraLarge
    case lockScreen

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .all: "All"
        case .small: "Small"
        case .medium: "Medium"
        case .large: "Large"
        case .extraLarge: "Extra Large"
        case .lockScreen: "Lock Screen"
        }
    }

    /// Compact label used on narrow iPhone / iPhone Duo segmented controls.
    public var shortTitle: String {
        switch self {
        case .all: "All"
        case .small: "S"
        case .medium: "M"
        case .large: "L"
        case .extraLarge: "XL"
        case .lockScreen: "Lock"
        }
    }

    public func matches(_ document: WidgetDocument) -> Bool {
        let families = FichaTimelinePlanner.supportedFamilies(for: document)
        switch self {
        case .all:
            return true
        case .small:
            return families.contains(.small)
        case .medium:
            return families.contains(.medium)
        case .large:
            return families.contains(.large)
        case .extraLarge:
            return families.contains(.extraLarge)
        case .lockScreen:
            return families.contains { $0.isAccessory }
        }
    }

    public func preferredFamily(for document: WidgetDocument) -> WidgetFamilyKind {
        let families = FichaTimelinePlanner.supportedFamilies(for: document)
        switch self {
        case .all:
            return document.family
        case .small:
            return families.contains(.small) ? .small : document.family
        case .medium:
            return families.contains(.medium) ? .medium : document.family
        case .large:
            return families.contains(.large) ? .large : document.family
        case .extraLarge:
            return families.contains(.extraLarge) ? .extraLarge : document.family
        case .lockScreen:
            return families.first { $0.isAccessory } ?? document.family
        }
    }
}

/// Precomputed O(1) capability and category metadata over a preset catalog.
public struct FichaCatalogIndex: Sendable {
    public static let shared = FichaCatalogIndex(entries: FichaPresets.catalog)

    public let liquidGlassIDs: Set<UUID>
    public let interactiveIDs: Set<UUID>
    public let multiFamilyIDs: Set<UUID>
    public let familyCountByID: [UUID: Int]
    public let categoriesWithPresets: [PresetCategory]
    public let countByCategory: [PresetCategory: Int]

    public init(entries: [PresetCatalogEntry]) {
        var glassIDs = Set<UUID>()
        var interactive = Set<UUID>()
        var multiFamily = Set<UUID>()
        var familyCounts: [UUID: Int] = [:]
        var counts: [PresetCategory: Int] = [:]

        for entry in entries {
            let doc = entry.document
            counts[entry.category, default: 0] += 1
            if FichaCatalogFilter.isLiquidGlass(doc) {
                glassIDs.insert(doc.id)
            }
            if FichaCatalogFilter.isInteractive(doc) {
                interactive.insert(doc.id)
            }
            let supportedCount = FichaTimelinePlanner.supportedFamilies(for: doc).count
            familyCounts[doc.id] = supportedCount
            if supportedCount > 1 {
                multiFamily.insert(doc.id)
            }
        }

        self.liquidGlassIDs = glassIDs
        self.interactiveIDs = interactive
        self.multiFamilyIDs = multiFamily
        self.familyCountByID = familyCounts
        self.countByCategory = counts
        self.categoriesWithPresets = PresetCategory.allCases.filter { (counts[$0] ?? 0) > 0 }
    }
}

/// Declarative, testable filter and sort state for browsing the Ficha preset catalog across
/// categories, widget families (including Extra Large and Lock Screen), Liquid Glass,
/// interactive AppIntent controls, sort order, and free-text search.
public struct FichaCatalogFilter: Equatable, Sendable {
    public var searchText: String
    public var selectedCategory: PresetCategory?
    public var selectedFamily: FichaFamilyFilter
    public var liquidGlassOnly: Bool
    public var interactiveOnly: Bool
    public var sortOrder: FichaCatalogSortOrder

    public init(
        searchText: String = "",
        selectedCategory: PresetCategory? = nil,
        selectedFamily: FichaFamilyFilter = .all,
        liquidGlassOnly: Bool = false,
        interactiveOnly: Bool = false,
        sortOrder: FichaCatalogSortOrder = .featured
    ) {
        self.searchText = searchText
        self.selectedCategory = selectedCategory
        self.selectedFamily = selectedFamily
        self.liquidGlassOnly = liquidGlassOnly
        self.interactiveOnly = interactiveOnly
        self.sortOrder = sortOrder
    }

    public var hasActiveFilters: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || selectedCategory != nil
            || selectedFamily != .all
            || liquidGlassOnly
            || interactiveOnly
            || sortOrder != .featured
    }

    public mutating func reset() {
        searchText = ""
        selectedCategory = nil
        selectedFamily = .all
        liquidGlassOnly = false
        interactiveOnly = false
        sortOrder = .featured
    }

    /// Returns `true` when `document` uses a `.liquidGlass` background or any `.liquidGlass` node surface.
    public static func isLiquidGlass(_ document: WidgetDocument) -> Bool {
        if document.resolvedBackground.type == .liquidGlass || nodeUsesLiquidGlass(document.root) {
            return true
        }
        return document.familyLayouts?.values.contains(where: { nodeUsesLiquidGlass($0) }) == true
    }

    /// Returns `true` when `document` includes any interactive `.button` or `.toggle` AppIntent node.
    public static func isInteractive(_ document: WidgetDocument) -> Bool {
        if nodeIsInteractive(document.root) {
            return true
        }
        return document.familyLayouts?.values.contains(where: { nodeIsInteractive($0) }) == true
    }

    /// Computes capability counts across `entries` using `index` when supplied.
    public static func quickStats(
        for entries: [PresetCatalogEntry],
        index: FichaCatalogIndex? = nil
    ) -> FichaCatalogQuickStats {
        var glass = 0
        var interactive = 0
        var multi = 0
        var extraLarge = 0
        var lockScreen = 0

        for entry in entries {
            let doc = entry.document
            if index?.liquidGlassIDs.contains(doc.id) ?? isLiquidGlass(doc) { glass += 1 }
            if index?.interactiveIDs.contains(doc.id) ?? isInteractive(doc) { interactive += 1 }
            let familyCount = index?.familyCountByID[doc.id] ?? FichaTimelinePlanner.supportedFamilies(for: doc).count
            if familyCount > 1 { multi += 1 }
            if FichaFamilyFilter.extraLarge.matches(doc) { extraLarge += 1 }
            if FichaFamilyFilter.lockScreen.matches(doc) { lockScreen += 1 }
        }

        return FichaCatalogQuickStats(
            total: entries.count,
            liquidGlass: glass,
            interactive: interactive,
            multiFamily: multi,
            extraLarge: extraLarge,
            lockScreen: lockScreen
        )
    }

    /// Filters and sorts `entries` using the precomputed `index` when available (or direct checks for custom entries).
    public func filter(
        _ entries: [PresetCatalogEntry] = FichaPresets.catalog,
        index: FichaCatalogIndex? = nil
    ) -> [PresetCatalogEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let matched = entries.filter { entry in
            if let selectedCategory, entry.category != selectedCategory {
                return false
            }
            if liquidGlassOnly {
                let isGlass = index?.liquidGlassIDs.contains(entry.document.id)
                    ?? Self.isLiquidGlass(entry.document)
                if !isGlass { return false }
            }
            if interactiveOnly {
                let isInteractive = index?.interactiveIDs.contains(entry.document.id)
                    ?? Self.isInteractive(entry.document)
                if !isInteractive { return false }
            }
            guard selectedFamily.matches(entry.document) else {
                return false
            }
            return query.isEmpty || entry.searchableText.localizedCaseInsensitiveContains(query)
        }

        switch sortOrder {
        case .featured:
            return matched
        case .liquidGlassFirst:
            return matched.enumerated()
                .sorted { lhs, rhs in
                    let lGlass = index?.liquidGlassIDs.contains(lhs.element.document.id) ?? Self.isLiquidGlass(lhs.element.document)
                    let rGlass = index?.liquidGlassIDs.contains(rhs.element.document.id) ?? Self.isLiquidGlass(rhs.element.document)
                    if lGlass != rGlass { return lGlass }
                    return lhs.offset < rhs.offset
                }
                .map(\.element)
        case .mostFlexible:
            return matched.enumerated()
                .sorted { lhs, rhs in
                    let lCount = index?.familyCountByID[lhs.element.document.id] ?? FichaTimelinePlanner.supportedFamilies(for: lhs.element.document).count
                    let rCount = index?.familyCountByID[rhs.element.document.id] ?? FichaTimelinePlanner.supportedFamilies(for: rhs.element.document).count
                    if lCount != rCount { return lCount > rCount }
                    return lhs.offset < rhs.offset
                }
                .map(\.element)
        case .alphabetical:
            return matched.sorted { lhs, rhs in
                lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        }
    }

    private static func nodeUsesLiquidGlass(_ node: WidgetNode) -> Bool {
        if node.modifiers?.surface == .liquidGlass { return true }
        return node.children?.contains(where: { nodeUsesLiquidGlass($0) }) == true
    }

    private static func nodeIsInteractive(_ node: WidgetNode) -> Bool {
        if node.type == .button || node.type == .toggle { return true }
        return node.children?.contains(where: { nodeIsInteractive($0) }) == true
    }
}
