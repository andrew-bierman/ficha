import Foundation

/// Liquid Glass multi-family showcase presets (51–53) and shared Liquid Glass surface helpers.
extension FichaPresets {
    // MARK: - Shared Liquid Glass Builders

    static func glassBadge(
        _ text: String,
        systemName: String,
        accentHex: String? = nil,
        cornerRadius: Double = 10
    ) -> WidgetNode {
        WidgetNode(
            type: .badge,
            text: text,
            systemName: systemName,
            modifiers: WidgetNodeModifiers(
                padding: 6,
                surface: .liquidGlass,
                foregroundHex: accentHex,
                cornerRadius: cornerRadius,
                font: .style("caption2"),
                weight: .semibold,
                lineLimit: 1
            )
        )
    }

    static func glassIconRefreshButton(cornerRadius: Double = 10) -> WidgetNode {
        WidgetNode(
            type: .button,
            systemName: "arrow.clockwise",
            label: "",
            action: WidgetNodeAction(type: .refresh),
            modifiers: WidgetNodeModifiers(
                padding: 6,
                surface: .liquidGlass,
                cornerRadius: cornerRadius,
                font: .style("caption2"),
                weight: .semibold
            )
        )
    }

    static func glassCard(
        _ children: [WidgetNode],
        spacing: Double = 6,
        alignment: WidgetAlignment = .leading,
        padding: Double = 10,
        cornerRadius: Double = 16,
        frame: WidgetFrame? = WidgetFrame(maxWidth: "infinity"),
        url: String? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: spacing,
            alignment: alignment,
            children: children,
            url: url,
            modifiers: WidgetNodeModifiers(
                padding: padding,
                surface: .liquidGlass,
                cornerRadius: cornerRadius,
                frame: frame
            )
        )
    }

    // MARK: - 51. Liquid Glass System Pulse (Small, Medium, Large, ExtraLarge)

    public static let glassSystemPulse = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111151")!,
        name: "Liquid Glass System Pulse",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"cpu":42,"memory":68,"latencyMs":18,"disk":54,"trend":[16,19,17,22,18,15,18],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassSystemPulseMediumRoot,
        familyLayouts: [
            .small: glassSystemPulseSmallRoot,
            .medium: glassSystemPulseMediumRoot,
            .large: glassSystemPulseLargeRoot,
            .extraLarge: glassSystemPulseExtraLargeRoot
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
                        glassIconRefreshButton(cornerRadius: 8)
                    ]
                ),
                WidgetNode(type: .text, text: "{{cpu}}%", modifiers: WidgetNodeModifiers(font: .style("title"), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .sparkline, valuesKey: "trend", modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 28)))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSystemPulseCoreRows: [WidgetNode] {
        [
            WidgetNode(
                type: .hstack,
                spacing: 8,
                children: [
                    glassBadge("System Pulse", systemName: "cpu.fill"),
                    WidgetNode(type: .spacer),
                    WidgetNode(
                        type: .button,
                        systemName: "arrow.clockwise",
                        label: "Refresh",
                        action: WidgetNodeAction(type: .refresh),
                        modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"))
                    )
                ]
            ),
            WidgetNode(
                type: .hstack,
                spacing: 10,
                children: [
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "CPU", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold)),
                            WidgetNode(type: .text, text: "{{cpu}}%", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true)),
                            WidgetNode(type: .gauge, label: "Load", valueTemplate: "{{cpu}}", minValue: 0, maxValue: 100, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
                        ],
                        spacing: 4,
                        cornerRadius: 14
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "Latency", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold)),
                            WidgetNode(type: .text, text: "{{latencyMs}} ms", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true)),
                            WidgetNode(type: .sparkline, valuesKey: "trend", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 22)))
                        ],
                        spacing: 4,
                        cornerRadius: 14
                    )
                ]
            )
        ]
    }

    private static var glassSystemPulseMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: glassSystemPulseCoreRows,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSystemPulseLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: glassSystemPulseCoreRows + [
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "Memory Pressure · {{memory}}%", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "Disk {{disk}}%", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .medium, monospacedDigit: true))
                            ]
                        ),
                        WidgetNode(type: .chart, valuesKey: "trend", chartType: .area, labelsKey: "days", modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 8,
                    padding: 12,
                    cornerRadius: 16
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSystemPulseExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 14,
            children: [
                WidgetNode(
                    type: .vstack,
                    spacing: 12,
                    alignment: .leading,
                    children: glassSystemPulseCoreRows + [
                        WidgetNode(
                            type: .hstack,
                            spacing: 10,
                            children: [
                                glassCard(
                                    [
                                        WidgetNode(type: .gauge, label: "Memory", valueTemplate: "{{memory}}", minValue: 0, maxValue: 100, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7"))
                                    ],
                                    alignment: .center,
                                    cornerRadius: 14
                                ),
                                glassCard(
                                    [
                                        WidgetNode(type: .gauge, label: "Disk", valueTemplate: "{{disk}}", minValue: 0, maxValue: 100, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399"))
                                    ],
                                    alignment: .center,
                                    cornerRadius: 14
                                )
                            ]
                        )
                    ],
                    modifiers: WidgetNodeModifiers(frame: WidgetFrame(maxWidth: "infinity"))
                ),
                glassCard(
                    [
                        glassBadge("7-Day Latency (ms)", systemName: "waveform.path.ecg"),
                        WidgetNode(type: .chart, valuesKey: "trend", chartType: .area, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 220)))
                    ],
                    spacing: 10,
                    padding: 14,
                    cornerRadius: 18
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        )
    }

    // MARK: - 52. Liquid Glass Focus & Habits (Small, Medium, Large, Lock Screen)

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
            .large: glassFocusLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Focus",
                value: 3,
                valueTemplate: "{{state.focus_sessions|3}}",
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
                    WidgetNode(type: .text, text: "Sessions: {{state.focus_sessions|3}} / 5", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "Focus · {{state.focus_sessions|3}}/5 blocks",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            )
        ]
    )

    private static var glassFocusSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("Focus", systemName: "sparkles"),
                WidgetNode(type: .text, text: "{{state.focus_sessions|3}} / 5", modifiers: WidgetNodeModifiers(font: .style("title"), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .button,
                    systemName: "plus",
                    label: "Log Session",
                    action: WidgetNodeAction(type: .incrementState, stateKey: "focus_sessions", delta: 1),
                    modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12, font: .style("caption"), weight: .semibold)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassFocusMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("Deep Work", systemName: "timer"),
                    WidgetNode(type: .text, text: "{{state.focus_sessions|3}} sessions", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true)),
                    WidgetNode(
                        type: .button,
                        systemName: "plus.circle.fill",
                        label: "Complete Block",
                        action: WidgetNodeAction(type: .incrementState, stateKey: "focus_sessions", delta: 1),
                        modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12, font: .style("caption"), weight: .semibold)
                    )
                ],
                spacing: 6
            ),
            glassCard(
                [
                    WidgetNode(type: .text, text: "Do Not Disturb", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                    WidgetNode(
                        type: .toggle,
                        systemName: "moon.fill",
                        label: "Quiet Mode",
                        action: WidgetNodeAction(type: .toggleState, stateKey: "quiet_mode"),
                        stateKey: "quiet_mode",
                        modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12, font: .style("caption"))
                    ),
                    WidgetNode(type: .gauge, label: "Daily Target", value: 3, valueTemplate: "{{state.focus_sessions|3}}", minValue: 0, maxValue: 5, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7"))
                ],
                spacing: 8
            )
        ]
    }

    private static var glassFocusMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassFocusMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassFocusLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassFocusMediumColumns),
                glassCard(
                    [
                        glassBadge("Ritual Checklist", systemName: "checklist"),
                        WidgetNode(
                            type: .toggle,
                            systemName: "tray.full.fill",
                            label: "Inbox Zero",
                            action: WidgetNodeAction(type: .toggleState, stateKey: "focus_inbox_zero"),
                            stateKey: "focus_inbox_zero",
                            modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption"))
                        ),
                        WidgetNode(
                            type: .toggle,
                            systemName: "figure.walk",
                            label: "Midday Walk",
                            action: WidgetNodeAction(type: .toggleState, stateKey: "focus_walk"),
                            stateKey: "focus_walk",
                            modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption"))
                        )
                    ],
                    spacing: 8,
                    padding: 12,
                    cornerRadius: 16
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 53. Liquid Glass Weather & UV (Small, Medium, Large, Lock Screen)

    public static let glassWeatherBriefing = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111153")!,
        name: "Liquid Glass Weather & UV",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F59E0B",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"city":"Denver","temp":"64°","high":"68°","low":"46°","condition":"Clear Sky","uv":5,"humidity":"38%","wind":"8 mph","hourly":[54,57,61,64,66,63,58],"hours":["9a","11a","1p","3p","5p","7p","9p"]}
            """
        ),
        root: glassWeatherMediumRoot,
        familyLayouts: [
            .small: glassWeatherSmallRoot,
            .medium: glassWeatherMediumRoot,
            .large: glassWeatherLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "UV",
                value: 5,
                valueTemplate: "{{uv}}",
                minValue: 0,
                maxValue: 11,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{city}} · {{temp}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{condition}} · UV {{uv}}", modifiers: WidgetNodeModifiers(font: .style("caption")))
                ]
            )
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
                WidgetNode(type: .gauge, label: "UV {{uv}}", value: 5, valueTemplate: "{{uv}}", minValue: 0, maxValue: 11, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassWeatherMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("{{city}}", systemName: "sun.max.fill"),
                    WidgetNode(type: .text, text: "{{temp}}", modifiers: WidgetNodeModifiers(font: .style("largeTitle"), weight: .bold, design: .rounded, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{condition}} · UV {{uv}}", modifiers: WidgetNodeModifiers(font: .style("caption")))
                ],
                spacing: 4,
                frame: nil
            ),
            glassCard(
                [
                    WidgetNode(type: .text, text: "Hourly", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold)),
                    WidgetNode(type: .chart, valuesKey: "hourly", chartType: .line, labelsKey: "hours", modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", frame: WidgetFrame(height: 76)))
                ],
                spacing: 6
            )
        ]
    }

    private static var glassWeatherMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassWeatherMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassWeatherLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassWeatherMediumColumns),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "HIGH / LOW", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .text, text: "{{high}} / {{low}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, design: .rounded, monospacedDigit: true))
                            ],
                            spacing: 4,
                            cornerRadius: 14
                        ),
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "HUMIDITY", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .text, text: "{{humidity}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, design: .rounded, monospacedDigit: true))
                            ],
                            spacing: 4,
                            cornerRadius: 14
                        ),
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "WIND", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .text, text: "{{wind}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, design: .rounded, monospacedDigit: true))
                            ],
                            spacing: 4,
                            cornerRadius: 14
                        )
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .gauge, label: "UV Index {{uv}} of 11", value: 5, valueTemplate: "{{uv}}", minValue: 0, maxValue: 11, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
                    ],
                    padding: 12,
                    cornerRadius: 14
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }
}
