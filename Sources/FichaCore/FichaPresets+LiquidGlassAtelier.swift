import Foundation

/// Widgetsmith & Ro-class Liquid Glass Atelier catalog presets (76–85), leveraging live
/// `{{date.greeting}}`, `{{date.dayPercent}}`, `{{date.monthPercent}}`, and `{{date.yearPercent}}`
/// tokens alongside multi-family Home Screen, Desktop Extra Large, and Lock Screen / StandBy layouts.
extension FichaPresets {
    // MARK: - 76. Liquid Glass Morning Briefing

    public static let glassMorningBriefing = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111176")!,
        name: "Liquid Glass Morning Briefing",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#F59E0B",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"temp":"68°","condition":"Clear","event1Time":"09:30","event1Title":"Product Review","event2Time":"13:00","event2Title":"Design Pairing","event3Time":"16:00","event3Title":"Ship Release","focusNote":"Finalize Liquid Glass catalog"}
            """
        ),
        root: glassMorningBriefingMediumRoot,
        familyLayouts: [
            .small: glassMorningBriefingSmallRoot,
            .medium: glassMorningBriefingMediumRoot,
            .large: glassMorningBriefingLargeRoot,
            .extraLarge: glassMorningBriefingExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{date.greeting}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true)),
                    WidgetNode(type: .text, text: "{{temp}} · {{event1Time}} {{event1Title}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{date.greeting}} · {{temp}} · {{date.dayPercent}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            )
        ],
        relevance: WidgetRelevance(score: 86, durationMinutes: 180)
    )

    private static var glassMorningBriefingSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("{{temp}} · {{condition}}", systemName: "sun.horizon.fill", accentHex: "#F59E0B"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{date.greeting}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, lineLimit: 1)),
                WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Day {{date.dayPercent}} · {{event1Time}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassMorningBriefingMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("{{temp}} {{condition}}", systemName: "sun.horizon.fill", accentHex: "#F59E0B"),
                        WidgetNode(type: .text, text: "{{date.greeting}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(32), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "{{date.dayPercent}}", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
                    ],
                    spacing: 4,
                    frame: WidgetFrame(width: 148)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "TODAY · {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .text, text: "{{event1Time}}  {{event1Title}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{event2Time}}  {{event2Title}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{event3Time}}  {{event3Title}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
                    ],
                    spacing: 6
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassMorningBriefingLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{date.greeting}}", systemName: "sun.horizon.fill", accentHex: "#F59E0B"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{temp}} · {{condition}}", systemName: "sun.max.fill", accentHex: "#F59E0B")
                    ]
                ),
                WidgetNode(
                    type: .hstack,
                    spacing: 12,
                    children: [
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "{{date.weekday}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                                WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(40), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                                WidgetNode(type: .text, text: "{{date.month}} {{date.day}}, {{date.year}}", modifiers: WidgetNodeModifiers(font: .style("caption2")))
                            ],
                            spacing: 4
                        ),
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "DAY ELAPSED", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .gauge, label: "{{date.dayPercent}}", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B")),
                                WidgetNode(type: .text, text: "{{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, monospacedDigit: true))
                            ],
                            spacing: 4,
                            alignment: .center,
                            frame: WidgetFrame(width: 112)
                        )
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "AGENDA & TOP PRIORITY", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .text, text: "{{event1Time}} · {{event1Title}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{event2Time}} · {{event2Title}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{event3Time}} · {{event3Title}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .divider),
                        WidgetNode(type: .text, text: "Focus: {{focusNote}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .medium, lineLimit: 1))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassMorningBriefingExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("{{date.greeting}}", systemName: "sun.horizon.fill", accentHex: "#F59E0B"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(76), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{date.weekday}}, {{date.month}} {{date.day}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .semibold)),
                        WidgetNode(type: .gauge, label: "Day {{date.dayPercent}}", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
                    ],
                    spacing: 10,
                    padding: 18
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "TODAY'S SCHEDULE", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                                WidgetNode(type: .spacer),
                                glassBadge("{{temp}} · {{condition}}", systemName: "sun.max.fill", accentHex: "#F59E0B")
                            ]
                        ),
                        WidgetNode(type: .text, text: "{{event1Time}}  {{event1Title}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{event2Time}}  {{event2Title}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{event3Time}}  {{event3Title}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .divider),
                        WidgetNode(type: .text, text: "Top Focus · {{focusNote}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .medium, lineLimit: 2))
                    ],
                    spacing: 10,
                    padding: 18
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 77. Liquid Glass Year Progress Editorial

    public static let glassYearProgressEditorial = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111177")!,
        name: "Liquid Glass Year Progress Editorial",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#A855F7",
        background: .liquidGlass,
        root: glassYearEditorialMediumRoot,
        familyLayouts: [
            .small: glassYearEditorialSmallRoot,
            .medium: glassYearEditorialMediumRoot,
            .large: glassYearEditorialLargeRoot,
            .extraLarge: glassYearEditorialExtraLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Year",
                valueTemplate: "{{date.yearProgress}}",
                minValue: 0,
                maxValue: 1,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{date.year}} · {{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Month {{date.monthPercent}} · Day {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassYearEditorialSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("{{date.year}}", systemName: "calendar.badge.clock", accentHex: "#A855F7"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .serif, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .gauge, label: "Year", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7")),
                WidgetNode(type: .text, text: "{{date.month}} {{date.monthPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassYearEditorialMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("{{date.year}} Horizon", systemName: "hourglass", accentHex: "#A855F7"),
                        WidgetNode(type: .text, text: "{{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .serif, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{date.short}} · {{date.weekdayShort}}", modifiers: WidgetNodeModifiers(font: .style("caption2")))
                    ],
                    spacing: 4,
                    frame: WidgetFrame(width: 146)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Day · {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                        WidgetNode(type: .text, text: "{{date.month}} · {{date.monthPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Month", valueTemplate: "{{date.monthProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "{{date.year}} · {{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Year", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7"))
                    ],
                    spacing: 4
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassYearEditorialLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Time Horizon · {{date.year}}", systemName: "hourglass", accentHex: "#A855F7"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{date.iso}}", modifiers: WidgetNodeModifiers(font: .style("caption"), design: .monospaced, monospacedDigit: true))
                    ]
                ),
                WidgetNode(type: .text, text: "{{date.yearPercent}} of {{date.year}}", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .serif, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(
                    type: .grid,
                    spacing: 10,
                    children: [
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "DAY", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                                WidgetNode(type: .text, text: "{{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))
                            ],
                            spacing: 6,
                            alignment: .center
                        ),
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "MONTH", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .gauge, label: "Month", valueTemplate: "{{date.monthProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                                WidgetNode(type: .text, text: "{{date.monthPercent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))
                            ],
                            spacing: 6,
                            alignment: .center
                        ),
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "YEAR", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .gauge, label: "Year", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7")),
                                WidgetNode(type: .text, text: "{{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))
                            ],
                            spacing: 6,
                            alignment: .center
                        )
                    ],
                    columns: 3
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{date.greeting}} — {{date.weekday}}, {{date.month}} {{date.day}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .medium, design: .serif, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "Annual Progress", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7"))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassYearEditorialExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 16,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{date.year}} Editorial Horizon", systemName: "hourglass", accentHex: "#A855F7"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{date.greeting}} · {{date.short}}", systemName: "sparkles", accentHex: "#38BDF8")
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 14,
                    children: [
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "DAY PROGRESS", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                                WidgetNode(type: .text, text: "{{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .size(52), weight: .bold, design: .serif, monospacedDigit: true)),
                                WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                                WidgetNode(type: .text, text: "Clock {{date.time}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                            ],
                            spacing: 8,
                            padding: 16
                        ),
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "MONTH PROGRESS", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                                WidgetNode(type: .text, text: "{{date.monthPercent}}", modifiers: WidgetNodeModifiers(font: .size(52), weight: .bold, design: .serif, monospacedDigit: true)),
                                WidgetNode(type: .gauge, label: "Month", valueTemplate: "{{date.monthProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                                WidgetNode(type: .text, text: "{{date.month}} {{date.day}}", modifiers: WidgetNodeModifiers(font: .style("caption")))
                            ],
                            spacing: 8,
                            padding: 16
                        ),
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "YEAR PROGRESS", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                                WidgetNode(type: .text, text: "{{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .size(52), weight: .bold, design: .serif, monospacedDigit: true)),
                                WidgetNode(type: .gauge, label: "Year", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7")),
                                WidgetNode(type: .text, text: "{{date.iso}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                            ],
                            spacing: 8,
                            padding: 16
                        )
                    ],
                    columns: 3
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 78. Liquid Glass Clinical Biometrics (Ro-class)

    public static let glassRoBiometricsVitals = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111178")!,
        name: "Liquid Glass Clinical Biometrics",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#10B981",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"vo2Max":"48.4","rhr":"52 bpm","spo2":"99%","hrv":"72 ms","vitalScore":93,"hrvSeries":[62,65,64,69,71,70,72],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassBiometricsMediumRoot,
        familyLayouts: [
            .small: glassBiometricsSmallRoot,
            .medium: glassBiometricsMediumRoot,
            .large: glassBiometricsLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Vitals",
                valueTemplate: "{{vitalScore}}",
                minValue: 0,
                maxValue: 100,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "Vitals {{vitalScore}} · VO2 {{vo2Max}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "RHR {{rhr}} · SpO2 {{spo2}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassBiometricsSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("Biometrics", systemName: "waveform.path.ecg", accentHex: "#10B981"),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(type: .gauge, label: "Score", valueTemplate: "{{vitalScore}}", minValue: 0, maxValue: 100, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#10B981")),
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "{{rhr}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, monospacedDigit: true)),
                                WidgetNode(type: .text, text: "SpO2 {{spo2}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                            ]
                        )
                    ]
                ),
                WidgetNode(type: .text, text: "VO2 {{vo2Max}} · HRV {{hrv}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassBiometricsMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Vitals", systemName: "waveform.path.ecg", accentHex: "#10B981"),
                        WidgetNode(type: .gauge, label: "Score", valueTemplate: "{{vitalScore}}", minValue: 0, maxValue: 100, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#10B981")),
                        WidgetNode(type: .text, text: "VO2 Max {{vo2Max}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true))
                    ],
                    spacing: 6,
                    alignment: .center,
                    frame: WidgetFrame(width: 118)
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "HRV {{hrv}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "SpO2 {{spo2}}", modifiers: WidgetNodeModifiers(foregroundHex: "#10B981", font: .style("caption"), weight: .bold, monospacedDigit: true))
                            ]
                        ),
                        WidgetNode(type: .sparkline, valuesKey: "hrvSeries", modifiers: WidgetNodeModifiers(foregroundHex: "#10B981", frame: WidgetFrame(height: 46, maxWidth: "infinity"))),
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "RHR {{rhr}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .toggle, systemName: "checkmark.circle.fill", label: "Logged", action: WidgetNodeAction(type: .toggleState, stateKey: "vitals_logged"), stateKey: "vitals_logged", modifiers: WidgetNodeModifiers(padding: 5, surface: .liquidGlass, cornerRadius: 8, font: .style("caption2")))
                            ]
                        )
                    ],
                    spacing: 6
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassBiometricsLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Clinical Biometrics", systemName: "waveform.path.ecg", accentHex: "#10B981"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .toggle, systemName: "checkmark.shield.fill", label: "Checked In", action: WidgetNodeAction(type: .toggleState, stateKey: "vitals_logged"), stateKey: "vitals_logged", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "VO2 MAX", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{vo2Max}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "RESTING HR", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{rhr}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "BLOOD O2", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{spo2}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "HRV AVG", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{hrv}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2)
                    ],
                    columns: 2
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day HRV Trend", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "hrvSeries", chartType: .area, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#10B981", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 79. Liquid Glass Interactive Reading Log

    public static let glassInteractiveReadingLog = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111179")!,
        name: "Liquid Glass Reading Log",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#FB923C",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"book":"The Creative Act","author":"Rick Rubin","goalPages":40,"weeklyPages":[22,35,40,18,45,30,42],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassReadingMediumRoot,
        familyLayouts: [
            .small: glassReadingSmallRoot,
            .medium: glassReadingMediumRoot,
            .large: glassReadingLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{book}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true)),
                    WidgetNode(type: .text, text: "{{state.reading_pages|25}} / {{goalPages}} pages today", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassReadingSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Reading", systemName: "book.fill", accentHex: "#FB923C"),
                WidgetNode(type: .text, text: "{{state.reading_pages|25}}p", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .serif, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{book}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1)),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .hstack,
                    spacing: 6,
                    children: [
                        WidgetNode(type: .button, systemName: "minus", label: "", action: WidgetNodeAction(type: .incrementState, stateKey: "reading_pages", delta: -5), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 8)),
                        WidgetNode(type: .button, systemName: "plus", label: "+5p", action: WidgetNodeAction(type: .incrementState, stateKey: "reading_pages", delta: 5), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#FB923C", cornerRadius: 8, font: .style("caption2"), weight: .bold))
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassReadingMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Now Reading", systemName: "book.closed.fill", accentHex: "#FB923C"),
                        WidgetNode(type: .text, text: "{{book}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, design: .serif, lineLimit: 2)),
                        WidgetNode(type: .text, text: "{{author}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .gauge, label: "Goal", valueTemplate: "{{state.reading_pages|25}}", minValue: 0, maxValue: 40, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#FB923C"))
                    ],
                    spacing: 4
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "TODAY", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .text, text: "{{state.reading_pages|25}}", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "of {{goalPages}} pages", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                        WidgetNode(
                            type: .hstack,
                            spacing: 6,
                            children: [
                                WidgetNode(type: .button, systemName: "minus", label: "", action: WidgetNodeAction(type: .incrementState, stateKey: "reading_pages", delta: -5), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 8)),
                                WidgetNode(type: .button, systemName: "plus", label: "+10", action: WidgetNodeAction(type: .incrementState, stateKey: "reading_pages", delta: 10), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#FB923C", cornerRadius: 8, font: .style("caption2"), weight: .bold))
                            ]
                        )
                    ],
                    spacing: 4,
                    alignment: .center,
                    frame: WidgetFrame(width: 126)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassReadingLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Reading Studio", systemName: "books.vertical.fill", accentHex: "#FB923C"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "plus", label: "+10 Pages", action: WidgetNodeAction(type: .incrementState, stateKey: "reading_pages", delta: 10), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#FB923C", cornerRadius: 10, font: .style("caption2"), weight: .bold))
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{book}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .serif, lineLimit: 1)),
                        WidgetNode(type: .text, text: "{{author}} · {{state.reading_pages|25}} / {{goalPages}} pages today", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Daily Page Target", valueTemplate: "{{state.reading_pages|25}}", minValue: 0, maxValue: 40, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#FB923C"))
                    ],
                    spacing: 6,
                    padding: 12
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Pages Read", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "weeklyPages", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#FB923C", frame: WidgetFrame(height: 128)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 80. Liquid Glass Podcast Studio

    public static let glassPodcastNowPlaying = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111180")!,
        name: "Liquid Glass Podcast Studio",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#EC4899",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"show":"Design Details","episode":"Liquid Glass & Spatial Craft","chapter":"Ch 3 · Micro-Interactions","elapsed":"28:14","remaining":"-14:40","progress":0.66,"artworkURL":"https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=600&q=80"}
            """
        ),
        root: glassPodcastMediumRoot,
        familyLayouts: [
            .small: glassPodcastSmallRoot,
            .medium: glassPodcastMediumRoot,
            .large: glassPodcastLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{show}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true)),
                    WidgetNode(type: .text, text: "{{episode}} · {{remaining}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassPodcastSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Podcast", systemName: "waveform", accentHex: "#EC4899"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{remaining}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{show}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold, lineLimit: 1)),
                WidgetNode(type: .text, text: "{{episode}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, lineLimit: 2)),
                WidgetNode(type: .gauge, label: "Playback", valueTemplate: "{{progress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassPodcastMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                WidgetNode(
                    type: .image,
                    systemName: "headphones",
                    label: "Podcast artwork",
                    imageURL: "{{artworkURL}}",
                    contentMode: .fill,
                    modifiers: WidgetNodeModifiers(cornerRadius: 16, frame: WidgetFrame(width: 118, height: 118))
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                glassBadge("{{show}}", systemName: "waveform", accentHex: "#EC4899"),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .toggle, systemName: "bookmark.fill", label: "", action: WidgetNodeAction(type: .toggleState, stateKey: "podcast_saved"), stateKey: "podcast_saved", modifiers: WidgetNodeModifiers(padding: 5, surface: .liquidGlass, cornerRadius: 8))
                            ]
                        ),
                        WidgetNode(type: .text, text: "{{episode}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, lineLimit: 2)),
                        WidgetNode(type: .gauge, label: "Progress", valueTemplate: "{{progress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899")),
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "{{elapsed}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "{{remaining}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                            ]
                        )
                    ],
                    spacing: 5
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassPodcastLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .image,
                    systemName: "headphones",
                    label: "Podcast artwork",
                    imageURL: "{{artworkURL}}",
                    contentMode: .fill,
                    modifiers: WidgetNodeModifiers(cornerRadius: 18, frame: WidgetFrame(height: 168, maxWidth: "infinity"))
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                glassBadge("{{show}}", systemName: "waveform", accentHex: "#EC4899"),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .toggle, systemName: "bookmark.fill", label: "Save", action: WidgetNodeAction(type: .toggleState, stateKey: "podcast_saved"), stateKey: "podcast_saved", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                            ]
                        ),
                        WidgetNode(type: .text, text: "{{episode}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, lineLimit: 2)),
                        WidgetNode(type: .text, text: "{{chapter}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "Playback", valueTemplate: "{{progress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899")),
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "{{elapsed}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "{{remaining}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                            ]
                        )
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 81. Liquid Glass Solar & Moon Phase

    public static let glassSolarMoonPhase = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111181")!,
        name: "Liquid Glass Solar & Moon",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#FDE047",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"phase":"Waxing Gibbous","illumination":0.84,"illuminationPct":"84%","moonrise":"4:18 PM","sunrise":"06:34","sunset":"19:42","daylight":"13h 08m","blueHour":"19:58","uvPeak":"UV 6"}
            """
        ),
        root: glassSolarMoonMediumRoot,
        familyLayouts: [
            .small: glassSolarMoonSmallRoot,
            .medium: glassSolarMoonMediumRoot,
            .large: glassSolarMoonLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Moon",
                valueTemplate: "{{illumination}}",
                minValue: 0,
                maxValue: 1,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{phase}} · {{illuminationPct}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Rise {{sunrise}} · Set {{sunset}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassSolarMoonSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Lunar", systemName: "moon.stars.fill", accentHex: "#FDE047"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{illuminationPct}}", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{phase}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, lineLimit: 1)),
                WidgetNode(type: .text, text: "Set {{sunset}} · {{daylight}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSolarMoonMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Moon", systemName: "moon.stars.fill", accentHex: "#FDE047"),
                        WidgetNode(type: .gauge, label: "{{illuminationPct}}", valueTemplate: "{{illumination}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#FDE047")),
                        WidgetNode(type: .text, text: "{{phase}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1))
                    ],
                    spacing: 6,
                    alignment: .center,
                    frame: WidgetFrame(width: 124)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "SOLAR ARC · {{daylight}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .gauge, label: "Daylight", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B")),
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "Rise {{sunrise}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "Set {{sunset}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                            ]
                        ),
                        WidgetNode(type: .text, text: "Blue Hour {{blueHour}} · {{uvPeak}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 6
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSolarMoonLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Astronomy · {{date.short}}", systemName: "moon.stars.fill", accentHex: "#FDE047"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{uvPeak}}", systemName: "sun.max.fill", accentHex: "#F59E0B")
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            spacing: 14,
                            children: [
                                WidgetNode(type: .gauge, label: "{{illuminationPct}}", valueTemplate: "{{illumination}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#FDE047")),
                                WidgetNode(
                                    type: .vstack,
                                    spacing: 4,
                                    alignment: .leading,
                                    children: [
                                        WidgetNode(type: .text, text: "{{phase}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold)),
                                        WidgetNode(type: .text, text: "Illumination {{illuminationPct}} · Moonrise {{moonrise}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                                    ]
                                )
                            ]
                        )
                    ],
                    padding: 14
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "SUNRISE", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{sunrise}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "SUNSET", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{sunset}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "DAYLIGHT", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{daylight}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "BLUE HOUR", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{blueHour}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2)
                    ],
                    columns: 2
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 82. Liquid Glass Multi-Chain Pulse

    public static let glassCryptoMultiChainPulse = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111182")!,
        name: "Liquid Glass Digital Assets",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"btc":"$94,820","btcDelta":"+3.2%","eth":"$3,410","ethDelta":"+2.1%","sol":"$198.40","solDelta":"+5.4%","link":"$21.60","linkDelta":"+1.8%","dominance":"55.8%","gas":"14 gwei","btcTrend":[89400,90800,91200,92500,93100,94200,94820]}
            """
        ),
        root: glassCryptoMediumRoot,
        familyLayouts: [
            .small: glassCryptoSmallRoot,
            .medium: glassCryptoMediumRoot,
            .large: glassCryptoLargeRoot,
            .extraLarge: glassCryptoExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "BTC {{btc}} ({{btcDelta}})", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "ETH {{eth}} · SOL {{sol}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassCryptoSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("BTC", systemName: "bitcoinsign.circle.fill", accentHex: "#F59E0B"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{btcDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .bold, monospacedDigit: true))
                    ]
                ),
                WidgetNode(type: .text, text: "{{btc}}", modifiers: WidgetNodeModifiers(font: .size(26), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .sparkline, valuesKey: "btcTrend", modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 40, maxWidth: "infinity"))),
                WidgetNode(type: .text, text: "ETH {{eth}} · Gas {{gas}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassCryptoMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("BTC · {{btcDelta}}", systemName: "bitcoinsign.circle.fill", accentHex: "#F59E0B"),
                        WidgetNode(type: .text, text: "{{btc}}", modifiers: WidgetNodeModifiers(font: .size(26), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .sparkline, valuesKey: "btcTrend", modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 42, maxWidth: "infinity")))
                    ],
                    spacing: 6
                ),
                glassCard(
                    [
                        WidgetNode(type: .hstack, children: [WidgetNode(type: .text, text: "ETH", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .spacer), WidgetNode(type: .text, text: "{{eth}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true))]),
                        WidgetNode(type: .hstack, children: [WidgetNode(type: .text, text: "SOL", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .spacer), WidgetNode(type: .text, text: "{{sol}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true))]),
                        WidgetNode(type: .hstack, children: [WidgetNode(type: .text, text: "LINK", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .spacer), WidgetNode(type: .text, text: "{{link}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true))]),
                        WidgetNode(type: .divider),
                        WidgetNode(type: .text, text: "Dom {{dominance}} · {{gas}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
                    ],
                    spacing: 5,
                    frame: WidgetFrame(width: 146)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassCryptoLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Digital Assets", systemName: "chart.line.uptrend.xyaxis", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        glassBadge("Dom {{dominance}} · {{gas}}", systemName: "fuelpump.fill", accentHex: "#F59E0B"),
                        glassIconRefreshButton()
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "BTC · {{btcDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{btc}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "ETH · {{ethDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{eth}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "SOL · {{solDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{sol}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "LINK · {{linkDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{link}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2)
                    ],
                    columns: 2
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "BTC 7-Day Trajectory", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "btcTrend", chartType: .area, showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassCryptoExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 14,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Digital Asset Desk", systemName: "bitcoinsign.circle.fill", accentHex: "#F59E0B"),
                        WidgetNode(type: .spacer),
                        glassBadge("BTC Dom {{dominance}} · ETH Gas {{gas}}", systemName: "bolt.fill", accentHex: "#38BDF8"),
                        glassIconRefreshButton()
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 10,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "BITCOIN", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{btc}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true)), WidgetNode(type: .text, text: "{{btcDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption"), weight: .bold))], spacing: 3),
                        glassCard([WidgetNode(type: .text, text: "ETHEREUM", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{eth}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true)), WidgetNode(type: .text, text: "{{ethDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption"), weight: .bold))], spacing: 3),
                        glassCard([WidgetNode(type: .text, text: "SOLANA", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{sol}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true)), WidgetNode(type: .text, text: "{{solDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption"), weight: .bold))], spacing: 3),
                        glassCard([WidgetNode(type: .text, text: "CHAINLINK", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{link}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true)), WidgetNode(type: .text, text: "{{linkDelta}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption"), weight: .bold))], spacing: 3)
                    ],
                    columns: 4
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "BTC 7-Day Price Curve", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "btcTrend", chartType: .area, showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 150)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 83. Liquid Glass Cluster Telemetry

    public static let glassServerClusterTelemetry = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111183")!,
        name: "Liquid Glass Cluster Telemetry",
        family: .medium,
        refreshMinutes: 10,
        accentHex: "#22D3EE",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"cluster":"prod-us-west","uptime":"99.98%","p50":"12ms","p95":"38ms","p99":"71ms","podLoad":0.64,"pods":"42/64","rpsSeries":[1240,1380,1510,1690,1620,1840,1920],"hours":["08h","10h","12h","14h","16h","18h","20h"]}
            """
        ),
        root: glassClusterMediumRoot,
        familyLayouts: [
            .small: glassClusterSmallRoot,
            .medium: glassClusterMediumRoot,
            .large: glassClusterLargeRoot,
            .extraLarge: glassClusterExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{cluster}} · {{uptime}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "p95 {{p95}} · Pods {{pods}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassClusterSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{uptime}}", systemName: "server.rack", accentHex: "#22D3EE"),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton()
                    ]
                ),
                WidgetNode(type: .text, text: "{{cluster}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold, design: .monospaced, lineLimit: 1)),
                WidgetNode(type: .text, text: "p95 {{p95}}", modifiers: WidgetNodeModifiers(font: .size(26), weight: .bold, design: .monospaced, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .gauge, label: "Pods {{pods}}", valueTemplate: "{{podLoad}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassClusterMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("{{cluster}}", systemName: "server.rack", accentHex: "#22D3EE"),
                        WidgetNode(type: .text, text: "{{uptime}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .monospaced, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Pods {{pods}}", valueTemplate: "{{podLoad}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE"))
                    ],
                    spacing: 6,
                    frame: WidgetFrame(width: 152)
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "p50 {{p50}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), design: .monospaced, monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "p95 {{p95}}", modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE", font: .style("caption2"), weight: .bold, design: .monospaced, monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                glassIconRefreshButton()
                            ]
                        ),
                        WidgetNode(type: .sparkline, valuesKey: "rpsSeries", modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE", frame: WidgetFrame(height: 54, maxWidth: "infinity"))),
                        WidgetNode(type: .text, text: "p99 {{p99}} · Pods {{pods}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), design: .monospaced, monospacedDigit: true))
                    ],
                    spacing: 5
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassClusterLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{cluster}} · {{uptime}}", systemName: "server.rack", accentHex: "#22D3EE"),
                        WidgetNode(type: .spacer),
                        glassBadge("Pods {{pods}}", systemName: "cpu", accentHex: "#34D399"),
                        glassIconRefreshButton()
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "P50", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{p50}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .monospaced, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "P95", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{p95}}", modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE", font: .style("title3"), weight: .bold, design: .monospaced, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "P99", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{p99}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .monospaced, monospacedDigit: true))], spacing: 2)
                    ],
                    columns: 3
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Requests / sec", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "rpsSeries", chartType: .area, labelsKey: "hours", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE", frame: WidgetFrame(height: 136)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassClusterExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("{{cluster}}", systemName: "server.rack", accentHex: "#22D3EE"),
                        WidgetNode(type: .text, text: "{{uptime}}", modifiers: WidgetNodeModifiers(font: .size(48), weight: .bold, design: .monospaced, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Pod Capacity {{pods}}", valueTemplate: "{{podLoad}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE")),
                        WidgetNode(type: .divider),
                        WidgetNode(type: .text, text: "p50 {{p50}} · p95 {{p95}} · p99 {{p99}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), design: .monospaced, monospacedDigit: true)),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton()
                    ],
                    spacing: 10,
                    padding: 16,
                    frame: WidgetFrame(width: 240)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Cluster Throughput (req/s)", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold)),
                        WidgetNode(type: .chart, valuesKey: "rpsSeries", chartType: .area, labelsKey: "hours", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE", frame: WidgetFrame(height: 228)))
                    ],
                    spacing: 10,
                    padding: 16
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 84. Liquid Glass Focus Quick Dock

    public static let glassFocusQuickDock = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111184")!,
        name: "Liquid Glass Studio Dock",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#60A5FA",
        background: .liquidGlass,
        root: glassStudioDockMediumRoot,
        familyLayouts: [
            .small: glassStudioDockSmallRoot,
            .medium: glassStudioDockMediumRoot,
            .large: glassStudioDockLargeRoot,
            .extraLarge: glassStudioDockExtraLargeRoot
        ]
    )

    private static func glassDockTile(_ title: String, symbol: String, accentHex: String, url: String) -> WidgetNode {
        glassCard(
            [
                WidgetNode(type: .symbol, systemName: symbol, modifiers: WidgetNodeModifiers(foregroundHex: accentHex, font: .size(18), weight: .semibold)),
                WidgetNode(type: .text, text: title, modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1))
            ],
            spacing: 4,
            alignment: .center,
            padding: 8,
            cornerRadius: 12,
            url: url
        )
    }

    private static var glassStudioDockSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("{{date.greeting}}", systemName: "square.grid.2x2.fill", accentHex: "#60A5FA"),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassDockTile("Calendar", symbol: "calendar", accentHex: "#F87171", url: "calshow://"),
                        glassDockTile("Notes", symbol: "note.text", accentHex: "#FBBF24", url: "mobilenotes://"),
                        glassDockTile("Mail", symbol: "envelope.fill", accentHex: "#38BDF8", url: "message://"),
                        glassDockTile("Maps", symbol: "map.fill", accentHex: "#34D399", url: "maps://")
                    ],
                    columns: 2
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 12)
        )
    }

    private static var glassStudioDockMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{date.greeting}}", systemName: "sparkles", accentHex: "#60A5FA"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .toggle, systemName: "moon.fill", label: "Focus", action: WidgetNodeAction(type: .toggleState, stateKey: "dock_focus"), stateKey: "dock_focus", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassDockTile("Calendar", symbol: "calendar", accentHex: "#F87171", url: "calshow://"),
                        glassDockTile("Notes", symbol: "note.text", accentHex: "#FBBF24", url: "mobilenotes://"),
                        glassDockTile("Mail", symbol: "envelope.fill", accentHex: "#38BDF8", url: "message://"),
                        glassDockTile("Maps", symbol: "map.fill", accentHex: "#34D399", url: "maps://")
                    ],
                    columns: 4
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassStudioDockLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{date.greeting}} · {{date.short}}", systemName: "square.grid.3x3.fill", accentHex: "#60A5FA"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .toggle, systemName: "moon.fill", label: "Focus Mode", action: WidgetNodeAction(type: .toggleState, stateKey: "dock_focus"), stateKey: "dock_focus", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 10,
                    children: [
                        glassDockTile("Calendar", symbol: "calendar", accentHex: "#F87171", url: "calshow://"),
                        glassDockTile("Notes", symbol: "note.text", accentHex: "#FBBF24", url: "mobilenotes://"),
                        glassDockTile("Mail", symbol: "envelope.fill", accentHex: "#38BDF8", url: "message://"),
                        glassDockTile("Maps", symbol: "map.fill", accentHex: "#34D399", url: "maps://"),
                        glassDockTile("Music", symbol: "music.note", accentHex: "#EC4899", url: "music://"),
                        glassDockTile("Reminders", symbol: "checklist", accentHex: "#A78BFA", url: "x-apple-reminderkit://")
                    ],
                    columns: 3
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Day {{date.dayPercent}} · {{date.time}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#60A5FA"))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassStudioDockExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 14,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{date.greeting}} · Studio Command Dock", systemName: "square.grid.3x3.fill", accentHex: "#60A5FA"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{date.time}} · Day {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true)),
                        WidgetNode(type: .toggle, systemName: "moon.fill", label: "Focus", action: WidgetNodeAction(type: .toggleState, stateKey: "dock_focus"), stateKey: "dock_focus", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 12,
                    children: [
                        glassDockTile("Calendar", symbol: "calendar", accentHex: "#F87171", url: "calshow://"),
                        glassDockTile("Notes", symbol: "note.text", accentHex: "#FBBF24", url: "mobilenotes://"),
                        glassDockTile("Mail", symbol: "envelope.fill", accentHex: "#38BDF8", url: "message://"),
                        glassDockTile("Maps", symbol: "map.fill", accentHex: "#34D399", url: "maps://"),
                        glassDockTile("Music", symbol: "music.note", accentHex: "#EC4899", url: "music://"),
                        glassDockTile("Reminders", symbol: "checklist", accentHex: "#A78BFA", url: "x-apple-reminderkit://")
                    ],
                    columns: 6
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{date.weekday}}, {{date.month}} {{date.day}} · Year {{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#60A5FA"))
                    ],
                    spacing: 8,
                    padding: 14
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 85. Liquid Glass StandBy Chronograph

    public static let glassStandByChronograph = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111185")!,
        name: "Liquid Glass StandBy Chronograph",
        family: .accessoryRectangular,
        refreshMinutes: 15,
        accentHex: "#FB7185",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"alarm":"07:00","nextEvent":"09:00 Architecture Sync","temp":"64°"}
            """
        ),
        root: glassChronographRectangularRoot,
        familyLayouts: [
            .accessoryRectangular: glassChronographRectangularRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "{{date.dayPercent}}",
                valueTemplate: "{{date.dayProgress}}",
                minValue: 0,
                maxValue: 1,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{date.time}} · {{date.dayPercent}} · Alarm {{alarm}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            ),
            .large: standByLargeRoot(badge: "StandBy", symbol: "bed.double.fill", accentHex: "#FB7185", headline: "{{nextEvent}}", detail: "Alarm {{alarm}} · {{temp}}"),
            .small: WidgetNode(
                type: .vstack,
                spacing: 6,
                alignment: .leading,
                children: [
                    glassBadge("Alarm {{alarm}}", systemName: "alarm.fill", accentHex: "#FB7185"),
                    WidgetNode(type: .spacer),
                    WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(40), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{date.greeting}} · {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            ),
            .medium: WidgetNode(
                type: .hstack,
                spacing: 12,
                children: [
                    glassCard(
                        [
                            glassBadge("StandBy", systemName: "bed.double.fill", accentHex: "#FB7185"),
                            WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)),
                            WidgetNode(type: .text, text: "{{date.weekdayShort}} {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("caption")))
                        ],
                        spacing: 4,
                        frame: WidgetFrame(width: 152)
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "{{date.greeting}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 2)),
                            WidgetNode(type: .spacer),
                            WidgetNode(type: .text, text: "Alarm {{alarm}} · {{temp}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                        ],
                        spacing: 4
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            ),
            .extraLarge: WidgetNode(
                type: .vstack,
                spacing: 16,
                alignment: .leading,
                children: [
                    WidgetNode(
                        type: .hstack,
                        children: [
                            glassBadge("{{date.greeting}} · {{date.weekday}}, {{date.month}} {{date.day}}", systemName: "bed.double.fill", accentHex: "#FB7185"),
                            WidgetNode(type: .spacer),
                            glassBadge("Alarm {{alarm}} · {{temp}}", systemName: "alarm.fill", accentHex: "#FB7185")
                        ]
                    ),
                    WidgetNode(type: .spacer),
                    WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(104), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)),
                    glassCard(
                        [
                            WidgetNode(
                                type: .hstack,
                                children: [
                                    WidgetNode(type: .text, text: "Next: {{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, lineLimit: 1)),
                                    WidgetNode(type: .spacer),
                                    WidgetNode(type: .text, text: "Day {{date.dayPercent}}", modifiers: WidgetNodeModifiers(foregroundHex: "#FB7185", font: .style("headline"), weight: .bold, monospacedDigit: true))
                                ]
                            )
                        ],
                        padding: 14,
                        cornerRadius: 16
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 20)
            )
        ],
        relevance: WidgetRelevance(score: 90, durationMinutes: 240)
    )

    private static var glassChronographRectangularRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 2,
            alignment: .leading,
            children: [
                WidgetNode(type: .text, text: "{{date.time}} · {{date.greeting}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Alarm {{alarm}} · {{temp}} · {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
            ]
        )
    }
}
