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

/// How often the built-in date tokens in a widget change what they render, from coarsest to finest.
public enum FichaTimeGranularity: Int, Comparable, Sendable {
    /// No built-in date tokens: one entry is enough.
    case fixed
    /// Calendar dates and `countdown.*`: changes at local midnight.
    case day
    /// `date.greeting`: changes on the hour.
    case hour
    /// Day/month/year progress: advanced in 15-minute steps.
    case progress
    /// `date.time` / `date.time12`: changes every minute.
    case minute

    public static func < (lhs: FichaTimeGranularity, rhs: FichaTimeGranularity) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Pure, platform-neutral planning logic shared by the WidgetKit extension and unit tests.
public enum FichaTimelinePlanner {
    /// Minimum WidgetKit refresh cadence (minutes) enforced to protect system timeline budgets.
    public static let minimumRefreshMinutes = 5
    /// Never anchor the next timeline reload more than 24 hours past `now`, even if remote data
    /// includes far-future entry timestamps.
    public static let maximumRefreshAnchorHorizonSeconds: TimeInterval = 24 * 60 * 60
    /// Maximum number of pre-computed entries appended after the `now` entry to keep date tokens current.
    public static let maxCadenceEntries = 60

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

    /// Finest rate at which the built-in date tokens used anywhere in `document` (every family layout) change.
    public static func timeGranularity(for document: WidgetDocument) -> FichaTimeGranularity {
        layoutNodes(of: document)
            .flatMap(dateTemplates(in:))
            .flatMap(templateTokens(in:))
            .map { granularity(ofToken: $0.name) }
            .max() ?? .fixed
    }

    /// Produces a complete timeline plan with sorted entries, relevance metadata, and a safe next reload date.
    ///
    /// Documents using built-in date tokens also get pre-computed entries at each minute, quarter hour, hour,
    /// or midnight until the next reload, so clocks tick without spending WidgetKit reload budget.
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
        var entries = mappedEntries.map { item in
            FichaTimelineEntrySpec(date: item.date, data: item.data, relevance: relevance)
        }

        let lastDate = entries.last?.date ?? now
        let maxAnchor = now.addingTimeInterval(maximumRefreshAnchorHorizonSeconds)
        let refreshAnchor = min(max(now, lastDate), maxAnchor)
        let refreshMinutes = max(minimumRefreshMinutes, document.refreshMinutes)
        var nextRefresh = calendar.date(
            byAdding: .minute,
            value: refreshMinutes,
            to: refreshAnchor
        ) ?? refreshAnchor.addingTimeInterval(TimeInterval(refreshMinutes * 60))

        // Entries dated by the payload (`entriesPath`) keep their own schedule.
        if entries.count == 1, let current = entries.first, current.date == now {
            let cadence = cadenceDates(
                for: document,
                data: current.data,
                after: now,
                before: nextRefresh,
                calendar: calendar
            )
            entries += cadence.dates.map { date in
                FichaTimelineEntrySpec(date: date, data: current.data, relevance: relevance)
            }
            // Every reload of a widget with a remote data source is a request to that service, so those keep
            // the configured interval and hold their last entry until then.
            let fetchesRemotely = document.dataSource?.url.flatMap(FichaURLPolicy.remoteURL(from:)) != nil
            if let staleDate = cadence.staleDate, !fetchesRemotely {
                let earliestRefresh = now.addingTimeInterval(TimeInterval(minimumRefreshMinutes * 60))
                nextRefresh = min(nextRefresh, max(staleDate, earliestRefresh))
            }
        }

        return FichaTimelinePlan(
            document: document,
            entries: entries,
            nextRefresh: nextRefresh,
            relevance: relevance
        )
    }

    // MARK: - Date token cadence

    /// Boundaries strictly between `now` and `horizon` where date tokens change. `staleDate` is set when the
    /// entries stop before `horizon`, and is the first moment the last entry would show an outdated value.
    private static func cadenceDates(
        for document: WidgetDocument,
        data: [String: Any],
        after now: Date,
        before horizon: Date,
        calendar: Calendar
    ) -> (dates: [Date], staleDate: Date?) {
        let granularity = timeGranularity(for: document)
        let engine = FichaTemplateEngine()
        let nodes = layoutNodes(of: document)
        guard granularity != .fixed,
              !showsRefreshStamp(document),
              !nodes.contains(where: { countsFromEntryDate($0, data: data, now: now, engine: engine) }) else {
            return ([], nil)
        }

        // Images are prefetched once, keyed by the URL resolved at `now`. An entry whose URL resolves
        // differently would lose its image, so stop there and let the next reload fetch the new one.
        let imageURLs = nodes
            .compactMap(\.imageURL)
            .filter { url in templateTokens(in: url).contains { Self.granularity(ofToken: $0.name) != .fixed } }
        let prefetchedURLs = imageURLs.map { engine.render($0, data: data, now: now) }

        var dates: [Date] = []
        var previous = now
        while let next = nextBoundary(after: previous, granularity: granularity, calendar: calendar), next < horizon {
            guard dates.count < maxCadenceEntries,
                  imageURLs.map({ engine.render($0, data: data, now: next) }) == prefetchedURLs else {
                return (dates, dates.isEmpty ? nil : next)
            }
            dates.append(next)
            previous = next
        }
        return (dates, nil)
    }

    /// First calendar-aligned boundary strictly after `date`.
    private static func nextBoundary(
        after date: Date,
        granularity: FichaTimeGranularity,
        calendar: Calendar
    ) -> Date? {
        let boundary: Date?
        switch granularity {
        case .fixed:
            boundary = nil
        case .day:
            boundary = calendar.dateInterval(of: .day, for: date)?.end
        case .hour:
            boundary = calendar.dateInterval(of: .hour, for: date)?.end
        case .progress:
            let step: TimeInterval = 15 * 60
            boundary = calendar.dateInterval(of: .hour, for: date).map { hour in
                let elapsedSteps = (date.timeIntervalSince(hour.start) / step).rounded(.down)
                return hour.start.addingTimeInterval((elapsedSteps + 1) * step)
            }
        case .minute:
            boundary = calendar.dateInterval(of: .minute, for: date)?.end
        }
        // Never return a boundary that would stall the caller's loop.
        return boundary.flatMap { $0 > date ? $0 : nil }
    }

    /// `true` when a layout labels a date token as the refresh time (e.g. `"Updated {{date.time}}"`).
    /// Every entry shares the payload loaded at `now`, so advancing such a stamp would misreport its age.
    private static func showsRefreshStamp(_ document: WidgetDocument) -> Bool {
        let stampWords = ["updated", "last update", "refreshed", "synced", "as of"]
        let separators = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters)
        return layoutNodes(of: document)
            .flatMap(dateTemplates(in:))
            .flatMap(templateTokens(in:))
            .contains { token in
                guard granularity(ofToken: token.name) != .fixed else { return false }
                let prefix = token.precedingText.lowercased().trimmingCharacters(in: separators)
                return stampWords.contains { prefix.hasSuffix($0) }
            }
    }

    /// `true` for a `liveDate` timer without a usable target. `FichaNodeRenderer` counts those from the entry
    /// date, so every extra entry would restart the count instead of letting it run on from the reload.
    private static func countsFromEntryDate(
        _ node: WidgetNode,
        data: [String: Any],
        now: Date,
        engine: FichaTemplateEngine
    ) -> Bool {
        guard node.type == .liveDate else { return false }
        switch node.dateStyle ?? .timer {
        case .time, .date:
            return false
        case .timer, .relative, .offset:
            return node.targetDate.flatMap { engine.resolveDate($0, data: data, now: now) } == nil
        }
    }

    private static func granularity(ofToken name: String) -> FichaTimeGranularity {
        switch name {
        case "date.time", "date.time12":
            return .minute
        case "date.dayProgress", "date.monthProgress", "date.yearProgress",
             "date.dayPercent", "date.monthPercent", "date.yearPercent":
            return .progress
        case "date.greeting":
            return .hour
        case "date.day", "date.weekday", "date.weekdayShort", "date.short", "date.month", "date.year", "date.iso":
            return .day
        default:
            return name.hasPrefix("countdown.") ? .day : .fixed
        }
    }

    /// Every node in `root` and all family layouts, flattened.
    private static func layoutNodes(of document: WidgetDocument) -> [WidgetNode] {
        var pending = [document.root]
        if let layouts = document.familyLayouts {
            pending.append(contentsOf: layouts.values)
        }
        var nodes: [WidgetNode] = []
        while let node = pending.popLast() {
            nodes.append(node)
            pending.append(contentsOf: node.children ?? [])
        }
        return nodes
    }

    /// Node fields `FichaNodeRenderer` evaluates against the entry date. `imageURL` is left out because its
    /// image is prefetched at reload time; `url` and `action` values are never rendered as templates.
    private static func dateTemplates(in node: WidgetNode) -> [String] {
        [node.text, node.label, node.valueTemplate, node.targetDate].compactMap { $0 }
    }

    /// Extracts `{{token|fallback}}` names, using the same delimiters as `FichaTemplateEngine.render`,
    /// along with the literal text between the previous token and this one.
    private static func templateTokens(in template: String) -> [(name: String, precedingText: String)] {
        var tokens: [(name: String, precedingText: String)] = []
        var searchStart = template.startIndex
        while let open = template.range(of: "{{", range: searchStart..<template.endIndex),
              let close = template.range(of: "}}", range: open.upperBound..<template.endIndex) {
            let name = template[open.upperBound..<close.lowerBound].prefix { $0 != "|" }
            tokens.append((
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                precedingText: String(template[searchStart..<open.lowerBound])
            ))
            searchStart = close.upperBound
        }
        return tokens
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
