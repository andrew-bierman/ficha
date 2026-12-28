import SwiftUI
import FichaCore

/// Sensible starter nodes for each of the 17 `WidgetNodeType` primitives.
enum BuilderNodeDefaults {
    static func node(for type: WidgetNodeType) -> WidgetNode {
        switch type {
        case .vstack:
            return WidgetNode(type: .vstack, spacing: 8, children: [])
        case .hstack:
            return WidgetNode(type: .hstack, spacing: 8, children: [])
        case .zstack:
            return WidgetNode(type: .zstack, children: [])
        case .grid:
            return WidgetNode(type: .grid, spacing: 8, children: [], columns: 2)
        case .spacer:
            return WidgetNode(type: .spacer)
        case .divider:
            return WidgetNode(type: .divider)
        case .text:
            return WidgetNode(type: .text, text: "Hello")
        case .liveDate:
            return WidgetNode(type: .liveDate, targetDate: nil, dateStyle: .relative)
        case .symbol:
            return WidgetNode(type: .symbol, systemName: "star.fill")
        case .image:
            return WidgetNode(type: .image, imageURL: nil, contentMode: .fit)
        case .gauge:
            return WidgetNode(
                type: .gauge,
                label: "Gauge",
                value: 0.5,
                minValue: 0,
                maxValue: 1,
                gaugeStyle: .linear
            )
        case .badge:
            return WidgetNode(type: .badge, text: "NEW", systemName: "sparkles")
        case .sparkline:
            return WidgetNode(type: .sparkline, values: [0.2, 0.5, 0.4, 0.8, 0.6, 0.9])
        case .chart:
            return WidgetNode(
                type: .chart,
                values: [3, 5, 2, 6],
                chartType: .bar,
                labels: ["A", "B", "C", "D"]
            )
        case .shape:
            return WidgetNode(type: .shape, shapeKind: .circle, cornerRadius: 8)
        case .button:
            return WidgetNode(
                type: .button,
                systemName: "hand.tap",
                label: "Tap",
                action: WidgetNodeAction(type: .refresh)
            )
        case .toggle:
            return WidgetNode(type: .toggle, label: "Toggle", value: 0, stateKey: "toggle")
        }
    }
}

/// Fallback add-component picker grouping all 17 node primitives.
struct BuilderAddComponentSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onAdd: (WidgetNodeType) -> Void

    private struct ComponentGroup: Identifiable {
        let id: String
        let types: [WidgetNodeType]
    }

    private static let groups: [ComponentGroup] = [
        ComponentGroup(id: "Layout", types: [.vstack, .hstack, .zstack, .grid, .spacer, .divider]),
        ComponentGroup(id: "Content", types: [.text, .liveDate, .symbol, .image, .badge, .shape]),
        ComponentGroup(id: "Data Viz", types: [.gauge, .sparkline, .chart]),
        ComponentGroup(id: "Interactive", types: [.button, .toggle])
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(Self.groups) { group in
                    Section(group.id) {
                        ForEach(group.types, id: \.self) { type in
                            Button {
                                onAdd(type)
                                dismiss()
                            } label: {
                                Label(type.layerDisplayName, systemImage: type.layerSystemImage)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Component")
            .duoDisableVerticalToolbar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
            }
        }
    }
}
