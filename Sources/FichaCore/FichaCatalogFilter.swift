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

    /// The filters to offer on this platform. The Mac has no Lock Screen.
    public static var offered: [FichaFamilyFilter] {
        #if os(macOS)
        allCases.filter { $0 != .lockScreen }
        #else
        allCases
        #endif
    }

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
        switch self {
        case .all:
            return true
        case .small:
            return document.family == .small || document.familyLayouts?[.small] != nil
        case .medium:
            return document.family == .medium || document.familyLayouts?[.medium] != nil
        case .large:
            return document.family == .large || document.familyLayouts?[.large] != nil
        case .extraLarge:
            return document.family == .extraLarge || document.familyLayouts?[.extraLarge] != nil
        case .lockScreen:
            if document.family.isAccessory { return true }
            guard let layouts = document.familyLayouts else { return false }
            return layouts.keys.contains(where: \.isAccessory)
        }
    }

    public func preferredFamily(for document: WidgetDocument) -> WidgetFamilyKind {
        switch self {
        case .all:
            return document.family
        case .small:
            return (document.family == .small || document.familyLayouts?[.small] != nil) ? .small : document.family
        case .medium:
            return (document.family == .medium || document.familyLayouts?[.medium] != nil) ? .medium : document.family
        case .large:
            return (document.family == .large || document.familyLayouts?[.large] != nil) ? .large : document.family
        case .extraLarge:
            return (document.family == .extraLarge || document.familyLayouts?[.extraLarge] != nil) ? .extraLarge : document.family
        case .lockScreen:
            if document.family.isAccessory {
                return document.family
            }
            if let layouts = document.familyLayouts, !layouts.isEmpty {
                // Match canonical `WidgetFamilyKind.allCases` ordering without allocating an array.
                for kind in WidgetFamilyKind.allCases where kind.isAccessory && layouts[kind] != nil {
                    return kind
                }
            }
            return document.family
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
        familyCounts.reserveCapacity(entries.count)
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
            let supportedCount = FichaCatalogFilter.supportedFamilyCount(for: doc)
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
            let familyCount = index?.familyCountByID[doc.id] ?? Self.supportedFamilyCount(for: doc)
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

    /// O(1) allocation-free count of distinct families supported by `document`.
    static func supportedFamilyCount(for document: WidgetDocument) -> Int {
        guard let layouts = document.familyLayouts, !layouts.isEmpty else { return 1 }
        return layouts[document.family] == nil ? layouts.count + 1 : layouts.count
    }

    /// Filters and sorts `entries` using the precomputed `index` when available (or direct checks for custom entries).
    public func filter(
        _ entries: [PresetCatalogEntry] = FichaPresets.catalog,
        index: FichaCatalogIndex? = nil
    ) -> [PresetCatalogEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        var matched: [PresetCatalogEntry] = []
        matched.reserveCapacity(entries.count)
        for entry in entries {
            if let selectedCategory, entry.category != selectedCategory {
                continue
            }
            if liquidGlassOnly {
                let isGlass = index?.liquidGlassIDs.contains(entry.document.id)
                    ?? Self.isLiquidGlass(entry.document)
                if !isGlass { continue }
            }
            if interactiveOnly {
                let isInteractive = index?.interactiveIDs.contains(entry.document.id)
                    ?? Self.isInteractive(entry.document)
                if !isInteractive { continue }
            }
            guard selectedFamily.matches(entry.document) else {
                continue
            }
            if query.isEmpty || entry.searchableText.localizedCaseInsensitiveContains(query) {
                matched.append(entry)
            }
        }

        switch sortOrder {
        case .featured:
            return matched
        case .liquidGlassFirst:
            if liquidGlassOnly || matched.count <= 1 {
                return matched
            }
            // Stable O(N) two-bucket partition avoids O(N log N) sorting and tuple allocations.
            var glass: [PresetCatalogEntry] = []
            var other: [PresetCatalogEntry] = []
            glass.reserveCapacity(matched.count)
            other.reserveCapacity(matched.count)
            for entry in matched {
                let isGlass = index?.liquidGlassIDs.contains(entry.document.id) ?? Self.isLiquidGlass(entry.document)
                if isGlass {
                    glass.append(entry)
                } else {
                    other.append(entry)
                }
            }
            glass.append(contentsOf: other)
            return glass
        case .mostFlexible:
            return matched.enumerated()
                .sorted { lhs, rhs in
                    let lCount = index?.familyCountByID[lhs.element.document.id] ?? Self.supportedFamilyCount(for: lhs.element.document)
                    let rCount = index?.familyCountByID[rhs.element.document.id] ?? Self.supportedFamilyCount(for: rhs.element.document)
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
