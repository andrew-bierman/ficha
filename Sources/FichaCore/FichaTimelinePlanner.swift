import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

/// Normalized Smart Stack relevance specification ready for `WidgetKit.TimelineEntryRelevance`.
public struct FichaRelevanceSpec: Equatable, Sendable {
    /// Maximum allowed relevance duration (7 days in minutes) to prevent integer overflow.
    public static let maxDurationMinutes = 7 * 24 * 60

    public let score: Float
    public let duration: TimeInterval

    public init(score: Float, duration: TimeInterval) {
        self.score = score
        self.duration = duration
    }

    #if canImport(WidgetKit)
    public var timelineEntryRelevance: TimelineEntryRelevance {
        TimelineEntryRelevance(score: score, duration: duration)
    }
    #endif
}

/// One planned WidgetKit timeline entry produced by `FichaTimelinePlanner`.
public struct FichaTimelineEntrySpec {
    public let date: Date
    public let data: [String: Any]
    public let relevance: FichaRelevanceSpec?

    public init(date: Date, data: [String: Any], relevance: FichaRelevanceSpec?) {
        self.date = date
        self.data = data
        self.relevance = relevance
    }
}

/// Complete, pure WidgetKit timeline plan (entries, clamped next refresh date, and Smart Stack relevance).
public struct FichaTimelinePlan {
    public let document: WidgetDocument
    public let entries: [FichaTimelineEntrySpec]
    public let nextRefresh: Date
    public let relevance: FichaRelevanceSpec?

    public init(
        document: WidgetDocument,
        entries: [FichaTimelineEntrySpec],
        nextRefresh: Date,
        relevance: FichaRelevanceSpec?
    ) {
        self.document = document
        self.entries = entries
        self.nextRefresh = nextRefresh
        self.relevance = relevance
    }
}

/// Pure, platform-neutral planning logic shared by the WidgetKit extension and unit tests.
public enum FichaTimelinePlanner {
    /// Minimum WidgetKit refresh cadence (minutes) enforced to protect system timeline budgets.
    public static let minimumRefreshMinutes = 5
    /// Never anchor the next timeline reload more than 24 hours past `now`, even if remote data
    /// includes far-future entry timestamps.
    public static let maximumRefreshAnchorHorizonSeconds: TimeInterval = 24 * 60 * 60

    /// Returns `true` when `document` natively targets `family` or provides an explicit `familyLayouts` entry for it.
    public static func supportsFamily(_ document: WidgetDocument, family: WidgetFamilyKind) -> Bool {
        document.family == family || document.familyLayouts?[family] != nil
    }

    /// Returns every family supported by `document` in canonical `WidgetFamilyKind.allCases` order,
    /// with the primary `document.family` placed first.
    public static func supportedFamilies(for document: WidgetDocument) -> [WidgetFamilyKind] {
        var result: [WidgetFamilyKind] = [document.family]
        if let layouts = document.familyLayouts {
            for candidate in WidgetFamilyKind.allCases where candidate != document.family && layouts[candidate] != nil {
                result.append(candidate)
            }
        }
        return result
    }

    /// Concise subtitle for WidgetKit's configuration picker (e.g. `"Medium · +2 sizes"`).
    public static func entitySubtitle(for document: WidgetDocument) -> String {
        let families = supportedFamilies(for: document)
        let extraCount = max(0, families.count - 1)
        guard extraCount > 0 else {
            return document.family.displayName
        }
        let noun = extraCount == 1 ? "size" : "sizes"
        return "\(document.family.displayName) · +\(extraCount) \(noun)"
    }

    /// Resolves Smart Stack relevance metadata, filtering out negative or non-finite scores.
    public static func resolveRelevance(for document: WidgetDocument) -> FichaRelevanceSpec? {
        guard let rel = document.relevance,
              rel.score.isFinite,
              rel.score >= 0 else {
            return nil
        }
        let clampedMinutes = min(max(0, rel.durationMinutes ?? 60), FichaRelevanceSpec.maxDurationMinutes)
        return FichaRelevanceSpec(
            score: Float(rel.score),
            duration: TimeInterval(clampedMinutes * 60)
        )
    }

    /// Returns the documents selectable in WidgetKit configuration, falling back to the built-in
    /// catalog when the shared store has not yet been seeded by the host app.
    public static func availableDocuments(
        savedDocuments: [WidgetDocument],
        fallbackCatalog: [WidgetDocument] = FichaPresets.all
    ) -> [WidgetDocument] {
        savedDocuments.isEmpty ? fallbackCatalog : savedDocuments
    }

    /// Looks up specific widget identifiers across saved documents first, then the built-in catalog,
    /// preserving requested order and avoiding duplicates.
    public static func documents(
        for identifiers: [UUID],
        savedDocuments: [WidgetDocument],
        fallbackCatalog: [WidgetDocument] = FichaPresets.all
    ) -> [WidgetDocument] {
        let savedByID = Dictionary(savedDocuments.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let catalogByID = Dictionary(fallbackCatalog.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

        var seen = Set<UUID>()
        var matched: [WidgetDocument] = []
        matched.reserveCapacity(identifiers.count)
        for id in identifiers where seen.insert(id).inserted {
            if let doc = savedByID[id] ?? catalogByID[id] {
                matched.append(doc)
            }
        }
        return matched
    }

    /// Filters selectable widgets for `EntityStringQuery` search by widget name, supported family
    /// display names, and built-in catalog category/tags.
    public static func searchableDocuments(
        matching query: String,
        savedDocuments: [WidgetDocument],
        catalog: [PresetCatalogEntry] = FichaPresets.catalog
    ) -> [WidgetDocument] {
        let pool = availableDocuments(
            savedDocuments: savedDocuments,
            fallbackCatalog: catalog.map(\.document)
        )
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return pool }

        let catalogByID = Dictionary(catalog.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return pool.filter { document in
            if document.name.localizedCaseInsensitiveContains(trimmed) {
                return true
            }
            if supportedFamilies(for: document).contains(where: { $0.displayName.localizedCaseInsensitiveContains(trimmed) }) {
                return true
            }
            if let entry = catalogByID[document.id],
               entry.searchableText.localizedCaseInsensitiveContains(trimmed) {
                return true
            }
            return false
        }
    }

    /// Resolves which `WidgetDocument` a WidgetKit instance should display:
    /// 1. Exact ID match in `savedDocuments`
    /// 2. Exact ID match in `fallbackCatalog` (covers fresh installs before first app launch)
    /// 3. First saved document supporting `family`
    /// 4. First catalog preset supporting `family`
    /// 5. First saved document, first catalog preset, or `FichaPresets.minimalClock`.
    public static func resolveDocument(
        selectedID: UUID?,
        family: WidgetFamilyKind? = nil,
        savedDocuments: [WidgetDocument],
        fallbackCatalog: [WidgetDocument] = FichaPresets.all
    ) -> WidgetDocument {
        if let selectedID {
            if let saved = savedDocuments.first(where: { $0.id == selectedID }) {
                return saved
            }
            if let preset = fallbackCatalog.first(where: { $0.id == selectedID }) {
                return preset
            }
        }

        if let family {
            if let savedMatch = savedDocuments.first(where: { supportsFamily($0, family: family) }) {
                return savedMatch
            }
            if let catalogMatch = fallbackCatalog.first(where: { supportsFamily($0, family: family) }) {
                return catalogMatch
            }
        }

        return savedDocuments.first ?? fallbackCatalog.first ?? FichaPresets.minimalClock
    }

    /// Parses offline bundled `sampleJSON` for instant placeholder previews without network or fake state.
    public static func sampleData(for document: WidgetDocument) -> [String: Any] {
        guard let raw = document.dataSource?.sampleJSON,
              let jsonData = raw.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
            return [:]
        }
        return dict
    }

    /// Produces a complete timeline plan with sorted entries, relevance metadata, and a safe next reload date.
    public static func planTimeline(
        for document: WidgetDocument,
        data: [String: Any],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> FichaTimelinePlan {
        let relevance = resolveRelevance(for: document)
        let mappedEntries = FichaTemplateEngine().resolveTimelineEntries(
            for: document,
            data: data,
            now: now
        )
        let entries = mappedEntries.map { item in
            FichaTimelineEntrySpec(date: item.date, data: item.data, relevance: relevance)
        }

        let lastDate = entries.last?.date ?? now
        let maxAnchor = now.addingTimeInterval(maximumRefreshAnchorHorizonSeconds)
        let refreshAnchor = min(max(now, lastDate), maxAnchor)
        let refreshMinutes = max(minimumRefreshMinutes, document.refreshMinutes)
        let nextRefresh = calendar.date(
            byAdding: .minute,
            value: refreshMinutes,
            to: refreshAnchor
        ) ?? refreshAnchor.addingTimeInterval(TimeInterval(refreshMinutes * 60))

        return FichaTimelinePlan(
            document: document,
            entries: entries,
            nextRefresh: nextRefresh,
            relevance: relevance
        )
    }

    #if canImport(WidgetKit)
    /// Maps a `WidgetKit.WidgetFamily` onto Ficha's `WidgetFamilyKind`.
    public static func familyKind(
        for widgetFamily: WidgetFamily,
        fallback: WidgetFamilyKind = .small
    ) -> WidgetFamilyKind {
        switch widgetFamily {
        case .systemSmall:
            return .small
        case .systemMedium:
            return .medium
        case .systemLarge:
            return .large
        case .systemExtraLarge:
            return .extraLarge
        #if os(iOS)
        case .accessoryCircular:
            return .accessoryCircular
        case .accessoryRectangular:
            return .accessoryRectangular
        case .accessoryInline:
            return .accessoryInline
        #endif
        default:
            return fallback
        }
    }

    /// All WidgetKit families supported on the current Apple platform.
    public static var supportedWidgetKitFamilies: [WidgetFamily] {
        #if os(iOS)
        return [
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .systemExtraLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ]
        #else
        return [
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .systemExtraLarge
        ]
        #endif
    }
    #endif
}
