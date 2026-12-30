import Foundation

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
    public let categoriesWithPresets: [PresetCategory]
    public let countByCategory: [PresetCategory: Int]

    public init(entries: [PresetCatalogEntry]) {
        var glassIDs = Set<UUID>()
        var interactive = Set<UUID>()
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
        }

        self.liquidGlassIDs = glassIDs
        self.interactiveIDs = interactive
        self.countByCategory = counts
        self.categoriesWithPresets = PresetCategory.allCases.filter { (counts[$0] ?? 0) > 0 }
    }
}

/// Declarative, testable filter state for browsing the Ficha preset catalog across
/// categories, widget families (including Extra Large and Lock Screen), Liquid Glass,
/// interactive AppIntent controls, and free-text search.
public struct FichaCatalogFilter: Equatable, Sendable {
    public var searchText: String
    public var selectedCategory: PresetCategory?
    public var selectedFamily: FichaFamilyFilter
    public var liquidGlassOnly: Bool
    public var interactiveOnly: Bool

    public init(
        searchText: String = "",
        selectedCategory: PresetCategory? = nil,
        selectedFamily: FichaFamilyFilter = .all,
        liquidGlassOnly: Bool = false,
        interactiveOnly: Bool = false
    ) {
        self.searchText = searchText
        self.selectedCategory = selectedCategory
        self.selectedFamily = selectedFamily
        self.liquidGlassOnly = liquidGlassOnly
        self.interactiveOnly = interactiveOnly
    }

    public var hasActiveFilters: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || selectedCategory != nil
            || selectedFamily != .all
            || liquidGlassOnly
            || interactiveOnly
    }

    public mutating func reset() {
        searchText = ""
        selectedCategory = nil
        selectedFamily = .all
        liquidGlassOnly = false
        interactiveOnly = false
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

    /// Filters `entries` using the precomputed `index` when available (or direct checks for custom entries).
    public func filter(
        _ entries: [PresetCatalogEntry] = FichaPresets.catalog,
        index: FichaCatalogIndex? = nil
    ) -> [PresetCatalogEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return entries.filter { entry in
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
