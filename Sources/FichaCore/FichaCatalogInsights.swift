import Foundation

/// Per-category coverage metrics across the Ficha preset catalog.
public struct FichaCategoryCoverage: Codable, Equatable, Sendable {
    public let category: PresetCategory
    public let totalPresets: Int
    public let liquidGlassPresets: Int
    public let multiFamilyPresets: Int
    public let interactivePresets: Int
    public let liveTickingPresets: Int

    public init(
        category: PresetCategory,
        totalPresets: Int,
        liquidGlassPresets: Int,
        multiFamilyPresets: Int,
        interactivePresets: Int,
        liveTickingPresets: Int
    ) {
        self.category = category
        self.totalPresets = totalPresets
        self.liquidGlassPresets = liquidGlassPresets
        self.multiFamilyPresets = multiFamilyPresets
        self.interactivePresets = interactivePresets
        self.liveTickingPresets = liveTickingPresets
    }
}

/// Smart Stack relevance and WidgetKit timeline cadence diagnostics across the catalog.
public struct FichaWidgetKitCatalogInsights: Codable, Equatable, Sendable {
    public let totalPresets: Int
    public let categoriesCovered: Int
    public let liquidGlassCategoriesCovered: Int
    public let multiFamilyPresetCount: Int
    public let smartStackAnnotatedCount: Int
    public let cadenceCounts: [String: Int]
    public let categoryBreakdown: [FichaCategoryCoverage]

    public init(
        totalPresets: Int,
        categoriesCovered: Int,
        liquidGlassCategoriesCovered: Int,
        multiFamilyPresetCount: Int,
        smartStackAnnotatedCount: Int,
        cadenceCounts: [String: Int],
        categoryBreakdown: [FichaCategoryCoverage]
    ) {
        self.totalPresets = totalPresets
        self.categoriesCovered = categoriesCovered
        self.liquidGlassCategoriesCovered = liquidGlassCategoriesCovered
        self.multiFamilyPresetCount = multiFamilyPresetCount
        self.smartStackAnnotatedCount = smartStackAnnotatedCount
        self.cadenceCounts = cadenceCounts
        self.categoryBreakdown = categoryBreakdown
    }
}

/// Computes category coverage, Smart Stack readiness, and calendar-aligned ticking cadence
/// distributions across any `PresetCatalogEntry` collection.
public enum FichaCatalogInsights {
    private static let jsonEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    public static func analyze(_ entries: [PresetCatalogEntry] = FichaPresets.catalog) -> FichaWidgetKitCatalogInsights {
        var cadenceCounts: [String: Int] = [
            "fixed": 0,
            "day": 0,
            "hour": 0,
            "progress": 0,
            "minute": 0
        ]
        var multiFamilyTotal = 0
        var smartStackCount = 0

        let grouped = Dictionary(grouping: entries, by: \.category)
        var breakdown: [FichaCategoryCoverage] = []
        breakdown.reserveCapacity(PresetCategory.allCases.count)

        for category in PresetCategory.allCases {
            let items = grouped[category] ?? []
            var glassCount = 0
            var multiCount = 0
            var interactiveCount = 0
            var tickingCount = 0

            for entry in items {
                let doc = entry.document
                let isGlass = doc.resolvedBackground.type == .liquidGlass || hasLiquidGlassSurface(doc)
                if isGlass { glassCount += 1 }

                let isMulti = FichaTimelinePlanner.supportedFamilies(for: doc).count > 1
                if isMulti {
                    multiCount += 1
                    multiFamilyTotal += 1
                }

                if hasInteractiveControls(doc) {
                    interactiveCount += 1
                }

                if FichaTimelinePlanner.resolveRelevance(for: doc) != nil {
                    smartStackCount += 1
                }

                let granularity = FichaTimelinePlanner.timeGranularity(for: doc)
                cadenceCounts[granularityKey(granularity), default: 0] += 1
                if granularity != .fixed {
                    tickingCount += 1
                }
            }

            breakdown.append(
                FichaCategoryCoverage(
                    category: category,
                    totalPresets: items.count,
                    liquidGlassPresets: glassCount,
                    multiFamilyPresets: multiCount,
                    interactivePresets: interactiveCount,
                    liveTickingPresets: tickingCount
                )
            )
        }

        let categoriesCovered = breakdown.filter { $0.totalPresets > 0 }.count
        let glassCategoriesCovered = breakdown.filter { $0.liquidGlassPresets > 0 }.count

        return FichaWidgetKitCatalogInsights(
            totalPresets: entries.count,
            categoriesCovered: categoriesCovered,
            liquidGlassCategoriesCovered: glassCategoriesCovered,
            multiFamilyPresetCount: multiFamilyTotal,
            smartStackAnnotatedCount: smartStackCount,
            cadenceCounts: cadenceCounts,
            categoryBreakdown: breakdown
        )
    }

    public static func jsonReport(_ entries: [PresetCatalogEntry] = FichaPresets.catalog) throws -> String {
        let data = try jsonEncoder.encode(analyze(entries))
        return String(decoding: data, as: UTF8.self)
    }

    private static func granularityKey(_ granularity: FichaTimeGranularity) -> String {
        switch granularity {
        case .fixed: "fixed"
        case .day: "day"
        case .hour: "hour"
        case .progress: "progress"
        case .minute: "minute"
        }
    }

    private static func hasLiquidGlassSurface(_ document: WidgetDocument) -> Bool {
        allRoots(of: document).contains(where: nodeUsesLiquidGlass)
    }

    private static func hasInteractiveControls(_ document: WidgetDocument) -> Bool {
        allRoots(of: document).contains(where: nodeIsInteractive)
    }

    private static func allRoots(of document: WidgetDocument) -> [WidgetNode] {
        var roots = [document.root]
        if let layouts = document.familyLayouts {
            roots.append(contentsOf: layouts.values)
        }
        return roots
    }

    private static func nodeUsesLiquidGlass(_ node: WidgetNode) -> Bool {
        if node.modifiers?.surface == .liquidGlass { return true }
        return node.children?.contains(where: nodeUsesLiquidGlass) == true
    }

    private static func nodeIsInteractive(_ node: WidgetNode) -> Bool {
        if node.type == .button || node.type == .toggle { return true }
        return node.children?.contains(where: nodeIsInteractive) == true
    }
}
