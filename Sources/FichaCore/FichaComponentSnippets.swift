import Foundation

/// Curated, sizing-audit-clean composite building block ready for one-tap insertion
/// in the visual widget builder's Component Palette.
public struct FichaComponentSnippet: Identifiable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let summary: String
    public let systemImage: String
    public let tags: [String]
    private let builder: @Sendable () -> WidgetNode

    public init(
        id: String,
        title: String,
        summary: String,
        systemImage: String,
        tags: [String] = [],
        builder: @escaping @Sendable () -> WidgetNode
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.systemImage = systemImage
        self.tags = tags
        self.builder = builder
    }

    /// Synthesizes a fresh `WidgetNode` subtree with unique node IDs on each insertion.
    public func makeNode() -> WidgetNode {
        builder()
    }

    public var searchableText: String {
        ([title, summary, id] + tags).joined(separator: " ").lowercased()
    }

    public static func == (lhs: FichaComponentSnippet, rhs: FichaComponentSnippet) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

/// Curated Liquid Glass and WidgetKit composite blocks guaranteed to pass `FichaValidator`
/// and `FichaLayoutAuditor` with zero errors and zero warnings across all Home Screen families.
public enum FichaComponentSnippets {
    public static let all: [FichaComponentSnippet] = [
        liquidGlassMetricTile,
        liquidGlassPillBadge,
        liquidGlassHeaderRow,
        circularReadinessGauge,
        interactiveCounterStrip,
        dayProgressTile,
        liquidGlassActionDock,
        sparklineMetricCard
    ]

    public static let liquidGlassMetricTile = FichaComponentSnippet(
        id: "glass-metric-tile",
        title: "Liquid Glass Metric Tile",
        summary: "Frosted stat tile with icon, monospaced value, and label",
        systemImage: "sparkles.rectangle.stack",
        tags: ["liquid glass", "metric", "kpi", "tile", "card"]
    ) {
        WidgetNode(
            type: .vstack,
            spacing: 4,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 4,
                    alignment: .center,
                    children: [
                        WidgetNode(
                            type: .symbol,
                            systemName: "flame.fill",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", font: .size(11), weight: .semibold, accentable: true)
                        ),
                        WidgetNode(
                            type: .text,
                            text: "STREAK",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#CBD5E1", font: .size(10), weight: .semibold, lineLimit: 1)
                        )
                    ]
                ),
                WidgetNode(
                    type: .text,
                    text: "14d",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#FFFFFF", font: .size(22), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 14)
        )
    }

    public static let liquidGlassPillBadge = FichaComponentSnippet(
        id: "glass-pill-badge",
        title: "Liquid Glass Status Pill",
        summary: "Compact frosted capsule with symbol and live greeting",
        systemImage: "capsule.fill",
        tags: ["liquid glass", "pill", "status", "badge", "greeting"]
    ) {
        WidgetNode(
            type: .hstack,
            spacing: 5,
            alignment: .center,
            children: [
                WidgetNode(
                    type: .symbol,
                    systemName: "sparkles",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", font: .size(11), weight: .semibold, accentable: true)
                ),
                WidgetNode(
                    type: .text,
                    text: "{{date.greeting}}",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#F8FAFC", font: .size(11), weight: .semibold, design: .rounded, lineLimit: 1)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12)
        )
    }

    public static let liquidGlassHeaderRow = FichaComponentSnippet(
        id: "glass-header-row",
        title: "Studio Header Row",
        summary: "Section title on left with live monospaced clock on right",
        systemImage: "rectangle.topthird.inset.filled",
        tags: ["header", "clock", "time", "title", "row"]
    ) {
        WidgetNode(
            type: .hstack,
            spacing: 6,
            alignment: .center,
            children: [
                WidgetNode(
                    type: .symbol,
                    systemName: "circle.hexagongrid.fill",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", font: .size(12), weight: .semibold, accentable: true)
                ),
                WidgetNode(
                    type: .text,
                    text: "OVERVIEW",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#CBD5E1", font: .size(11), weight: .bold, design: .rounded, lineLimit: 1)
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .text,
                    text: "{{date.time}}",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#F8FAFC", font: .size(12), weight: .semibold, design: .rounded, lineLimit: 1, monospacedDigit: true)
                )
            ]
        )
    }

    public static let circularReadinessGauge = FichaComponentSnippet(
        id: "circular-readiness-gauge",
        title: "Circular Readiness Ring",
        summary: "Compact circular capacity gauge ready for scores or goals",
        systemImage: "gauge.with.dots.needle.67percent",
        tags: ["gauge", "ring", "readiness", "progress", "health"]
    ) {
        WidgetNode(
            type: .vstack,
            spacing: 4,
            alignment: .center,
            children: [
                WidgetNode(
                    type: .gauge,
                    label: "86",
                    value: 86,
                    minValue: 0,
                    maxValue: 100,
                    gaugeStyle: .circularCapacity,
                    modifiers: WidgetNodeModifiers(frame: WidgetFrame(width: 56, height: 56), accentable: true)
                ),
                WidgetNode(
                    type: .text,
                    text: "Readiness",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#CBD5E1", font: .size(10), weight: .semibold, lineLimit: 1)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 14)
        )
    }

    public static let interactiveCounterStrip = FichaComponentSnippet(
        id: "interactive-counter-strip",
        title: "Interactive Glass Counter",
        summary: "Decrement, live state readout, and increment AppIntent buttons",
        systemImage: "plus.forwardslash.minus",
        tags: ["interactive", "counter", "habit", "button", "state", "liquid glass"]
    ) {
        WidgetNode(
            type: .hstack,
            spacing: 8,
            alignment: .center,
            children: [
                WidgetNode(
                    type: .button,
                    systemName: "minus",
                    label: "",
                    action: WidgetNodeAction(type: .incrementState, stateKey: "count", delta: -1),
                    modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#F8FAFC", cornerRadius: 10)
                ),
                WidgetNode(
                    type: .text,
                    text: "{{state.count|0}}",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#FFFFFF", font: .size(18), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
                ),
                WidgetNode(
                    type: .button,
                    systemName: "plus",
                    label: "",
                    action: WidgetNodeAction(type: .incrementState, stateKey: "count", delta: 1),
                    modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#38BDF8", cornerRadius: 10, accentable: true)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 14)
        )
    }

    public static let dayProgressTile = FichaComponentSnippet(
        id: "day-progress-tile",
        title: "Day Progress Bar",
        summary: "Live elapsed-day readout using {{date.dayPercent}}",
        systemImage: "sun.horizon.fill",
        tags: ["progress", "day", "time", "percent", "liquid glass"]
    ) {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 4,
                    alignment: .center,
                    children: [
                        WidgetNode(
                            type: .text,
                            text: "Day Elapsed",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#CBD5E1", font: .size(11), weight: .medium, lineLimit: 1)
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .text,
                            text: "{{date.dayPercent}}%",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#FFFFFF", font: .size(12), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
                        )
                    ]
                ),
                WidgetNode(
                    type: .gauge,
                    label: "Day",
                    value: 50,
                    valueTemplate: "{{date.dayPercent}}",
                    minValue: 0,
                    maxValue: 100,
                    gaugeStyle: .linear,
                    modifiers: WidgetNodeModifiers(accentable: true)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 14)
        )
    }

    public static let liquidGlassActionDock = FichaComponentSnippet(
        id: "glass-action-dock",
        title: "Liquid Glass Action Dock",
        summary: "Dual interactive refresh & toggle pill bar",
        systemImage: "square.grid.2x2.fill",
        tags: ["dock", "launcher", "interactive", "liquid glass", "buttons"]
    ) {
        WidgetNode(
            type: .hstack,
            spacing: 8,
            alignment: .center,
            children: [
                WidgetNode(
                    type: .button,
                    systemName: "arrow.clockwise",
                    label: "Sync",
                    action: WidgetNodeAction(type: .refresh),
                    modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, foregroundHex: "#F8FAFC", cornerRadius: 12, font: .size(12), weight: .semibold)
                ),
                WidgetNode(
                    type: .toggle,
                    systemName: "bolt.fill",
                    label: "Focus",
                    action: WidgetNodeAction(type: .toggleState, stateKey: "focusMode"),
                    stateKey: "focusMode",
                    modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, foregroundHex: "#38BDF8", cornerRadius: 12, font: .size(12), weight: .semibold, accentable: true)
                )
            ]
        )
    }

    public static let sparklineMetricCard = FichaComponentSnippet(
        id: "glass-sparkline-card",
        title: "Sparkline Trend Card",
        summary: "Frosted metric header paired with a compact trend sparkline",
        systemImage: "chart.xyaxis.line",
        tags: ["sparkline", "chart", "trend", "metric", "liquid glass"]
    ) {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 4,
                    alignment: .center,
                    children: [
                        WidgetNode(
                            type: .text,
                            text: "7D TREND",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#CBD5E1", font: .size(10), weight: .semibold, lineLimit: 1)
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .badge,
                            text: "+12%",
                            systemName: "arrow.up.right",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .size(10), weight: .bold)
                        )
                    ]
                ),
                WidgetNode(
                    type: .sparkline,
                    values: [32, 41, 38, 52, 49, 64, 72],
                    modifiers: WidgetNodeModifiers(frame: WidgetFrame(height: 36), accentable: true)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 14)
        )
    }
}
