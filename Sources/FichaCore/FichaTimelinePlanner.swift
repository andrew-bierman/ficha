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

    private static let templateEngine = FichaTemplateEngine()
    private static let refreshStampWords = ["updated", "last update", "refreshed", "synced", "as of"]
    private static let refreshStampSeparators = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters)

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
        let extraCount: Int
        if let layouts = document.familyLayouts {
            extraCount = layouts.keys.reduce(0) { count, family in
                count + (family == document.family ? 0 : 1)
            }
        } else {
            extraCount = 0
        }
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
        guard !identifiers.isEmpty else { return [] }
        let savedByID = Dictionary(savedDocuments.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var catalogByID: [UUID: WidgetDocument]?

        var seen = Set<UUID>()
        seen.reserveCapacity(identifiers.count)
        var matched: [WidgetDocument] = []
        matched.reserveCapacity(identifiers.count)
        for id in identifiers where seen.insert(id).inserted {
            if let doc = savedByID[id] {
                matched.append(doc)
            } else {
                if catalogByID == nil {
                    catalogByID = Dictionary(fallbackCatalog.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
                }
                if let doc = catalogByID?[id] {
                    matched.append(doc)
                }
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
        // Placeholders and previews draw this directly, so a rotating preset needs its first entry filled in.
        guard let path = document.entriesPath, let first = (dict[path] as? [[String: Any]])?.first else {
            return dict
        }
        return dict.merging(first) { current, _ in current }
    }

    /// Finest rate at which the built-in date tokens used anywhere in `document` (every family layout) change.
    public static func timeGranularity(for document: WidgetDocument) -> FichaTimeGranularity {
        var finest = FichaTimeGranularity.fixed
        // Sample values may name clock tokens too.
        forEachTemplateToken(in: document.dataSource?.sampleJSON ?? "") { name, _ in
            finest = max(finest, granularity(ofToken: name))
        }
        forEachLayoutNode(of: document) { node in
            forEachDateTemplate(in: node) { template in
                forEachTemplateToken(in: template) { name, _ in
                    let candidate = granularity(ofToken: name)
                    if candidate > finest {
                        finest = candidate
                    }
                }
            }
        }
        return finest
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
        let mappedEntries = templateEngine.resolveTimelineEntries(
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
            entries.reserveCapacity(1 + cadence.dates.count)
            for date in cadence.dates {
                entries.append(FichaTimelineEntrySpec(date: date, data: current.data, relevance: relevance))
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

    private struct CadenceAnalysis {
        var granularity: FichaTimeGranularity = .fixed
        var showsRefreshStamp = false
        var countsFromEntryDate = false
        var dynamicImageURLs: [String] = []
    }

    /// Single-pass inspection of `document.root` and `familyLayouts` computing granularity,
    /// refresh-stamp guard, liveDate guard, and dynamic image URLs without triple tree flattening.
    private static func analyzeCadence(
        for document: WidgetDocument,
        data: [String: Any],
        now: Date
    ) -> CadenceAnalysis {
        var analysis = CadenceAnalysis()
        forEachLayoutNode(of: document) { node in
            if !analysis.countsFromEntryDate,
               countsFromEntryDate(node, data: data, now: now, engine: templateEngine) {
                analysis.countsFromEntryDate = true
            }

            forEachDateTemplate(in: node) { template in
                forEachTemplateToken(in: template) { name, precedingText in
                    let candidate = granularity(ofToken: name)
                    if candidate > analysis.granularity {
                        analysis.granularity = candidate
                    }
                    if !analysis.showsRefreshStamp, candidate != .fixed {
                        let prefix = precedingText.lowercased().trimmingCharacters(in: refreshStampSeparators)
                        if refreshStampWords.contains(where: { prefix.hasSuffix($0) }) {
                            analysis.showsRefreshStamp = true
                        }
                    }
                }
            }

            if let imageURL = node.imageURL {
                var hasTimeToken = false
                forEachTemplateToken(in: imageURL) { name, _ in
                    if granularity(ofToken: name) != .fixed {
                        hasTimeToken = true
                    }
                }
                if hasTimeToken {
                    analysis.dynamicImageURLs.append(imageURL)
                }
            }
        }
        return analysis
    }

    /// Boundaries strictly between `now` and `horizon` where date tokens change. `staleDate` is set when the
    /// entries stop before `horizon`, and is the first moment the last entry would show an outdated value.
    private static func cadenceDates(
        for document: WidgetDocument,
        data: [String: Any],
        after now: Date,
        before horizon: Date,
        calendar: Calendar
    ) -> (dates: [Date], staleDate: Date?) {
        let analysis = analyzeCadence(for: document, data: data, now: now)
        guard analysis.granularity != .fixed,
              !analysis.showsRefreshStamp,
              !analysis.countsFromEntryDate else {
            return ([], nil)
        }

        // Images are prefetched once, keyed by the URL resolved at `now`. An entry whose URL resolves
        // differently would lose its image, so stop there and let the next reload fetch the new one.
        let imageURLs = analysis.dynamicImageURLs
        let prefetchedURLs = imageURLs.isEmpty ? [] : imageURLs.map { templateEngine.render($0, data: data, now: now) }

        var dates: [Date] = []
        var previous = now
        while let next = nextBoundary(after: previous, granularity: analysis.granularity, calendar: calendar), next < horizon {
            guard dates.count < maxCadenceEntries else {
                return (dates, dates.isEmpty ? nil : next)
            }
            if !imageURLs.isEmpty {
                var urlsMatch = true
                for index in imageURLs.indices {
                    if templateEngine.render(imageURLs[index], data: data, now: next) != prefetchedURLs[index] {
                        urlsMatch = false
                        break
                    }
                }
                if !urlsMatch {
                    return (dates, dates.isEmpty ? nil : next)
                }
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

    private static func granularity(ofToken name: Substring) -> FichaTimeGranularity {
        switch name {
        case "date.time", "date.time12":
            return .minute
        case "date.dayProgress", "date.monthProgress", "date.yearProgress",
             "date.dayPercent", "date.monthPercent", "date.yearPercent", "date.quarterProgress":
            return .progress
        case "date.greeting":
            return .hour
        case "date.day", "date.weekday", "date.weekdayShort", "date.short", "date.month", "date.year", "date.iso",
             "date.quarter", "date.week", "date.timezone":
            return .day
        default:
            if name.hasPrefix("time.") { return .minute }
            return name.hasPrefix("countdown.") || name.hasPrefix("weekday.") ? .day : .fixed
        }
    }

    /// Visits every node in `root` and all family layouts without allocating a flattened `[WidgetNode]` result array.
    private static func forEachLayoutNode(of document: WidgetDocument, _ visit: (WidgetNode) -> Void) {
        var stack: [WidgetNode] = [document.root]
        if let layouts = document.familyLayouts {
            stack.reserveCapacity(1 + layouts.count)
            stack.append(contentsOf: layouts.values)
        }
        while let node = stack.popLast() {
            visit(node)
            if let children = node.children, !children.isEmpty {
                stack.append(contentsOf: children)
            }
        }
    }

    /// Visits node fields `FichaNodeRenderer` evaluates against the entry date without allocating `[String]`.
    private static func forEachDateTemplate(in node: WidgetNode, _ visit: (String) -> Void) {
        if let text = node.text { visit(text) }
        if let label = node.label { visit(label) }
        if let valueTemplate = node.valueTemplate { visit(valueTemplate) }
        if let targetDate = node.targetDate { visit(targetDate) }
    }

    /// Streams `{{token|fallback}}` names and preceding literal slices without allocating intermediate arrays.
    private static func forEachTemplateToken(
        in template: String,
        _ visit: (_ name: Substring, _ precedingText: Substring) -> Void
    ) {
        guard let firstOpen = template.range(of: "{{") else { return }
        var searchStart = template.startIndex
        var nextOpen: Range<String.Index>? = firstOpen
        while let open = nextOpen,
              let close = template.range(of: "}}", range: open.upperBound..<template.endIndex) {
            let inner = template[open.upperBound..<close.lowerBound]
            let rawName = inner.firstIndex(of: "|").map { inner[..<$0] } ?? inner
            visit(trimWhitespace(rawName), template[searchStart..<open.lowerBound])
            searchStart = close.upperBound
            nextOpen = template.range(of: "{{", range: searchStart..<template.endIndex)
        }
    }

    private static func trimWhitespace(_ slice: Substring) -> Substring {
        var start = slice.startIndex
        while start < slice.endIndex, slice[start].isWhitespace || slice[start].isNewline {
            start = slice.index(after: start)
        }
        var end = slice.endIndex
        while end > start {
            let prev = slice.index(before: end)
            if !slice[prev].isWhitespace && !slice[prev].isNewline { break }
            end = prev
        }
        return slice[start..<end]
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
