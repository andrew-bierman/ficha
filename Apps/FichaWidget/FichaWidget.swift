import WidgetKit
import SwiftUI
import AppIntents
import FichaCore

struct FichaTimelineEntry: TimelineEntry {
    let date: Date
    let document: WidgetDocument
    let data: [String: Any]
}

struct FichaTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> FichaTimelineEntry {
        FichaTimelineEntry(
            date: Date(),
            document: FichaPresets.minimalClock,
            data: [:]
        )
    }

    func snapshot(for configuration: SelectFichaWidgetIntent, in context: Context) async -> FichaTimelineEntry {
        let document = await resolveDocument(for: configuration)
        let data = await FichaDataFetcher().fetchData(for: document.dataSource)
        return FichaTimelineEntry(date: Date(), document: document, data: data)
    }

    func timeline(for configuration: SelectFichaWidgetIntent, in context: Context) async -> Timeline<FichaTimelineEntry> {
        let document = await resolveDocument(for: configuration)
        let data = await FichaDataFetcher().fetchData(for: document.dataSource)
        let now = Date()
        let entry = FichaTimelineEntry(date: now, document: document, data: data)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: max(5, document.refreshMinutes), to: now) ?? now.addingTimeInterval(1800)
        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }

    @MainActor
    private func resolveDocument(for configuration: SelectFichaWidgetIntent) -> WidgetDocument {
        let store = FichaStore()
        if let selectedID = configuration.widget?.id,
           let match = store.document(id: selectedID) {
            return match
        }
        return store.documents.first ?? FichaPresets.minimalClock
    }
}

struct FichaWidgetEntryView: View {
    var entry: FichaTimelineEntry

    var body: some View {
        FichaDocumentView(document: entry.document, data: entry.data, now: entry.date)
            .containerBackground(for: .widget) {
                Color.clear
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
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
