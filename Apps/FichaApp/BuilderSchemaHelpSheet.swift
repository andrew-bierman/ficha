import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

private struct SchemaReferenceItem: Identifiable {
    let id: String
    let section: String
    let title: String
    let detail: String
    let code: String?
    let searchableText: String

    init(id: String, section: String, title: String, detail: String, code: String? = nil) {
        self.id = id
        self.section = section
        self.title = title
        self.detail = detail
        self.code = code
        self.searchableText = "\(section) \(title) \(detail) \(code ?? "")".lowercased()
    }
}

private enum SchemaReferenceCatalog {
    static let sections: [String] = [
        "Quick-Copy Snippets",
        "Widget Families",
        "Node Types",
        "Document Options",
        "Modifiers & Templates"
    ]

    static let items: [SchemaReferenceItem] = [
        SchemaReferenceItem(
            id: "snippet-liquid-glass",
            section: "Quick-Copy Snippets",
            title: "Liquid Glass Greeting Card",
            detail: "Uses built-in date.greeting, date.time, and a padded Liquid Glass surface.",
            code: """
            {
              "type": "vstack",
              "alignment": "leading",
              "spacing": 6,
              "modifiers": { "padding": 14, "cornerRadius": 18, "surface": "liquidGlass" },
              "children": [
                { "type": "text", "text": "{{date.greeting}}", "modifiers": { "font": { "style": "caption" }, "weight": "semibold" } },
                { "type": "text", "text": "{{date.time}}", "modifiers": { "font": { "size": 34 }, "weight": "bold", "monospacedDigit": true } }
              ]
            }
            """
        ),
        SchemaReferenceItem(
            id: "snippet-family-layouts",
            section: "Quick-Copy Snippets",
            title: "Multi-Family Adaptive Layouts",
            detail: "Override layouts per WidgetKit family so one widget adapts cleanly to Home & Lock Screen.",
            code: """
            "familyLayouts": {
              "small": { "type": "vstack", "modifiers": { "padding": 14 }, "children": [{ "type": "text", "text": "{{date.short}}" }] },
              "accessoryCircular": { "type": "gauge", "gaugeStyle": "circular", "valueTemplate": "{{date.dayProgress}}", "label": "Day" }
            }
            """
        ),
        SchemaReferenceItem(
            id: "snippet-interactive-button",
            section: "Quick-Copy Snippets",
            title: "Interactive State Toggle & Counter Button",
            detail: "Mutate widget state locally via AppIntents without launching the host app.",
            code: """
            {
              "type": "button",
              "systemName": "plus.circle.fill",
              "label": "Count {{state.taps | 0}}",
              "stateKey": "taps",
              "action": { "type": "incrementState", "stateKey": "taps", "delta": 1 },
              "modifiers": { "padding": 8, "cornerRadius": 10, "surface": "liquidGlass" }
            }
            """
        ),
        SchemaReferenceItem(
            id: "snippet-chart-series",
            section: "Quick-Copy Snippets",
            title: "Data-Backed Bar Chart",
            detail: "Binds numeric values and axis labels directly from JSON key paths.",
            code: """
            {
              "type": "chart",
              "chartType": "bar",
              "valuesKey": "metrics.weekly",
              "labelsKey": "metrics.days",
              "showAxes": true
            }
            """
        ),
        SchemaReferenceItem(
            id: "families-supported",
            section: "Widget Families",
            title: "Supported Families",
            detail: "Add \"familyLayouts\": { \"small\": { ... }, \"accessoryCircular\": { ... } } to adapt one document across sizes.",
            code: "small, medium, large, extraLarge, accessoryCircular, accessoryRectangular, accessoryInline"
        ),
        SchemaReferenceItem(
            id: "nodes-layout",
            section: "Node Types",
            title: "Layout Containers",
            detail: "Compose responsive stacks, multi-column grids, spacers, and hairline dividers.",
            code: "vstack, hstack, zstack, grid (columns, spacing), spacer, divider"
        ),
        SchemaReferenceItem(
            id: "nodes-content",
            section: "Node Types",
            title: "Content Primitives",
            detail: "Display templated text, live ticking clocks/timers, SF Symbols, remote images, badges, and vector shapes.",
            code: "text, liveDate (targetDate, dateStyle: timer|relative|offset|time|date), symbol, image (imageURL, contentMode: fit|fill), badge, shape (circle|capsule|roundedRectangle|rectangle)"
        ),
        SchemaReferenceItem(
            id: "nodes-data",
            section: "Node Types",
            title: "Data Visualization",
            detail: "Linear or circular gauges, gradient sparklines, and Swift Charts bar/line/area graphs.",
            code: "gauge (linear|circular|circularCapacity), sparkline (valuesKey), chart (bar|line|area, valuesKey, labelsKey, showAxes)"
        ),
        SchemaReferenceItem(
            id: "nodes-interactive",
            section: "Node Types",
            title: "Interactive Actions & Links",
            detail: "Run AppIntent actions, persist widget state keys, or attach url on any node for Link.",
            code: "button (action: refresh|toggleState|incrementState|setState|webhook), toggle (stateKey), url"
        ),
        SchemaReferenceItem(
            id: "doc-background-theme",
            section: "Document Options",
            title: "Background & Theme",
            detail: "Attach an optional theme bundle (background, accentHex, foregroundHex, fontDesign, fontWeight, cornerRadius, border, spacing).",
            code: "background: { \"type\": \"solid|gradient|system|liquidGlass\" }"
        ),
        SchemaReferenceItem(
            id: "doc-timeline-relevance",
            section: "Document Options",
            title: "Deep Links, Multi-Entry Timelines & Smart Stack",
            detail: "Set widgetURL for tap deep links, entriesPath for scheduled timeline arrays, and relevance for Smart Stack ranking.",
            code: "widgetURL, entriesPath, relevance: { \"score\": 80, \"durationMinutes\": 60 }"
        ),
        SchemaReferenceItem(
            id: "mod-list",
            section: "Modifiers & Templates",
            title: "Node Modifiers",
            detail: "Apply typography, color, layout frames, borders, Liquid Glass surfaces, and WidgetKit accenting.",
            code: "padding, background, surface (liquidGlass), foregroundHex, cornerRadius, frame, font, weight, design, lineLimit, opacity, border, accentable, monospacedDigit"
        ),
        SchemaReferenceItem(
            id: "mod-templates",
            section: "Modifiers & Templates",
            title: "Built-In & Data Template Tokens",
            detail: "Use | fallback for resilient placeholders when JSON keys are absent or offline.",
            code: "{{key.path | fallback}}, {{state.myKey}}, {{date.time}}, {{date.time12}}, {{date.short}}, {{date.greeting}}, {{date.dayProgress}}, {{date.dayPercent}}, {{date.monthPercent}}, {{date.yearPercent}}, {{countdown.2026-12-31}}"
        )
    ]
}

/// Searchable reference sheet describing the declarative Ficha JSON schema with copyable snippets.
struct SchemaHelpSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var copiedItemID: String? = nil
    @State private var copyToken = 0

    private var filteredSections: [(title: String, items: [SchemaReferenceItem])] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return SchemaReferenceCatalog.sections.compactMap { section in
            let matches = SchemaReferenceCatalog.items.filter { item in
                guard item.section == section else { return false }
                return query.isEmpty || item.searchableText.contains(query)
            }
            return matches.isEmpty ? nil : (title: section, items: matches)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if filteredSections.isEmpty {
                    ContentUnavailableView {
                        Label("No Schema Matches", systemImage: "magnifyingglass")
                    } description: {
                        Text("Try searching for liquidGlass, chart, familyLayouts, or date.greeting.")
                    } actions: {
                        Button("Clear Search", systemImage: "xmark.circle") {
                            searchText = ""
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    ForEach(filteredSections, id: \.title) { section in
                        Section(section.title) {
                            ForEach(section.items) { item in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(alignment: .firstTextBaseline) {
                                        Text(item.title)
                                            .font(.subheadline.weight(.semibold))
                                        Spacer()
                                        if let code = item.code {
                                            Button(
                                                copiedItemID == item.id ? "Copied" : "Copy",
                                                systemImage: copiedItemID == item.id ? "checkmark" : "doc.on.doc"
                                            ) {
                                                copyCode(code, id: item.id)
                                            }
                                            .font(.caption.weight(.medium))
                                            .buttonStyle(.borderless)
                                        }
                                    }
                                    Text(item.detail)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    if let code = item.code {
                                        Text(code)
                                            .font(.system(.caption2, design: .monospaced))
                                            .textSelection(.enabled)
                                            .padding(8)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Ficha JSON Schema")
            .searchable(text: $searchText, prompt: "Search schema, modifiers, or tokens")
            .duoDisableVerticalToolbar()
            .task(id: copyToken) {
                guard copiedItemID != nil else { return }
                try? await Task.sleep(for: .seconds(1.8))
                if !Task.isCancelled { copiedItemID = nil }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
    }

    private func copyCode(_ code: String, id: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = code
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code, forType: .string)
        #endif
        copiedItemID = id
        copyToken += 1
    }
}
