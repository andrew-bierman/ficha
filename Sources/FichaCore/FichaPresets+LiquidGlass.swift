import Foundation

/// Liquid Glass multi-family showcase presets (51–53).
extension FichaPresets {
    /// 51. Liquid Glass System Pulse (Small, Medium, Large)
    public static let glassSystemPulse = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111151")!,
        name: "Liquid Glass System Pulse",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"cpu":42,"memory":68,"latencyMs":18,"trend":[16,19,17,22,18,15,18]}
            """
        ),
        root: glassSystemPulseMediumRoot,
        familyLayouts: [
            .small: glassSystemPulseSmallRoot,
            .medium: glassSystemPulseMediumRoot,
            .large: glassSystemPulseLargeRoot
        ]
    )

    private static var glassSystemPulseSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 6,
                    children: [
                        WidgetNode(type: .symbol, systemName: "cpu.fill", modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", font: .style("subheadline"))),
                        WidgetNode(type: .text, text: "SYS PULSE", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "arrow.clockwise", action: WidgetNodeAction(type: .refresh), modifiers: WidgetNodeModifiers(padding: 4, cornerRadius: 8))
                    ]
                ),
                WidgetNode(type: .text, text: "{{cpu}}%", modifiers: WidgetNodeModifiers(font: .style("title"), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .sparkline, valuesKey: "trend", modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 28)))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSystemPulseMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 8,
                    children: [
                        WidgetNode(type: .badge, systemName: "cpu.fill", label: "Liquid Glass · System", modifiers: WidgetNodeModifiers(surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "arrow.clockwise", label: "Refresh", action: WidgetNodeAction(type: .refresh), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(
                            type: .vstack,
                            spacing: 4,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "CPU", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold)),
                                WidgetNode(type: .text, text: "{{cpu}}%", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true)),
                                WidgetNode(type: .gauge, value: 42, minValue: 0, maxValue: 100, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
                            ],
                            modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 14, frame: WidgetFrame(maxWidth: "infinity"))
                        ),
                        WidgetNode(
                            type: .vstack,
                            spacing: 4,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "Latency", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold)),
                                WidgetNode(type: .text, text: "{{latencyMs}} ms", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true)),
                                WidgetNode(type: .sparkline, valuesKey: "trend", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 22)))
                            ],
                            modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 14, frame: WidgetFrame(maxWidth: "infinity"))
                        )
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSystemPulseLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                glassSystemPulseMediumRoot,
                WidgetNode(
                    type: .vstack,
                    spacing: 6,
                    alignment: .leading,
                    children: [
                        WidgetNode(type: .text, text: "Memory Pressure · {{memory}}%", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .chart, valuesKey: "trend", chartType: .area, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 96)))
                    ],
                    modifiers: WidgetNodeModifiers(padding: 12, surface: .liquidGlass, cornerRadius: 16)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    /// 52. Liquid Glass Focus & Habits (Small, Medium, Lock Screen)
    public static let glassFocusDashboard = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111152")!,
        name: "Liquid Glass Focus & Habits",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#A855F7",
        background: .liquidGlass,
        dataSource: nil,
        root: glassFocusMediumRoot,
        familyLayouts: [
            .small: glassFocusSmallRoot,
            .medium: glassFocusMediumRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Focus",
                value: 3,
                minValue: 0,
                maxValue: 5,
                gaugeStyle: .circular,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "Deep Focus", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true)),
                    WidgetNode(type: .text, text: "Sessions: {{state.focus_sessions|3}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassFocusSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                WidgetNode(type: .badge, systemName: "sparkles", label: "Focus", modifiers: WidgetNodeModifiers(surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold)),
                WidgetNode(type: .text, text: "{{state.focus_sessions|3}} / 5", modifiers: WidgetNodeModifiers(font: .style("title"), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .button, systemName: "plus", label: "Log Session", action: WidgetNodeAction(type: .incrementState, stateKey: "focus_sessions", delta: 1), modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12, font: .style("caption"), weight: .semibold))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassFocusMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                WidgetNode(
                    type: .vstack,
                    spacing: 6,
                    alignment: .leading,
                    children: [
                        WidgetNode(type: .badge, systemName: "timer", label: "Deep Work", modifiers: WidgetNodeModifiers(surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold)),
                        WidgetNode(type: .text, text: "{{state.focus_sessions|3}} sessions", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .button, systemName: "plus.circle.fill", label: "Complete Block", action: WidgetNodeAction(type: .incrementState, stateKey: "focus_sessions", delta: 1), modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12, font: .style("caption"), weight: .semibold))
                    ],
                    modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 16, frame: WidgetFrame(maxWidth: "infinity"))
                ),
                WidgetNode(
                    type: .vstack,
                    spacing: 8,
                    alignment: .leading,
                    children: [
                        WidgetNode(type: .text, text: "Do Not Disturb", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .toggle, systemName: "moon.fill", label: "Quiet Mode", action: WidgetNodeAction(type: .toggleState, stateKey: "quiet_mode"), stateKey: "quiet_mode", modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12, font: .style("caption")))
                    ],
                    modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 16, frame: WidgetFrame(maxWidth: "infinity"))
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    /// 53. Liquid Glass Weather & UV (Small, Medium)
    public static let glassWeatherBriefing = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111153")!,
        name: "Liquid Glass Weather & UV",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F59E0B",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"city":"Denver","temp":"64°","condition":"Clear Sky","uv":5,"hourly":[54,57,61,64,66,63,58]}
            """
        ),
        root: glassWeatherMediumRoot,
        familyLayouts: [
            .small: glassWeatherSmallRoot,
            .medium: glassWeatherMediumRoot
        ]
    )

    private static var glassWeatherSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(type: .text, text: "{{city}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .symbol, systemName: "sun.max.fill", modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", font: .style("body")))
                    ]
                ),
                WidgetNode(type: .text, text: "{{temp}}", modifiers: WidgetNodeModifiers(font: .style("largeTitle"), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .gauge, label: "UV {{uv}}", value: 5, minValue: 0, maxValue: 11, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassWeatherMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                WidgetNode(
                    type: .vstack,
                    spacing: 4,
                    alignment: .leading,
                    children: [
                        WidgetNode(type: .badge, systemName: "sun.max.fill", label: "{{city}}", modifiers: WidgetNodeModifiers(surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold)),
                        WidgetNode(type: .text, text: "{{temp}}", modifiers: WidgetNodeModifiers(font: .style("largeTitle"), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{condition}} · UV {{uv}}", modifiers: WidgetNodeModifiers(font: .style("caption")))
                    ],
                    modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 16)
                ),
                WidgetNode(
                    type: .vstack,
                    spacing: 6,
                    alignment: .leading,
                    children: [
                        WidgetNode(type: .text, text: "Hourly", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "hourly", chartType: .line, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", frame: WidgetFrame(height: 76)))
                    ],
                    modifiers: WidgetNodeModifiers(padding: 10, surface: .liquidGlass, cornerRadius: 16, frame: WidgetFrame(maxWidth: "infinity"))
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }
}
