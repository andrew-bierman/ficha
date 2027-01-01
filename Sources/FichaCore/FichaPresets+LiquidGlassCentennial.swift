import Foundation

/// Centennial Liquid Glass catalog expansion (86–100), bringing Ficha to 100 built-in presets
/// and 50 multi-family Widgetsmith/Ro-class Liquid Glass widgets across all 9 categories.
extension FichaPresets {
    // MARK: - 86. Liquid Glass Desk Chrono

    public static let glassAnalogChronoDesk = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111186")!,
        name: "Liquid Glass Desk Chrono",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"weekLabel":"W{{date.week}}","timezone":"{{date.timezone}}","nextBlock":"10:30 Deep Work"}
            """
        ),
        root: glassDeskChronoMediumRoot,
        familyLayouts: [
            .small: glassDeskChronoSmallRoot,
            .medium: glassDeskChronoMediumRoot,
            .large: glassDeskChronoLargeRoot,
            .extraLarge: glassDeskChronoExtraLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "{{date.dayPercent}}",
                valueTemplate: "{{date.dayProgress}}",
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
                    WidgetNode(type: .text, text: "{{date.time}} · {{weekLabel}} {{timezone}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{date.weekdayShort}} {{date.short}} · {{nextBlock}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassDeskChronoSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("{{weekLabel}} · {{timezone}}", systemName: "clock.fill", accentHex: "#38BDF8"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{date.weekdayShort}} {{date.short}} · {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDeskChronoMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("{{weekLabel}} · {{timezone}}", systemName: "clock.fill", accentHex: "#38BDF8"),
                        WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(36), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{date.time12}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                    ],
                    spacing: 4,
                    frame: WidgetFrame(width: 158)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{date.greeting}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, lineLimit: 1)),
                        WidgetNode(type: .text, text: "{{date.weekday}}, {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "Day {{date.dayPercent}}", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                        WidgetNode(type: .text, text: "Next · {{nextBlock}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
                    ],
                    spacing: 6
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDeskChronoLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{date.greeting}}", systemName: "clock.fill", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{weekLabel}} · {{timezone}}", systemName: "calendar", accentHex: "#38BDF8")
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(64), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{date.weekday}}, {{date.month}} {{date.day}}, {{date.year}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold))
                    ],
                    spacing: 4,
                    padding: 14
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Day {{date.dayPercent}} · Year {{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                        WidgetNode(type: .text, text: "Next Block · {{nextBlock}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1, monospacedDigit: true))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDeskChronoExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("{{date.greeting}} · {{weekLabel}}", systemName: "clock.fill", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(96), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{date.weekday}}, {{date.month}} {{date.day}} · {{timezone}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .semibold))
                    ],
                    spacing: 8,
                    padding: 18
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "DAY RING", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                        WidgetNode(type: .gauge, label: "{{date.dayPercent}}", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                        WidgetNode(type: .text, text: "Day {{date.dayPercent}} · Year {{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .divider),
                        WidgetNode(type: .text, text: "Up Next: {{nextBlock}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, lineLimit: 2))
                    ],
                    spacing: 10,
                    alignment: .center,
                    padding: 18,
                    frame: WidgetFrame(width: 224)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 87. Liquid Glass Team Timezones

    public static let glassTimezoneOverlapBar = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111187")!,
        name: "Liquid Glass Team Timezones",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#60A5FA",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"sf":"{{time.America/Los_Angeles}}","nyc":"{{time.America/New_York}}","lon":"{{time.Europe/London}}","tok":"{{time.Asia/Tokyo}}","overlap":"SF ↔ LON · 2h left","overlapPct":0.68}
            """
        ),
        root: glassTeamTZMediumRoot,
        familyLayouts: [
            .small: glassTeamTZSmallRoot,
            .medium: glassTeamTZMediumRoot,
            .large: glassTeamTZLargeRoot,
            .extraLarge: glassTeamTZExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "SF {{sf}} · NYC {{nyc}} · LON {{lon}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{overlap}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1))
                ]
            )
        ]
    )

    private static var glassTeamTZSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Team TZ", systemName: "globe", accentHex: "#60A5FA"),
                WidgetNode(type: .hstack, children: [WidgetNode(type: .text, text: "SF", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .spacer), WidgetNode(type: .text, text: "{{sf}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))]),
                WidgetNode(type: .hstack, children: [WidgetNode(type: .text, text: "NYC", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .spacer), WidgetNode(type: .text, text: "{{nyc}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))]),
                WidgetNode(type: .hstack, children: [WidgetNode(type: .text, text: "LON", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .spacer), WidgetNode(type: .text, text: "{{lon}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))]),
                WidgetNode(type: .text, text: "{{overlap}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassTeamTZMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Global Team", systemName: "globe", accentHex: "#60A5FA"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{overlap}}", systemName: "person.2.fill", accentHex: "#34D399")
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "SF", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{sf}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2, padding: 8, cornerRadius: 12),
                        glassCard([WidgetNode(type: .text, text: "NYC", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{nyc}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2, padding: 8, cornerRadius: 12),
                        glassCard([WidgetNode(type: .text, text: "LON", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{lon}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2, padding: 8, cornerRadius: 12),
                        glassCard([WidgetNode(type: .text, text: "TOK", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{tok}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2, padding: 8, cornerRadius: 12)
                    ],
                    columns: 4
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassTeamTZLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Distributed Team", systemName: "globe", accentHex: "#60A5FA"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{overlap}}", systemName: "clock.badge.checkmark.fill", accentHex: "#34D399")
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 10,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "SAN FRANCISCO", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{sf}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, monospacedDigit: true)), WidgetNode(type: .text, text: "Online", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .semibold))], spacing: 4, padding: 12),
                        glassCard([WidgetNode(type: .text, text: "NEW YORK", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{nyc}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, monospacedDigit: true)), WidgetNode(type: .text, text: "Online", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .semibold))], spacing: 4, padding: 12),
                        glassCard([WidgetNode(type: .text, text: "LONDON", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{lon}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, monospacedDigit: true)), WidgetNode(type: .text, text: "Wrapping", modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", font: .style("caption2"), weight: .semibold))], spacing: 4, padding: 12),
                        glassCard([WidgetNode(type: .text, text: "TOKYO", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{tok}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, monospacedDigit: true)), WidgetNode(type: .text, text: "Offline", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold))], spacing: 4, padding: 12)
                    ],
                    columns: 2
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Overlap Window · {{overlap}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .gauge, label: "Overlap", valueTemplate: "{{overlapPct}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399"))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassTeamTZExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 16,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Team Timezone Radar", systemName: "globe", accentHex: "#60A5FA"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{overlap}}", systemName: "person.2.fill", accentHex: "#34D399")
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 14,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "SAN FRANCISCO", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .text, text: "{{sf}}", modifiers: WidgetNodeModifiers(font: .size(42), weight: .bold, design: .rounded, monospacedDigit: true)), WidgetNode(type: .text, text: "Active", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption"), weight: .semibold))], spacing: 6, padding: 16),
                        glassCard([WidgetNode(type: .text, text: "NEW YORK", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .text, text: "{{nyc}}", modifiers: WidgetNodeModifiers(font: .size(42), weight: .bold, design: .rounded, monospacedDigit: true)), WidgetNode(type: .text, text: "Active", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption"), weight: .semibold))], spacing: 6, padding: 16),
                        glassCard([WidgetNode(type: .text, text: "LONDON", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .text, text: "{{lon}}", modifiers: WidgetNodeModifiers(font: .size(42), weight: .bold, design: .rounded, monospacedDigit: true)), WidgetNode(type: .text, text: "Late Day", modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", font: .style("caption"), weight: .semibold))], spacing: 6, padding: 16),
                        glassCard([WidgetNode(type: .text, text: "TOKYO", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)), WidgetNode(type: .text, text: "{{tok}}", modifiers: WidgetNodeModifiers(font: .size(42), weight: .bold, design: .rounded, monospacedDigit: true)), WidgetNode(type: .text, text: "Night", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold))], spacing: 6, padding: 16)
                    ],
                    columns: 4
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Core Overlap Progress · {{overlap}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold)),
                        WidgetNode(type: .gauge, label: "Overlap", valueTemplate: "{{overlapPct}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399"))
                    ],
                    spacing: 8,
                    padding: 14
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 88. Liquid Glass Quarter OKRs

    public static let glassQuarterOKRTracker = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111188")!,
        name: "Liquid Glass Quarter OKRs",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#818CF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"quarter":"{{date.quarter}} {{date.year}}","overall":0.78,"overallPct":"78%","kr1Label":"100 Widget Catalog","kr1":0.92,"kr2Label":"99.95% Crash-Free","kr2":0.84,"kr3Label":"Sub-50ms Render","kr3":0.58}
            """
        ),
        root: glassOKRMediumRoot,
        familyLayouts: [
            .small: glassOKRSmallRoot,
            .medium: glassOKRMediumRoot,
            .large: glassOKRLargeRoot,
            .extraLarge: glassOKRExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{quarter}} OKRs · {{overallPct}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{kr1Label}} · Month {{date.monthPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassOKRSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("{{quarter}}", systemName: "target", accentHex: "#818CF8"),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(type: .gauge, label: "{{overallPct}}", valueTemplate: "{{overall}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8")),
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "{{overallPct}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true)),
                                WidgetNode(type: .text, text: "On Track", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .semibold))
                            ]
                        )
                    ]
                ),
                WidgetNode(type: .text, text: "{{kr1Label}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassOKRMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("{{quarter}}", systemName: "target", accentHex: "#818CF8"),
                        WidgetNode(type: .gauge, label: "{{overallPct}}", valueTemplate: "{{overall}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8")),
                        WidgetNode(type: .text, text: "Month {{date.monthPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 6,
                    alignment: .center,
                    frame: WidgetFrame(width: 118)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{kr1Label}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "KR1", valueTemplate: "{{kr1}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "{{kr2Label}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "KR2", valueTemplate: "{{kr2}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8")),
                        WidgetNode(type: .text, text: "{{kr3Label}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "KR3", valueTemplate: "{{kr3}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
                    ],
                    spacing: 4
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassOKRLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{quarter}} OKRs", systemName: "target", accentHex: "#818CF8"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{overallPct}} Overall", systemName: "checkmark.seal.fill", accentHex: "#34D399")
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "KR1 · {{kr1Label}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "KR1", valueTemplate: "{{kr1}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399"))
                    ],
                    spacing: 6,
                    padding: 12
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "KR2 · {{kr2Label}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "KR2", valueTemplate: "{{kr2}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8"))
                    ],
                    spacing: 6,
                    padding: 12
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "KR3 · {{kr3Label}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "KR3", valueTemplate: "{{kr3}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassOKRExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("{{quarter}} Scorecard", systemName: "target", accentHex: "#818CF8"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{overallPct}}", modifiers: WidgetNodeModifiers(font: .size(72), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "Month {{date.monthPercent}} · Year {{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), monospacedDigit: true))
                    ],
                    spacing: 8,
                    padding: 18,
                    frame: WidgetFrame(width: 240)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "KEY RESULTS", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                        WidgetNode(type: .text, text: "{{kr1Label}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold)),
                        WidgetNode(type: .gauge, label: "KR1", valueTemplate: "{{kr1}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "{{kr2Label}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold)),
                        WidgetNode(type: .gauge, label: "KR2", valueTemplate: "{{kr2}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8")),
                        WidgetNode(type: .text, text: "{{kr3Label}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold)),
                        WidgetNode(type: .gauge, label: "KR3", valueTemplate: "{{kr3}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
                    ],
                    spacing: 8,
                    padding: 18
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 89. Liquid Glass Race Countdown

    public static let glassMarathonTrainingArc = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111189")!,
        name: "Liquid Glass Race Countdown",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F97316",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"race":"Chicago Marathon","phase":"Build Week 9","weeklyMiles":"38 / 45 mi","weekProgress":0.84,"pace":"7:42 /mi","runs":[6,8,0,10,5,0,9],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassRaceMediumRoot,
        familyLayouts: [
            .small: glassRaceSmallRoot,
            .medium: glassRaceMediumRoot,
            .large: glassRaceLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Miles",
                valueTemplate: "{{weekProgress}}",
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
                    WidgetNode(type: .text, text: "{{race}} · {{countdown.2027-10-18}}d", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{weeklyMiles}} · {{pace}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{countdown.2027-10-18}}d to {{race}} · {{weeklyMiles}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            )
        ]
    )

    private static var glassRaceSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("{{phase}}", systemName: "figure.run", accentHex: "#F97316"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{countdown.2027-10-18}}d", modifiers: WidgetNodeModifiers(font: .size(36), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{race}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, lineLimit: 1)),
                WidgetNode(type: .text, text: "{{weeklyMiles}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassRaceMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Race Day", systemName: "figure.run", accentHex: "#F97316"),
                        WidgetNode(type: .text, text: "{{countdown.2027-10-18}}d", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{race}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1))
                    ],
                    spacing: 4,
                    frame: WidgetFrame(width: 142)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{phase}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                        WidgetNode(type: .text, text: "{{weeklyMiles}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Weekly Target", valueTemplate: "{{weekProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F97316")),
                        WidgetNode(type: .text, text: "Avg Pace {{pace}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 5
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassRaceLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{race}}", systemName: "figure.run", accentHex: "#F97316"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{countdown.2027-10-18}} days left", systemName: "flag.checkered", accentHex: "#F97316")
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{phase}} · {{weeklyMiles}} · {{pace}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Weekly Mileage", valueTemplate: "{{weekProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F97316"))
                    ],
                    spacing: 6,
                    padding: 12
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Mileage", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "runs", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#F97316", frame: WidgetFrame(height: 132)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 90. Liquid Glass Macro Nutrition (Ro-class)

    public static let glassRoMacroNutrition = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111190")!,
        name: "Liquid Glass Macro Nutrition",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#14B8A6",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"kcalGoal":2200,"proteinGoal":160,"carbRatio":0.64,"fatRatio":0.52,"carbs":"148g","fat":"48g"}
            """
        ),
        root: glassMacroMediumRoot,
        familyLayouts: [
            .small: glassMacroSmallRoot,
            .medium: glassMacroMediumRoot,
            .large: glassMacroLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "Protein {{state.protein_g|115}} / {{proteinGoal}}g", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{state.calories_kcal|1650}} / {{kcalGoal}} kcal", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassMacroSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Macros", systemName: "fork.knife", accentHex: "#14B8A6"),
                WidgetNode(type: .text, text: "{{state.protein_g|115}}g", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Protein · goal {{proteinGoal}}g", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .button, systemName: "plus", label: "+25g Protein", action: WidgetNodeAction(type: .incrementState, stateKey: "protein_g", delta: 25), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#14B8A6", cornerRadius: 8, font: .style("caption2"), weight: .bold))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassMacroMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Calories", systemName: "flame.fill", accentHex: "#14B8A6"),
                        WidgetNode(type: .gauge, label: "kcal", valueTemplate: "{{state.calories_kcal|1650}}", minValue: 0, maxValue: 2200, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#14B8A6")),
                        WidgetNode(type: .text, text: "{{state.calories_kcal|1650}} / {{kcalGoal}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 5,
                    alignment: .center,
                    frame: WidgetFrame(width: 124)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Protein {{state.protein_g|115}}g / {{proteinGoal}}g", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Protein", valueTemplate: "{{state.protein_g|115}}", minValue: 0, maxValue: 160, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#14B8A6")),
                        WidgetNode(type: .text, text: "Carbs {{carbs}} · Fat {{fat}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                        WidgetNode(
                            type: .hstack,
                            spacing: 6,
                            children: [
                                WidgetNode(type: .button, systemName: "plus", label: "+25g P", action: WidgetNodeAction(type: .incrementState, stateKey: "protein_g", delta: 25), modifiers: WidgetNodeModifiers(padding: 5, surface: .liquidGlass, foregroundHex: "#14B8A6", cornerRadius: 8, font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .button, systemName: "plus", label: "+250 kcal", action: WidgetNodeAction(type: .incrementState, stateKey: "calories_kcal", delta: 250), modifiers: WidgetNodeModifiers(padding: 5, surface: .liquidGlass, cornerRadius: 8, font: .style("caption2"), weight: .semibold))
                            ]
                        )
                    ],
                    spacing: 5
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassMacroLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Daily Nutrition", systemName: "fork.knife", accentHex: "#14B8A6"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .toggle, systemName: "checkmark.circle.fill", label: "Meals Logged", action: WidgetNodeAction(type: .toggleState, stateKey: "meals_logged"), stateKey: "meals_logged", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Protein · {{state.protein_g|115}} / {{proteinGoal}}g", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Protein", valueTemplate: "{{state.protein_g|115}}", minValue: 0, maxValue: 160, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#14B8A6")),
                        WidgetNode(type: .text, text: "Carbs · {{carbs}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .gauge, label: "Carbs", valueTemplate: "{{carbRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                        WidgetNode(type: .text, text: "Fat · {{fat}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .gauge, label: "Fat", valueTemplate: "{{fatRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
                    ],
                    spacing: 6,
                    padding: 12
                ),
                WidgetNode(
                    type: .hstack,
                    spacing: 8,
                    children: [
                        WidgetNode(type: .button, systemName: "plus", label: "+25g Protein", action: WidgetNodeAction(type: .incrementState, stateKey: "protein_g", delta: 25), modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, foregroundHex: "#14B8A6", cornerRadius: 12, font: .style("caption"), weight: .bold)),
                        WidgetNode(type: .button, systemName: "plus", label: "+250 kcal", action: WidgetNodeAction(type: .incrementState, stateKey: "calories_kcal", delta: 250), modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, cornerRadius: 12, font: .style("caption"), weight: .semibold))
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 91. Liquid Glass Breathwork Studio

    public static let glassMeditationBreathwork = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111191")!,
        name: "Liquid Glass Breathwork Studio",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#C084FC",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"streak":"14d streak","technique":"4-7-8 Box Breathing","weeklyMins":[10,15,10,20,15,12,18],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassBreathworkMediumRoot,
        familyLayouts: [
            .small: glassBreathworkSmallRoot,
            .medium: glassBreathworkMediumRoot,
            .large: glassBreathworkLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Calm",
                valueTemplate: "{{state.calm_minutes|15}}",
                minValue: 0,
                maxValue: 30,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "Mindful {{state.calm_minutes|15}}m · {{streak}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{technique}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1))
                ]
            )
        ]
    )

    private static var glassBreathworkSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("{{streak}}", systemName: "wind", accentHex: "#C084FC"),
                WidgetNode(type: .text, text: "{{state.calm_minutes|15}}m", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{technique}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .button, systemName: "plus", label: "+5 Min", action: WidgetNodeAction(type: .incrementState, stateKey: "calm_minutes", delta: 5), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#C084FC", cornerRadius: 8, font: .style("caption2"), weight: .bold))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassBreathworkMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Calm", systemName: "wind", accentHex: "#C084FC"),
                        WidgetNode(type: .text, text: "{{state.calm_minutes|15}}m", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{streak}}", modifiers: WidgetNodeModifiers(foregroundHex: "#C084FC", font: .style("caption2"), weight: .bold))
                    ],
                    spacing: 4,
                    frame: WidgetFrame(width: 128)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{technique}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .gauge, label: "Daily 30m", valueTemplate: "{{state.calm_minutes|15}}", minValue: 0, maxValue: 30, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#C084FC")),
                        WidgetNode(
                            type: .hstack,
                            spacing: 6,
                            children: [
                                WidgetNode(type: .button, systemName: "plus", label: "+5m", action: WidgetNodeAction(type: .incrementState, stateKey: "calm_minutes", delta: 5), modifiers: WidgetNodeModifiers(padding: 5, surface: .liquidGlass, foregroundHex: "#C084FC", cornerRadius: 8, font: .style("caption2"), weight: .bold)),
                                WidgetNode(type: .toggle, systemName: "moon.stars.fill", label: "Wind Down", action: WidgetNodeAction(type: .toggleState, stateKey: "evening_calm"), stateKey: "evening_calm", modifiers: WidgetNodeModifiers(padding: 5, surface: .liquidGlass, cornerRadius: 8, font: .style("caption2")))
                            ]
                        )
                    ],
                    spacing: 6
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassBreathworkLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Breathwork · {{streak}}", systemName: "wind", accentHex: "#C084FC"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "plus", label: "+10 Min", action: WidgetNodeAction(type: .incrementState, stateKey: "calm_minutes", delta: 10), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#C084FC", cornerRadius: 10, font: .style("caption2"), weight: .bold))
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{technique}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold)),
                        WidgetNode(type: .text, text: "{{state.calm_minutes|15}} / 30 mindful minutes today", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Calm Goal", valueTemplate: "{{state.calm_minutes|15}}", minValue: 0, maxValue: 30, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#C084FC"))
                    ],
                    spacing: 6,
                    padding: 12
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Calm Minutes", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "weeklyMins", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#C084FC", frame: WidgetFrame(height: 126)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 92. Liquid Glass Travel Dock

    public static let glassTravelCompanionDock = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111192")!,
        name: "Liquid Glass Travel Dock",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"city":"Tokyo","localTime":"{{time.Asia/Tokyo}} JST","fxRate":"$1 = ¥154"}
            """
        ),
        root: glassTravelDockMediumRoot,
        familyLayouts: [
            .small: glassTravelDockSmallRoot,
            .medium: glassTravelDockMediumRoot,
            .large: glassTravelDockLargeRoot,
            .extraLarge: glassTravelDockExtraLargeRoot
        ]
    )

    private static func centennialDockTile(_ title: String, symbol: String, accentHex: String, url: String) -> WidgetNode {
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

    private static var glassTravelDockSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("{{city}}", systemName: "airplane", accentHex: "#38BDF8"),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        centennialDockTile("Maps", symbol: "map.fill", accentHex: "#34D399", url: "maps://"),
                        centennialDockTile("Wallet", symbol: "ticket.fill", accentHex: "#F59E0B", url: "shoebox://"),
                        centennialDockTile("Weather", symbol: "cloud.sun.fill", accentHex: "#38BDF8", url: "weather://"),
                        centennialDockTile("Photos", symbol: "camera.fill", accentHex: "#EC4899", url: "photos-redirect://")
                    ],
                    columns: 2
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 12)
        )
    }

    private static var glassTravelDockMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{city}} · {{localTime}}", systemName: "airplane", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{fxRate}}", systemName: "yensign.circle.fill", accentHex: "#F59E0B")
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        centennialDockTile("Maps", symbol: "map.fill", accentHex: "#34D399", url: "maps://"),
                        centennialDockTile("Wallet", symbol: "ticket.fill", accentHex: "#F59E0B", url: "shoebox://"),
                        centennialDockTile("Weather", symbol: "cloud.sun.fill", accentHex: "#38BDF8", url: "weather://"),
                        centennialDockTile("Photos", symbol: "camera.fill", accentHex: "#EC4899", url: "photos-redirect://")
                    ],
                    columns: 4
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassTravelDockLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{city}} · {{localTime}}", systemName: "airplane", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .toggle, systemName: "suitcase.fill", label: "Packed", action: WidgetNodeAction(type: .toggleState, stateKey: "trip_packed"), stateKey: "trip_packed", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 10,
                    children: [
                        centennialDockTile("Maps", symbol: "map.fill", accentHex: "#34D399", url: "maps://"),
                        centennialDockTile("Wallet", symbol: "ticket.fill", accentHex: "#F59E0B", url: "shoebox://"),
                        centennialDockTile("Weather", symbol: "cloud.sun.fill", accentHex: "#38BDF8", url: "weather://"),
                        centennialDockTile("Photos", symbol: "camera.fill", accentHex: "#EC4899", url: "photos-redirect://"),
                        centennialDockTile("Calendar", symbol: "calendar", accentHex: "#F87171", url: "calshow://"),
                        centennialDockTile("Notes", symbol: "note.text", accentHex: "#A78BFA", url: "mobilenotes://")
                    ],
                    columns: 3
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Exchange Rate · {{fxRate}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "Home Time {{date.time}} · Destination {{localTime}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                    ],
                    spacing: 4,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassTravelDockExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 14,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Travel Companion · {{city}} ({{localTime}})", systemName: "airplane", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{fxRate}}", systemName: "banknote.fill", accentHex: "#F59E0B"),
                        WidgetNode(type: .toggle, systemName: "suitcase.fill", label: "Packed", action: WidgetNodeAction(type: .toggleState, stateKey: "trip_packed"), stateKey: "trip_packed", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 12,
                    children: [
                        centennialDockTile("Maps", symbol: "map.fill", accentHex: "#34D399", url: "maps://"),
                        centennialDockTile("Wallet", symbol: "ticket.fill", accentHex: "#F59E0B", url: "shoebox://"),
                        centennialDockTile("Weather", symbol: "cloud.sun.fill", accentHex: "#38BDF8", url: "weather://"),
                        centennialDockTile("Photos", symbol: "camera.fill", accentHex: "#EC4899", url: "photos-redirect://"),
                        centennialDockTile("Calendar", symbol: "calendar", accentHex: "#F87171", url: "calshow://"),
                        centennialDockTile("Notes", symbol: "note.text", accentHex: "#A78BFA", url: "mobilenotes://")
                    ],
                    columns: 6
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{date.greeting}} — Home {{date.time}} · {{city}} {{localTime}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, monospacedDigit: true))
                    ],
                    padding: 14
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 93. Liquid Glass AI Token Budget

    public static let glassAICreditsUsageDeck = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111193")!,
        name: "Liquid Glass AI Token Budget",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#A78BFA",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"dailySpend":"$14.80","budgetCap":"$25.00","budgetRatio":0.59,"ttft":"340ms","tokSec":"118 tok/s","model":"Gemini Neon","tokensM":"8.4M","series":[4.2,5.1,6.0,5.8,7.3,7.9,8.4],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassAIBudgetMediumRoot,
        familyLayouts: [
            .small: glassAIBudgetSmallRoot,
            .medium: glassAIBudgetMediumRoot,
            .large: glassAIBudgetLargeRoot,
            .extraLarge: glassAIBudgetExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "AI {{dailySpend}} / {{budgetCap}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{tokensM}} tok · {{tokSec}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassAIBudgetSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("AI Spend", systemName: "cpu.fill", accentHex: "#A78BFA"),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton()
                    ]
                ),
                WidgetNode(type: .text, text: "{{dailySpend}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .gauge, label: "Cap {{budgetCap}}", valueTemplate: "{{budgetRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A78BFA")),
                WidgetNode(type: .text, text: "{{tokensM}} · {{ttft}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), design: .monospaced, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassAIBudgetMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("{{model}}", systemName: "sparkles", accentHex: "#A78BFA"),
                        WidgetNode(type: .text, text: "{{dailySpend}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "of {{budgetCap}}", valueTemplate: "{{budgetRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A78BFA"))
                    ],
                    spacing: 5,
                    frame: WidgetFrame(width: 148)
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "{{tokensM}} tok", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, design: .monospaced, monospacedDigit: true)),
                                WidgetNode(type: .spacer),
                                glassIconRefreshButton()
                            ]
                        ),
                        WidgetNode(type: .sparkline, valuesKey: "series", modifiers: WidgetNodeModifiers(foregroundHex: "#A78BFA", frame: WidgetFrame(height: 52, maxWidth: "infinity"))),
                        WidgetNode(type: .text, text: "TTFT {{ttft}} · {{tokSec}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), design: .monospaced, monospacedDigit: true))
                    ],
                    spacing: 5
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassAIBudgetLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("AI Token Budget · {{model}}", systemName: "sparkles", accentHex: "#A78BFA"),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton()
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "DAILY SPEND", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{dailySpend}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "TOKENS", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{tokensM}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .monospaced, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "P95 TTFT", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{ttft}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .monospaced, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "THROUGHPUT", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{tokSec}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .monospaced, monospacedDigit: true))], spacing: 2)
                    ],
                    columns: 2
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Token Volume (M)", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "series", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#A78BFA", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassAIBudgetExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("{{model}}", systemName: "sparkles", accentHex: "#A78BFA"),
                        WidgetNode(type: .text, text: "{{dailySpend}}", modifiers: WidgetNodeModifiers(font: .size(48), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Cap {{budgetCap}}", valueTemplate: "{{budgetRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A78BFA")),
                        WidgetNode(type: .text, text: "TTFT {{ttft}} · {{tokSec}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), design: .monospaced, monospacedDigit: true)),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton()
                    ],
                    spacing: 10,
                    padding: 16,
                    frame: WidgetFrame(width: 244)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Token Throughput (Millions)", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold)),
                        WidgetNode(type: .chart, valuesKey: "series", chartType: .area, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#A78BFA", frame: WidgetFrame(height: 224)))
                    ],
                    spacing: 10,
                    padding: 16
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 94. Liquid Glass On-Call & SLA

    public static let glassIncidentSLABoard = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111194")!,
        name: "Liquid Glass On-Call & SLA",
        family: .medium,
        refreshMinutes: 10,
        accentHex: "#34D399",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"onCall":"Primary · SRE","sla":"99.97%","errorBudget":0.86,"budgetPct":"86%","openIncidents":"0 P1 · 1 P2","mttr":"11m","incidents":[1,0,2,0,1,0,1],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassSLAMediumRoot,
        familyLayouts: [
            .small: glassSLASmallRoot,
            .medium: glassSLAMediumRoot,
            .large: glassSLALargeRoot,
            .extraLarge: glassSLAExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "SLA {{sla}} · {{openIncidents}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Budget {{budgetPct}} · MTTR {{mttr}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassSLASmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("{{onCall}}", systemName: "shield.checkered", accentHex: "#34D399"),
                WidgetNode(type: .text, text: "{{sla}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .monospaced, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .gauge, label: "Budget {{budgetPct}}", valueTemplate: "{{errorBudget}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                WidgetNode(type: .text, text: "{{openIncidents}} · MTTR {{mttr}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSLAMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("SLA Budget", systemName: "shield.checkered", accentHex: "#34D399"),
                        WidgetNode(type: .gauge, label: "{{budgetPct}}", valueTemplate: "{{errorBudget}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "{{sla}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, design: .monospaced, monospacedDigit: true))
                    ],
                    spacing: 5,
                    alignment: .center,
                    frame: WidgetFrame(width: 120)
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "{{onCall}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                                WidgetNode(type: .spacer),
                                glassIconRefreshButton()
                            ]
                        ),
                        WidgetNode(type: .text, text: "{{openIncidents}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "MTTR {{mttr}} · Error Budget {{budgetPct}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Remaining", valueTemplate: "{{errorBudget}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399"))
                    ],
                    spacing: 6
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSLALargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{onCall}} · SLA {{sla}}", systemName: "shield.checkered", accentHex: "#34D399"),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton()
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "ERROR BUDGET", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{budgetPct}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("title3"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "MTTR", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{mttr}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .monospaced, monospacedDigit: true))], spacing: 2)
                    ],
                    columns: 2
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Weekly Alerts · {{openIncidents}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "incidents", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 132)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSLAExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("{{onCall}}", systemName: "shield.checkered", accentHex: "#34D399"),
                        WidgetNode(type: .text, text: "{{sla}}", modifiers: WidgetNodeModifiers(font: .size(48), weight: .bold, design: .monospaced, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Budget {{budgetPct}}", valueTemplate: "{{errorBudget}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "{{openIncidents}} · MTTR {{mttr}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), monospacedDigit: true)),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton()
                    ],
                    spacing: 10,
                    padding: 16,
                    frame: WidgetFrame(width: 244)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Incident Frequency", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold)),
                        WidgetNode(type: .chart, valuesKey: "incidents", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 224)))
                    ],
                    spacing: 10,
                    padding: 16
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 95. Liquid Glass Alpine Snow Report

    public static let glassAlpineSnowPowder = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111195")!,
        name: "Liquid Glass Alpine Snow Report",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#7DD3FC",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"resort":"Alta · Little Cottonwood","fresh24":"14 in","base":"118 in","summitTemp":"19°F","lifts":"9/10 Open","liftRatio":0.9,"wind":"18 mph","snowWeek":[4,11,14,6,2,8,14],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassAlpineMediumRoot,
        familyLayouts: [
            .small: glassAlpineSmallRoot,
            .medium: glassAlpineMediumRoot,
            .large: glassAlpineLargeRoot,
            .extraLarge: glassAlpineExtraLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Lifts",
                valueTemplate: "{{liftRatio}}",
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
                    WidgetNode(type: .text, text: "{{resort}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true)),
                    WidgetNode(type: .text, text: "24h {{fresh24}} · Base {{base}} · {{summitTemp}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassAlpineSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Powder", systemName: "snowflake", accentHex: "#7DD3FC"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{fresh24}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{resort}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1)),
                WidgetNode(type: .text, text: "Base {{base}} · {{summitTemp}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassAlpineMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("24h Snow", systemName: "snowflake", accentHex: "#7DD3FC"),
                        WidgetNode(type: .text, text: "{{fresh24}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "Base {{base}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 4,
                    frame: WidgetFrame(width: 132)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{resort}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, lineLimit: 1)),
                        WidgetNode(type: .text, text: "Summit {{summitTemp}} · Wind {{wind}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "{{lifts}}", valueTemplate: "{{liftRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#7DD3FC")),
                        WidgetNode(type: .text, text: "{{lifts}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true))
                    ],
                    spacing: 5
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassAlpineLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{resort}}", systemName: "snowflake", accentHex: "#7DD3FC"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{lifts}}", systemName: "cablecar.fill", accentHex: "#34D399")
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "24H FRESH", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{fresh24}}", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "BASE DEPTH", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{base}}", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "SUMMIT", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{summitTemp}}", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, monospacedDigit: true))], spacing: 2)
                    ],
                    columns: 3
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Snowfall (in)", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "snowWeek", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#7DD3FC", frame: WidgetFrame(height: 132)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassAlpineExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("Alpine Storm", systemName: "snowflake", accentHex: "#7DD3FC"),
                        WidgetNode(type: .text, text: "{{fresh24}}", modifiers: WidgetNodeModifiers(font: .size(64), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{resort}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold)),
                        WidgetNode(type: .text, text: "Base {{base}} · {{summitTemp}} · Wind {{wind}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "{{lifts}}", valueTemplate: "{{liftRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#7DD3FC"))
                    ],
                    spacing: 8,
                    padding: 16,
                    frame: WidgetFrame(width: 248)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Storm Accumulation (in)", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold)),
                        WidgetNode(type: .chart, valuesKey: "snowWeek", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#7DD3FC", frame: WidgetFrame(height: 224)))
                    ],
                    spacing: 10,
                    padding: 16
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 96. Liquid Glass Tide & Swell

    public static let glassMarineTideSwell = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111196")!,
        name: "Liquid Glass Tide & Swell",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#06B6D4",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"spot":"Ocean Beach, SF","swell":"6.2 ft @ 14s","water":"56°F","wind":"Offshore 7 kt","nextHigh":"11:24 AM","nextLow":"05:48 PM","tides":[1.2,2.8,4.6,5.4,4.1,2.0,0.6],"hours":["6a","9a","12p","3p","6p","9p","12a"]}
            """
        ),
        root: glassTideMediumRoot,
        familyLayouts: [
            .small: glassTideSmallRoot,
            .medium: glassTideMediumRoot,
            .large: glassTideLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{swell}} · {{wind}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "High {{nextHigh}} · Low {{nextLow}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassTideSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Surf", systemName: "water.waves", accentHex: "#06B6D4"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{swell}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{spot}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1)),
                WidgetNode(type: .text, text: "High {{nextHigh}} · {{water}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassTideMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("{{spot}}", systemName: "water.waves", accentHex: "#06B6D4"),
                        WidgetNode(type: .text, text: "{{swell}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{wind}} · {{water}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
                    ],
                    spacing: 5,
                    frame: WidgetFrame(width: 156)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "TIDE CURVE", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .sparkline, valuesKey: "tides", modifiers: WidgetNodeModifiers(foregroundHex: "#06B6D4", frame: WidgetFrame(height: 48, maxWidth: "infinity"))),
                        WidgetNode(type: .text, text: "Hi {{nextHigh}} · Lo {{nextLow}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
                    ],
                    spacing: 5
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassTideLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{spot}}", systemName: "water.waves", accentHex: "#06B6D4"),
                        WidgetNode(type: .spacer),
                        glassBadge("{{wind}}", systemName: "wind", accentHex: "#34D399")
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([WidgetNode(type: .text, text: "SWELL", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{swell}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "WATER", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{water}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "NEXT HIGH", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{nextHigh}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2),
                        glassCard([WidgetNode(type: .text, text: "NEXT LOW", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .text, text: "{{nextLow}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, monospacedDigit: true))], spacing: 2)
                    ],
                    columns: 2
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Hourly Tide Height (ft)", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "tides", chartType: .area, labelsKey: "hours", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#06B6D4", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 97. Liquid Glass Spend Envelope

    public static let glassMonthlyBudgetEnvelope = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111197")!,
        name: "Liquid Glass Spend Envelope",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#34D399",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"safeDaily":"$62/day","diningRatio":0.62,"groceryRatio":0.74,"travelRatio":0.35,"dining":"$248 / $400","groceries":"$444 / $600","travel":"$175 / $500"}
            """
        ),
        root: glassBudgetMediumRoot,
        familyLayouts: [
            .small: glassBudgetSmallRoot,
            .medium: glassBudgetMediumRoot,
            .large: glassBudgetLargeRoot,
            .extraLarge: glassBudgetExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "Safe {{safeDaily}} · Left ${{state.budget_left|420}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Month {{date.monthPercent}} elapsed", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassBudgetSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Budget", systemName: "creditcard.fill", accentHex: "#34D399"),
                WidgetNode(type: .text, text: "${{state.budget_left|420}}", modifiers: WidgetNodeModifiers(font: .size(30), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Safe {{safeDaily}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .button, systemName: "minus", label: "-$15 Spend", action: WidgetNodeAction(type: .incrementState, stateKey: "budget_left", delta: -15), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#34D399", cornerRadius: 8, font: .style("caption2"), weight: .bold))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassBudgetMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Safe / Day", systemName: "creditcard.fill", accentHex: "#34D399"),
                        WidgetNode(type: .text, text: "${{state.budget_left|420}}", modifiers: WidgetNodeModifiers(font: .size(30), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .button, systemName: "minus", label: "-$15", action: WidgetNodeAction(type: .incrementState, stateKey: "budget_left", delta: -15), modifiers: WidgetNodeModifiers(padding: 5, surface: .liquidGlass, foregroundHex: "#34D399", cornerRadius: 8, font: .style("caption2"), weight: .bold))
                    ],
                    spacing: 5,
                    frame: WidgetFrame(width: 138)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Dining · {{dining}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Dining", valueTemplate: "{{diningRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B")),
                        WidgetNode(type: .text, text: "Groceries · {{groceries}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Groceries", valueTemplate: "{{groceryRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "Travel · {{travel}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Travel", valueTemplate: "{{travelRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
                    ],
                    spacing: 4
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassBudgetLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{date.month}} Envelopes", systemName: "creditcard.fill", accentHex: "#34D399"),
                        WidgetNode(type: .spacer),
                        glassBadge("Safe {{safeDaily}}", systemName: "checkmark.circle.fill", accentHex: "#34D399")
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Remaining Discretionary", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .text, text: "${{state.budget_left|420}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{date.month}} {{date.monthPercent}} elapsed", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 4,
                    padding: 12
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Dining · {{dining}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Dining", valueTemplate: "{{diningRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B")),
                        WidgetNode(type: .text, text: "Groceries · {{groceries}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Groceries", valueTemplate: "{{groceryRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "Travel · {{travel}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Travel", valueTemplate: "{{travelRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassBudgetExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("{{date.month}} Budget", systemName: "creditcard.fill", accentHex: "#34D399"),
                        WidgetNode(type: .text, text: "${{state.budget_left|420}}", modifiers: WidgetNodeModifiers(font: .size(56), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "Safe {{safeDaily}} · Month {{date.monthPercent}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), monospacedDigit: true)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "minus", label: "Log -$15 Expense", action: WidgetNodeAction(type: .incrementState, stateKey: "budget_left", delta: -15), modifiers: WidgetNodeModifiers(padding: 8, surface: .liquidGlass, foregroundHex: "#34D399", cornerRadius: 12, font: .style("caption"), weight: .bold))
                    ],
                    spacing: 8,
                    padding: 18,
                    frame: WidgetFrame(width: 256)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "CATEGORY ENVELOPES", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                        WidgetNode(type: .text, text: "Dining · {{dining}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Dining", valueTemplate: "{{diningRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B")),
                        WidgetNode(type: .text, text: "Groceries · {{groceries}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Groceries", valueTemplate: "{{groceryRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "Travel · {{travel}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Travel", valueTemplate: "{{travelRatio}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
                    ],
                    spacing: 8,
                    padding: 18
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 98. Liquid Glass Dividend Income

    public static let glassDividendYieldTracker = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111198")!,
        name: "Liquid Glass Dividend Income",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#FBBF24",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"annual":"$4,860","yield":"3.42%","nextPayout":"SCHD · $312","nextDate":"Jun 28","quarters":[1080,1190,1240,1350],"qLabels":["Q1","Q2","Q3","Q4"]}
            """
        ),
        root: glassDividendMediumRoot,
        familyLayouts: [
            .small: glassDividendSmallRoot,
            .medium: glassDividendMediumRoot,
            .large: glassDividendLargeRoot,
            .extraLarge: glassDividendExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "Div {{annual}}/yr ({{yield}})", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Next: {{nextPayout}} · {{nextDate}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassDividendSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Yield {{yield}}", systemName: "dollarsign.circle.fill", accentHex: "#FBBF24"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{annual}}", modifiers: WidgetNodeModifiers(font: .size(30), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Annual Dividends", modifiers: WidgetNodeModifiers(font: .style("caption2"))),
                WidgetNode(type: .text, text: "{{nextPayout}} · {{nextDate}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDividendMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Dividends", systemName: "dollarsign.circle.fill", accentHex: "#FBBF24"),
                        WidgetNode(type: .text, text: "{{annual}}", modifiers: WidgetNodeModifiers(font: .size(30), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "Yield {{yield}} · {{nextDate}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 5,
                    frame: WidgetFrame(width: 152)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "QUARTERLY PAYOUTS", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .chart, valuesKey: "quarters", chartType: .bar, labelsKey: "qLabels", showAxes: false, modifiers: WidgetNodeModifiers(foregroundHex: "#FBBF24", frame: WidgetFrame(height: 54))),
                        WidgetNode(type: .text, text: "Next: {{nextPayout}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true))
                    ],
                    spacing: 4
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDividendLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Dividend Income", systemName: "dollarsign.circle.fill", accentHex: "#FBBF24"),
                        WidgetNode(type: .spacer),
                        glassBadge("Yield {{yield}}", systemName: "percent", accentHex: "#34D399")
                    ]
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{annual}} / year", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "Next Ex-Div: {{nextPayout}} on {{nextDate}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                    ],
                    spacing: 4,
                    padding: 12
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Quarterly Income ($)", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "quarters", chartType: .bar, labelsKey: "qLabels", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#FBBF24", frame: WidgetFrame(height: 132)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDividendExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("Passive Income", systemName: "dollarsign.circle.fill", accentHex: "#FBBF24"),
                        WidgetNode(type: .text, text: "{{annual}}", modifiers: WidgetNodeModifiers(font: .size(54), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "Portfolio Yield {{yield}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("headline"), weight: .semibold)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "Next Payout · {{nextPayout}} ({{nextDate}})", modifiers: WidgetNodeModifiers(font: .style("subheadline"), monospacedDigit: true))
                    ],
                    spacing: 8,
                    padding: 18,
                    frame: WidgetFrame(width: 260)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Quarterly Dividend Progression ($)", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold)),
                        WidgetNode(type: .chart, valuesKey: "quarters", chartType: .bar, labelsKey: "qLabels", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#FBBF24", frame: WidgetFrame(height: 224)))
                    ],
                    spacing: 10,
                    padding: 16
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 99. Liquid Glass Daily Journal

    public static let glassDailyJournalPrompt = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111199")!,
        name: "Liquid Glass Daily Journal",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#F472B6",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "entries": [
                {"date":"2026-06-15T08:00:00Z","prompt":"What is the one decision today that makes everything else easier?","theme":"Clarity"},
                {"date":"2026-06-15T14:00:00Z","prompt":"Which small moment gave you unexpected energy this morning?","theme":"Gratitude"},
                {"date":"2026-06-15T20:00:00Z","prompt":"What did you learn today that you want to carry into tomorrow?","theme":"Reflection"}
              ]
            }
            """
        ),
        root: glassJournalMediumRoot,
        familyLayouts: [
            .small: glassJournalSmallRoot,
            .medium: glassJournalMediumRoot,
            .large: glassJournalLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{theme}} · {{date.greeting}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, lineLimit: 1, accentable: true)),
                    WidgetNode(type: .text, text: "{{prompt}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), design: .serif, lineLimit: 2))
                ]
            )
        ],
        entriesPath: "entries"
    )

    private static var glassJournalSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("{{theme}}", systemName: "book.pages.fill", accentHex: "#F472B6"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{prompt}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .medium, design: .serif, lineLimit: 4)),
                WidgetNode(type: .text, text: "{{state.journal_entries|18}} entries", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassJournalMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{date.greeting}} · {{theme}}", systemName: "book.pages.fill", accentHex: "#F472B6"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "plus", label: "Log", action: WidgetNodeAction(type: .incrementState, stateKey: "journal_entries", delta: 1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, foregroundHex: "#F472B6", cornerRadius: 10, font: .style("caption2"), weight: .bold))
                    ]
                ),
                WidgetNode(type: .text, text: "{{prompt}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .medium, design: .serif, lineLimit: 3)),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(type: .text, text: "{{date.weekday}}, {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("caption2"))),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{state.journal_entries|18}} logged", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassJournalLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 14,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Daily Journal · {{theme}}", systemName: "book.pages.fill", accentHex: "#F472B6"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .toggle, systemName: "heart.fill", label: "Grateful", action: WidgetNodeAction(type: .toggleState, stateKey: "journal_grateful"), stateKey: "journal_grateful", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(type: .text, text: "{{date.greeting}}, {{date.weekday}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold)),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{prompt}}", modifiers: WidgetNodeModifiers(font: .size(22), weight: .semibold, design: .serif, lineLimit: 5))
                    ],
                    padding: 16
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(type: .text, text: "{{state.journal_entries|18}} entries · Day {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "plus", label: "Log Entry", action: WidgetNodeAction(type: .incrementState, stateKey: "journal_entries", delta: 1), modifiers: WidgetNodeModifiers(padding: 7, surface: .liquidGlass, foregroundHex: "#F472B6", cornerRadius: 10, font: .style("caption"), weight: .bold))
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        )
    }

    // MARK: - 100. Liquid Glass StandBy Suite (All 7 Families)

    public static let glassCentennialStandBySuite = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111200")!,
        name: "Liquid Glass StandBy Suite",
        family: .accessoryRectangular,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"temp":"66°","condition":"Clear","nextEvent":"10:00 Studio Demo","alarm":"06:30"}
            """
        ),
        root: glassCentennialRectangularRoot,
        familyLayouts: [
            .accessoryRectangular: glassCentennialRectangularRoot,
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
                text: "{{date.greeting}} · {{temp}} · {{nextEvent}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            ),
            .small: WidgetNode(
                type: .vstack,
                spacing: 6,
                alignment: .leading,
                children: [
                    glassBadge("{{temp}} · {{condition}}", systemName: "sparkles", accentHex: "#38BDF8"),
                    WidgetNode(type: .spacer),
                    WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)),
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
                            glassBadge("{{temp}} {{condition}}", systemName: "sparkles", accentHex: "#38BDF8"),
                            WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(36), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)),
                            WidgetNode(type: .text, text: "Alarm {{alarm}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                        ],
                        spacing: 4,
                        frame: WidgetFrame(width: 148)
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "{{date.greeting}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 2)),
                            WidgetNode(type: .spacer),
                            WidgetNode(type: .gauge, label: "Day {{date.dayPercent}}", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
                        ],
                        spacing: 4
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            ),
            .large: WidgetNode(
                type: .vstack,
                spacing: 14,
                alignment: .leading,
                children: [
                    WidgetNode(
                        type: .hstack,
                        children: [
                            glassBadge("{{date.greeting}}", systemName: "sparkles", accentHex: "#38BDF8"),
                            WidgetNode(type: .spacer),
                            glassBadge("{{temp}} · {{condition}}", systemName: "sun.max.fill", accentHex: "#F59E0B")
                        ]
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(62), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)),
                            WidgetNode(type: .text, text: "{{date.weekday}}, {{date.month}} {{date.day}} · Alarm {{alarm}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, monospacedDigit: true))
                        ],
                        spacing: 4,
                        padding: 14
                    ),
                    WidgetNode(
                        type: .grid,
                        spacing: 10,
                        children: [
                            glassCard([WidgetNode(type: .text, text: "DAY", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .gauge, label: "{{date.dayPercent}}", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")), WidgetNode(type: .text, text: "{{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, monospacedDigit: true))], spacing: 4, alignment: .center),
                            glassCard([WidgetNode(type: .text, text: "YEAR", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)), WidgetNode(type: .gauge, label: "{{date.yearPercent}}", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7")), WidgetNode(type: .text, text: "{{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, monospacedDigit: true))], spacing: 4, alignment: .center)
                        ],
                        columns: 2
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "Next: {{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1))
                        ],
                        padding: 10
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            ),
            .extraLarge: WidgetNode(
                type: .hstack,
                spacing: 16,
                children: [
                    glassCard(
                        [
                            glassBadge("{{date.greeting}} · {{temp}} {{condition}}", systemName: "sparkles", accentHex: "#38BDF8"),
                            WidgetNode(type: .spacer),
                            WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(104), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)),
                            WidgetNode(type: .text, text: "{{date.weekday}}, {{date.month}} {{date.day}}, {{date.year}} · Alarm {{alarm}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .semibold, monospacedDigit: true))
                        ],
                        spacing: 8,
                        padding: 18
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "UP NEXT", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, lineLimit: 2)),
                            WidgetNode(type: .divider),
                            WidgetNode(type: .text, text: "Day {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                            WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                            WidgetNode(type: .text, text: "Year {{date.yearPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                            WidgetNode(type: .gauge, label: "Year", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7"))
                        ],
                        spacing: 8,
                        padding: 18,
                        frame: WidgetFrame(width: 240)
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 18)
            )
        ],
        relevance: WidgetRelevance(score: 95, durationMinutes: 240)
    )

    private static var glassCentennialRectangularRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 2,
            alignment: .leading,
            children: [
                WidgetNode(type: .text, text: "{{date.greeting}} · {{temp}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{nextEvent}} · Day {{date.dayPercent}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
            ]
        )
    }
}
