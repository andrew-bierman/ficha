import WidgetKit
import SwiftUI
import AppIntents
import FichaCore

struct FichaTimelineEntry: TimelineEntry {
    let date: Date
    let document: WidgetDocument
    let data: [String: Any]
    let images: [String: Data]
    let relevance: TimelineEntryRelevance?
}

struct FichaTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> FichaTimelineEntry {
        FichaTimelineEntry(
            date: Date(),
            document: FichaPresets.minimalClock,
            data: [:],
            images: [:],
            relevance: nil
        )
    }

    func snapshot(for configuration: SelectFichaWidgetIntent, in context: Context) async -> FichaTimelineEntry {
        let document = await resolveDocument(for: configuration)
        // Gallery previews must be instant and offline-safe: use bundled sample data only.
        let payload = await FichaDataFetcher().fetchWidgetPayload(for: document, allowNetwork: !context.isPreview)
        return FichaTimelineEntry(
            date: Date(),
            document: document,
            data: payload.data,
            images: payload.images,
            relevance: resolveRelevance(for: document)
        )
    }

    func timeline(for configuration: SelectFichaWidgetIntent, in context: Context) async -> Timeline<FichaTimelineEntry> {
        let document = await resolveDocument(for: configuration)
        let payload = await FichaDataFetcher().fetchWidgetPayload(for: document)
        let now = Date()
        let entryRelevance = resolveRelevance(for: document)
        let mappedEntries = FichaTemplateEngine().resolveTimelineEntries(
            for: document,
            data: payload.data,
            now: now
        )

        let entries = mappedEntries.map { item in
            FichaTimelineEntry(
                date: item.date,
                document: document,
                data: item.data,
                images: payload.images,
                relevance: entryRelevance
            )
        }

        // Never schedule the next reload beyond a day past `now`, even if the data contains far-future dates;
        // otherwise a single bad `date` field would freeze the widget until then.
        let lastDate = entries.last?.date ?? now
        let refreshAnchor = min(max(now, lastDate), now.addingTimeInterval(24 * 60 * 60))
        let nextRefresh = Calendar.current.date(
            byAdding: .minute,
            value: max(5, document.refreshMinutes),
            to: refreshAnchor
        ) ?? refreshAnchor.addingTimeInterval(1800)

        return Timeline(entries: entries, policy: .after(nextRefresh))
    }

    private func resolveRelevance(for document: WidgetDocument) -> TimelineEntryRelevance? {
        guard let rel = document.relevance else { return nil }
        let duration = TimeInterval(max(0, rel.durationMinutes ?? 60) * 60)
        guard rel.score.isFinite else { return nil }
        return TimelineEntryRelevance(score: Float(rel.score), duration: duration)
    }

    @MainActor
    private func resolveDocument(for configuration: SelectFichaWidgetIntent) -> WidgetDocument {
        // Read-only: the extension must never seed/write shared storage (it could race the app's first launch).
        let store = FichaStore(seedPresets: false)
        if let selectedID = configuration.widget?.id,
           let match = store.document(id: selectedID) {
            return match
        }
        return store.documents.first ?? FichaPresets.minimalClock
    }
}

struct FichaWidgetEntryView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    var entry: FichaTimelineEntry

    var body: some View {
        FichaDocumentView(
            document: entry.document,
            family: resolvedFamily,
            data: entry.data,
            images: entry.images,
            now: entry.date,
            showsBackground: false
        )
        .containerBackground(for: .widget) {
            FichaDocumentBackgroundView(document: entry.document, family: resolvedFamily)
        }
    }

    private var resolvedFamily: WidgetFamilyKind {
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
            return entry.document.family
        }
    }
}

@main
struct FichaWidget: Widget {
    let kind: String = "FichaWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: SelectFichaWidgetIntent.self,
            provider: FichaTimelineProvider()
        ) { entry in
            FichaWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Ficha Widget")
        .description("Render any customizable JSON-driven Ficha widget.")
        .supportedFamilies(Self.supportedWidgetFamilies)
        .contentMarginsDisabled()
    }

    private static var supportedWidgetFamilies: [WidgetFamily] {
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
}
