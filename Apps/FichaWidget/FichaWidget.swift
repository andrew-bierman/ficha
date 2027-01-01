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
    private let fetcher = FichaDataFetcher()

    func placeholder(in context: Context) -> FichaTimelineEntry {
        let family = FichaTimelinePlanner.familyKind(for: context.family)
        let document = FichaTimelinePlanner.resolveDocument(
            selectedID: nil,
            family: family,
            savedDocuments: []
        )
        return FichaTimelineEntry(
            date: Date(),
            document: document,
            data: FichaTimelinePlanner.sampleData(for: document),
            images: [:],
            relevance: FichaTimelinePlanner.resolveRelevance(for: document)?.timelineEntryRelevance
        )
    }

    func snapshot(for configuration: SelectFichaWidgetIntent, in context: Context) async -> FichaTimelineEntry {
        let family = FichaTimelinePlanner.familyKind(for: context.family)
        let document = await resolveDocument(for: configuration, family: family)
        // Gallery previews must be instant and offline-safe: use bundled sample data only.
        // Scope image prefetching strictly to `family` so WidgetKit never downloads off-family assets.
        let payload = await fetcher.fetchWidgetPayload(
            for: document,
            family: family,
            allowNetwork: !context.isPreview
        )
        return FichaTimelineEntry(
            date: Date(),
            document: document,
            data: payload.data,
            images: payload.images,
            relevance: FichaTimelinePlanner.resolveRelevance(for: document)?.timelineEntryRelevance
        )
    }

    func timeline(for configuration: SelectFichaWidgetIntent, in context: Context) async -> Timeline<FichaTimelineEntry> {
        #if FICHA_RENDER_SWEEP
        if let sweep = renderSweepTimeline() { return sweep }
        #endif
        let family = FichaTimelinePlanner.familyKind(for: context.family)
        let document = await resolveDocument(for: configuration, family: family)
        let payload = await fetcher.fetchWidgetPayload(for: document, family: family)
        let plan = FichaTimelinePlanner.planTimeline(
            for: document,
            data: payload.data,
            now: Date()
        )

        let entries = plan.entries.map { spec in
            FichaTimelineEntry(
                date: spec.date,
                document: document,
                data: spec.data,
                images: payload.images,
                relevance: spec.relevance?.timelineEntryRelevance
            )
        }

        return Timeline(entries: entries, policy: .after(plan.nextRefresh))
    }

    #if FICHA_RENDER_SWEEP
    /// `scripts/verify-widget-render.sh` only: one entry per preset at fixed times, so every preset is drawn by
    /// the real WidgetKit renderer. The script writes "<start epoch> <seconds per preset>" to the app group.
    private func renderSweepTimeline() -> Timeline<FichaTimelineEntry>? {
        guard
            let file = FileManager.default
                .containerURL(forSecurityApplicationGroupIdentifier: FichaStore.appGroupID)?
                .appendingPathComponent("render-sweep.txt"),
            let text = try? String(contentsOf: file, encoding: .utf8)
        else { return nil }
        let values = text.split(whereSeparator: \.isWhitespace).compactMap { Double($0) }
        guard values.count == 2 else { return nil }
        let glass = FichaPresets.all.filter(FichaCatalogFilter.isLiquidGlass)
        let others = FichaPresets.all.filter { !FichaCatalogFilter.isLiquidGlass($0) }
        let sample = others.enumerated().filter { $0.offset % 8 == 0 }.map(\.element)
        let entries = (glass + sample).enumerated().map { index, document in
            FichaTimelineEntry(
                date: Date(timeIntervalSince1970: values[0] + Double(index) * values[1]),
                document: document,
                data: FichaTimelinePlanner.sampleData(for: document),
                images: [:],
                relevance: nil
            )
        }
        try? (glass + sample).map(\.name).joined(separator: "\n")
            .write(to: file.deletingLastPathComponent().appendingPathComponent("render-sweep-names.txt"),
                   atomically: true, encoding: .utf8)
        return Timeline(entries: entries, policy: .never)
    }
    #endif

    @MainActor
    private func resolveDocument(
        for configuration: SelectFichaWidgetIntent,
        family: WidgetFamilyKind
    ) -> WidgetDocument {
        // Read-only: the extension must never seed/write shared storage (it could race the app's first launch).
        let store = FichaStore(seedPresets: false)
        return FichaTimelinePlanner.resolveDocument(
            selectedID: configuration.widget?.id,
            family: family,
            savedDocuments: store.documents
        )
    }
}

struct FichaWidgetEntryView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    var entry: FichaTimelineEntry

    var body: some View {
        // Applied only when needed: the document view already sets a document's own `widgetURL`, and WidgetKit
        // does not define what happens when a hierarchy has two.
        if let tapURL = FichaDeepLink.defaultTapURL(for: entry.document) {
            documentView.widgetURL(tapURL)
        } else {
            documentView
        }
    }

    private var documentView: some View {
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
        FichaTimelinePlanner.familyKind(for: widgetFamily, fallback: entry.document.family)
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
        .supportedFamilies(FichaTimelinePlanner.supportedWidgetKitFamilies)
        .contentMarginsDisabled()
    }
}
