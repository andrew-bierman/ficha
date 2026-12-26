import WidgetKit
import SwiftUI
import AppIntents
import FormaCore

struct FormaTimelineEntry: TimelineEntry {
    let date: Date
    let document: WidgetDocument
    let data: [String: Any]
}

struct FormaTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> FormaTimelineEntry {
        FormaTimelineEntry(
            date: Date(),
            document: FormaPresets.minimalClock,
            data: [:]
        )
    }

    func snapshot(for configuration: SelectFormaWidgetIntent, in context: Context) async -> FormaTimelineEntry {
        let document = await resolveDocument(for: configuration)
        let data = await FormaDataFetcher().fetchData(for: document.dataSource)
        return FormaTimelineEntry(date: Date(), document: document, data: data)
    }

    func timeline(for configuration: SelectFormaWidgetIntent, in context: Context) async -> Timeline<FormaTimelineEntry> {
        let document = await resolveDocument(for: configuration)
        let data = await FormaDataFetcher().fetchData(for: document.dataSource)
        let now = Date()
        let entry = FormaTimelineEntry(date: now, document: document, data: data)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: max(5, document.refreshMinutes), to: now) ?? now.addingTimeInterval(1800)
        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }

    @MainActor
    private func resolveDocument(for configuration: SelectFormaWidgetIntent) -> WidgetDocument {
        let store = FormaStore()
        if let selectedID = configuration.widget?.id,
           let match = store.document(id: selectedID) {
            return match
        }
        return store.documents.first ?? FormaPresets.minimalClock
    }
}

struct FormaWidgetEntryView: View {
    var entry: FormaTimelineEntry

    var body: some View {
        FormaDocumentView(document: entry.document, data: entry.data, now: entry.date)
            .containerBackground(for: .widget) {
                Color.clear
            }
    }
}

@main
struct FormaWidget: Widget {
    let kind: String = "FormaWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: SelectFormaWidgetIntent.self,
            provider: FormaTimelineProvider()
        ) { entry in
            FormaWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Forma Widget")
        .description("Render any customizable JSON-driven Forma widget.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
