import SwiftUI

/// Reference sheet describing the declarative Ficha JSON schema.
struct SchemaHelpSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Widget Families") {
                    Text("small, medium, large, extraLarge, accessoryCircular, accessoryRectangular, accessoryInline")
                        .font(.system(.caption, design: .monospaced))
                    Text("Add \"familyLayouts\": { \"small\": { ... }, \"accessoryCircular\": { ... } } to adapt one document across sizes.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Node Types") {
                    Text("Layout: vstack, hstack, zstack, grid (columns, spacing), spacer, divider")
                        .font(.system(.caption, design: .monospaced))
                    Text("Content: text, liveDate (targetDate, dateStyle: timer|relative|offset|time|date), symbol, image (imageURL, contentMode: fit|fill), badge, shape (shapeKind: circle|capsule|roundedRectangle|rectangle)")
                        .font(.system(.caption, design: .monospaced))
                    Text("Data: gauge, sparkline, chart (chartType: bar|line|area, valuesKey, labelsKey, showAxes)")
                        .font(.system(.caption, design: .monospaced))
                    Text("Interactive: button (action: refresh|toggleState|incrementState|setState|webhook), toggle (stateKey), or url on any node for Link")
                        .font(.system(.caption, design: .monospaced))
                }

                Section("Document Options") {
                    Text("background: { \"type\": \"solid|gradient|system|liquidGlass\" }")
                        .font(.system(.caption, design: .monospaced))
                    Text("theme: Optional named style bundle (background, accentHex, foregroundHex, fontDesign, fontWeight, cornerRadius, border, spacing)")
                        .font(.caption)
                    Text("widgetURL: Deep link URL when tapping the widget")
                        .font(.caption)
                    Text("entriesPath: Key path to array of timeline entries with optional \"date\" field")
                        .font(.caption)
                    Text("relevance: { \"score\": 80, \"durationMinutes\": 60 } for Smart Stack")
                        .font(.caption)
                }

                Section("Modifiers & Templates") {
                    Text("modifiers: padding, background, surface (liquidGlass), foregroundHex, cornerRadius, frame, font, weight, design, lineLimit, opacity, border, accentable, monospacedDigit")
                        .font(.system(.caption, design: .monospaced))
                    Text("Templates: {{key.path | fallback}}, {{state.myKey}}, {{date.time}}, {{date.short}}, {{countdown.2026-12-31}}")
                        .font(.system(.caption, design: .monospaced))
                }
            }
            .navigationTitle("Ficha JSON Schema")
            .duoDisableVerticalToolbar()
            .toolbar {
                #if os(iOS) && compiler(>=6.4)
                if #available(iOS 27.0, *) {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark") { dismiss() }
                    }
                } else {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark") { dismiss() }
                    }
                }
                #else
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
                #endif
            }
        }
    }
}
