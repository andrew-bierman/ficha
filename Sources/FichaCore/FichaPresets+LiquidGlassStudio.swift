import Foundation

/// Widgetsmith & Ro-class Liquid Glass Studio catalog presets (66–75).
extension FichaPresets {
    // MARK: - 66. Liquid Glass Sleep & Recovery (Ro / Oura-class)

    public static let glassRoSleepRecovery = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111166")!,
        name: "Liquid Glass Sleep & Recovery",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#818CF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"score":88,"duration":"7h 52m","deep":"1h 48m","rem":"2h 06m","efficiency":"94%","bedtime":"10:42 PM","hours":[7.2,7.8,6.9,8.1,7.5,8.3,7.9],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassSleepMediumRoot,
        familyLayouts: [
            .small: glassSleepSmallRoot,
            .medium: glassSleepMediumRoot,
            .large: glassSleepLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Sleep",
                value: 88,
                valueTemplate: "{{score}}",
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
                    WidgetNode(type: .text, text: "Sleep {{score}} · {{duration}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Deep {{deep}} · REM {{rem}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassSleepSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("Sleep", systemName: "bed.double.fill", accentHex: "#818CF8"),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(type: .gauge, label: "Score", value: 88, valueTemplate: "{{score}}", minValue: 0, maxValue: 100, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8")),
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "{{duration}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, design: .rounded, monospacedDigit: true)),
                                WidgetNode(type: .text, text: "Eff {{efficiency}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                            ]
                        )
                    ]
                ),
                WidgetNode(type: .text, text: "Deep {{deep}} · REM {{rem}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSleepMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("Sleep Score", systemName: "moon.zzz.fill", accentHex: "#818CF8"),
                    WidgetNode(
                        type: .hstack,
                        spacing: 10,
                        children: [
                            WidgetNode(type: .gauge, label: "Sleep", value: 88, valueTemplate: "{{score}}", minValue: 0, maxValue: 100, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8")),
                            WidgetNode(
                                type: .vstack,
                                spacing: 2,
                                alignment: .leading,
                                children: [
                                    WidgetNode(type: .text, text: "{{duration}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .rounded, monospacedDigit: true)),
                                    WidgetNode(type: .text, text: "Bed {{bedtime}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                                ]
                            )
                        ]
                    ),
                    WidgetNode(type: .text, text: "Deep {{deep}} · REM {{rem}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                ],
                spacing: 6
            ),
            glassCard(
                [
                    WidgetNode(type: .text, text: "7-Night Hours", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold)),
                    WidgetNode(type: .chart, valuesKey: "hours", chartType: .bar, labelsKey: "days", modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8", frame: WidgetFrame(height: 82)))
                ],
                spacing: 6
            )
        ]
    }

    private static var glassSleepMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassSleepMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSleepLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassSleepMediumColumns),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                glassBadge("Recovery Efficiency · {{efficiency}}", systemName: "sparkles", accentHex: "#818CF8"),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .toggle, systemName: "sun.max.fill", label: "Rested", action: WidgetNodeAction(type: .toggleState, stateKey: "sleep_rested"), stateKey: "sleep_rested", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                            ]
                        ),
                        WidgetNode(type: .chart, valuesKey: "hours", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#818CF8", frame: WidgetFrame(height: 108)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 67. Liquid Glass World Clock Studio (Widgetsmith-class)

    public static let glassWidgetsmithWorldClock = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111167")!,
        name: "Liquid Glass World Clock",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"c1Name":"San Francisco","c1Code":"SFO","c1Time":"{{time.America/Los_Angeles}}","c1Offset":"Pacific","c2Name":"New York","c2Code":"NYC","c2Time":"{{time.America/New_York}}","c2Offset":"+3h","c3Name":"London","c3Code":"LON","c3Time":"{{time.Europe/London}}","c3Offset":"+8h","c4Name":"Tokyo","c4Code":"TYO","c4Time":"{{time.Asia/Tokyo}}","c4Offset":"+17h"}
            """
        ),
        root: glassWorldClockMediumRoot,
        familyLayouts: [
            .small: glassWorldClockSmallRoot,
            .medium: glassWorldClockMediumRoot,
            .large: glassWorldClockLargeRoot,
            .extraLarge: glassWorldClockExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{c1Code}} {{c1Time}} · {{c2Code}} {{c2Time}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{c3Code}} {{c3Time}} · {{c4Code}} {{c4Time}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{c1Code}} {{c1Time}} · {{c4Code}} {{c4Time}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            )
        ]
    )

    private static func glassWorldTile(code: String, name: String, time: String, offset: String, symbol: String, accentHex: String) -> WidgetNode {
        glassCard(
            [
                WidgetNode(
                    type: .hstack,
                    spacing: 4,
                    children: [
                        WidgetNode(type: .symbol, systemName: symbol, modifiers: WidgetNodeModifiers(foregroundHex: accentHex, font: .style("caption2"))),
                        WidgetNode(type: .text, text: code, modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: offset, modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ]
                ),
                WidgetNode(type: .text, text: time, modifiers: WidgetNodeModifiers(font: .size(24), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: name, modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1))
            ],
            spacing: 4,
            padding: 10,
            cornerRadius: 14
        )
    }

    private static var glassWorldClockSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("World Clock", systemName: "globe.americas.fill", accentHex: "#38BDF8"),
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(type: .text, text: "{{c1Code}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{c1Time}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .rounded, monospacedDigit: true))
                    ]
                ),
                WidgetNode(type: .divider),
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(type: .text, text: "{{c4Code}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{c4Time}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .rounded, monospacedDigit: true))
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassWorldClockMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("World Clock", systemName: "globe", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{date.weekdayShort}} {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold))
                    ]
                ),
                WidgetNode(
                    type: .hstack,
                    spacing: 8,
                    children: [
                        glassWorldTile(code: "{{c1Code}}", name: "{{c1Name}}", time: "{{c1Time}}", offset: "{{c1Offset}}", symbol: "sun.max.fill", accentHex: "#F59E0B"),
                        glassWorldTile(code: "{{c2Code}}", name: "{{c2Name}}", time: "{{c2Time}}", offset: "{{c2Offset}}", symbol: "sun.max.fill", accentHex: "#38BDF8"),
                        glassWorldTile(code: "{{c4Code}}", name: "{{c4Name}}", time: "{{c4Time}}", offset: "{{c4Offset}}", symbol: "moon.stars.fill", accentHex: "#A855F7")
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassWorldClockLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                glassBadge("World Clock Studio · {{date.short}}", systemName: "globe.americas.fill", accentHex: "#38BDF8"),
                WidgetNode(
                    type: .grid,
                    spacing: 10,
                    children: [
                        glassWorldTile(code: "{{c1Code}}", name: "{{c1Name}}", time: "{{c1Time}}", offset: "{{c1Offset}}", symbol: "sun.max.fill", accentHex: "#F59E0B"),
                        glassWorldTile(code: "{{c2Code}}", name: "{{c2Name}}", time: "{{c2Time}}", offset: "{{c2Offset}}", symbol: "sun.max.fill", accentHex: "#38BDF8"),
                        glassWorldTile(code: "{{c3Code}}", name: "{{c3Name}}", time: "{{c3Time}}", offset: "{{c3Offset}}", symbol: "sunset.fill", accentHex: "#FB7185"),
                        glassWorldTile(code: "{{c4Code}}", name: "{{c4Name}}", time: "{{c4Time}}", offset: "{{c4Offset}}", symbol: "moon.stars.fill", accentHex: "#A855F7")
                    ],
                    columns: 2
                ),
                WidgetNode(type: .gauge, label: "Local Day Progress", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassWorldClockExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 16,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Global Time Desk", systemName: "globe", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{date.weekday}}, {{date.month}} {{date.day}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold))
                    ]
                ),
                WidgetNode(
                    type: .hstack,
                    spacing: 12,
                    children: [
                        glassWorldTile(code: "{{c1Code}}", name: "{{c1Name}}", time: "{{c1Time}}", offset: "{{c1Offset}}", symbol: "sun.max.fill", accentHex: "#F59E0B"),
                        glassWorldTile(code: "{{c2Code}}", name: "{{c2Name}}", time: "{{c2Time}}", offset: "{{c2Offset}}", symbol: "sun.max.fill", accentHex: "#38BDF8"),
                        glassWorldTile(code: "{{c3Code}}", name: "{{c3Name}}", time: "{{c3Time}}", offset: "{{c3Offset}}", symbol: "sunset.fill", accentHex: "#FB7185"),
                        glassWorldTile(code: "{{c4Code}}", name: "{{c4Name}}", time: "{{c4Time}}", offset: "{{c4Offset}}", symbol: "moon.stars.fill", accentHex: "#A855F7")
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(type: .gauge, label: "Day Elapsed", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        )
    }

    // MARK: - 68. Liquid Glass Pomodoro Sprint Timer

    public static let glassPomodoroDeepWork = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111168")!,
        name: "Liquid Glass Pomodoro Sprint",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#FB7185",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"task":"Ship Liquid Glass v2","endsAt":"today 23:59","goal":6,"minutes":[75,100,125,90,150,110,125],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassPomodoroMediumRoot,
        familyLayouts: [
            .small: glassPomodoroSmallRoot,
            .medium: glassPomodoroMediumRoot,
            .large: glassPomodoroLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Sprint",
                value: 4,
                valueTemplate: "{{state.pomodoro_sprints|4}}",
                minValue: 0,
                maxValue: 6,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{task}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true)),
                    WidgetNode(type: .text, text: "Sprint {{state.pomodoro_sprints|4}}/{{goal}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "Pomodoro {{state.pomodoro_sprints|4}}/{{goal}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            )
        ]
    )

    private static var glassPomodoroSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Sprint {{state.pomodoro_sprints|4}}/{{goal}}", systemName: "flame.fill", accentHex: "#FB7185"),
                WidgetNode(type: .liveDate, targetDate: "{{endsAt}}", dateStyle: .timer, modifiers: WidgetNodeModifiers(font: .size(24), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{task}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .button, systemName: "plus", label: "Done", action: WidgetNodeAction(type: .incrementState, stateKey: "pomodoro_sprints", delta: 1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassPomodoroMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("Deep Sprint", systemName: "timer", accentHex: "#FB7185"),
                    WidgetNode(type: .liveDate, targetDate: "{{endsAt}}", dateStyle: .timer, modifiers: WidgetNodeModifiers(font: .size(26), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{task}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1))
                ],
                spacing: 6
            ),
            glassCard(
                [
                    WidgetNode(type: .gauge, label: "Sprints {{state.pomodoro_sprints|4}}/{{goal}}", value: 4, valueTemplate: "{{state.pomodoro_sprints|4}}", minValue: 0, maxValue: 6, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#FB7185")),
                    WidgetNode(
                        type: .hstack,
                        spacing: 6,
                        children: [
                            WidgetNode(type: .button, systemName: "plus.circle.fill", label: "+1", action: WidgetNodeAction(type: .incrementState, stateKey: "pomodoro_sprints", delta: 1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold)),
                            WidgetNode(type: .button, systemName: "arrow.counterclockwise", label: "", action: WidgetNodeAction(type: .setState, stateKey: "pomodoro_sprints", value: "0"), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10))
                        ]
                    )
                ],
                spacing: 8
            )
        ]
    }

    private static var glassPomodoroMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassPomodoroMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassPomodoroLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassPomodoroMediumColumns),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Weekly Focus Minutes", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "minutes", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#FB7185", frame: WidgetFrame(height: 118)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 69. Liquid Glass Savings Vault & Goal Tracker

    public static let glassSavingsMilestone = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111169")!,
        name: "Liquid Glass Savings Vault",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#10B981",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"goalName":"Kyoto Sabbatical","saved":"$18,400","target":"$24,000","progress":0.767,"monthly":"+$1,200","history":[9200,10800,12400,13900,15200,16900,18400],"months":["J","F","M","A","M","J","J"]}
            """
        ),
        root: glassSavingsMediumRoot,
        familyLayouts: [
            .small: glassSavingsSmallRoot,
            .medium: glassSavingsMediumRoot,
            .large: glassSavingsLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Goal",
                value: 0.767,
                valueTemplate: "{{progress}}",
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
                    WidgetNode(type: .text, text: "{{goalName}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true)),
                    WidgetNode(type: .text, text: "{{saved}} / {{target}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassSavingsSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("Vault", systemName: "banknote.fill", accentHex: "#10B981"),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(type: .gauge, label: "Saved", value: 0.767, valueTemplate: "{{progress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#10B981")),
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "{{saved}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .bold, design: .rounded, monospacedDigit: true)),
                                WidgetNode(type: .text, text: "of {{target}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                            ]
                        )
                    ]
                ),
                WidgetNode(type: .text, text: "{{goalName}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSavingsMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("{{goalName}}", systemName: "banknote.fill", accentHex: "#10B981"),
                    WidgetNode(type: .text, text: "{{saved}}", modifiers: WidgetNodeModifiers(font: .size(26), weight: .bold, design: .rounded, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Target {{target}} · {{monthly}}/mo", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                ],
                spacing: 5
            ),
            glassCard(
                [
                    WidgetNode(type: .gauge, label: "Funded", value: 0.767, valueTemplate: "{{progress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#10B981")),
                    WidgetNode(type: .button, systemName: "plus", label: "Boost ({{state.vault_boosts|0}})", action: WidgetNodeAction(type: .incrementState, stateKey: "vault_boosts", delta: 1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold))
                ],
                spacing: 8,
                alignment: .center,
                frame: WidgetFrame(width: 122)
            )
        ]
    }

    private static var glassSavingsMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassSavingsMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSavingsLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassSavingsMediumColumns),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Balance Growth", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "history", chartType: .area, labelsKey: "months", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#10B981", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 70. Liquid Glass GitHub PR & CI Velocity

    public static let glassGitHubPRVelocity = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111170")!,
        name: "Liquid Glass PR & CI Velocity",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#A855F7",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"repo":"andrew-bierman/ficha","openPRs":3,"mergedWeek":28,"ciPassRate":"99.2%","mergedSeries":[3,5,4,6,3,4,3],"ciTrend":[98.5,99.0,99.1,98.8,99.4,99.5,99.2],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassPRVelocityMediumRoot,
        familyLayouts: [
            .small: glassPRVelocitySmallRoot,
            .medium: glassPRVelocityMediumRoot,
            .large: glassPRVelocityLargeRoot,
            .extraLarge: glassPRVelocityExtraLargeRoot
        ]
    )

    private static var glassPRVelocitySmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("CI {{ciPassRate}}", systemName: "checkmark.shield.fill", accentHex: "#34D399"),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton(cornerRadius: 8)
                    ]
                ),
                WidgetNode(type: .text, text: "{{mergedWeek}} PRs", modifiers: WidgetNodeModifiers(font: .size(26), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .sparkline, valuesKey: "mergedSeries", modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7", frame: WidgetFrame(height: 28))),
                WidgetNode(type: .text, text: "{{openPRs}} open · 7d velocity", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassPRVelocityHeaderAndStats: [WidgetNode] {
        [
            WidgetNode(
                type: .hstack,
                children: [
                    glassBadge("{{repo}}", systemName: "arrow.triangle.pull", accentHex: "#A855F7"),
                    WidgetNode(type: .spacer),
                    glassIconRefreshButton()
                ]
            ),
            WidgetNode(
                type: .hstack,
                spacing: 8,
                children: [
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "MERGED 7D", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{mergedWeek}}", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true))
                        ],
                        spacing: 3,
                        cornerRadius: 14
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "OPEN PRS", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{openPRs}}", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true))
                        ],
                        spacing: 3,
                        cornerRadius: 14
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "CI GREEN", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{ciPassRate}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true))
                        ],
                        spacing: 3,
                        cornerRadius: 14
                    )
                ]
            )
        ]
    }

    private static var glassPRVelocityMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: glassPRVelocityHeaderAndStats,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassPRVelocityLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: glassPRVelocityHeaderAndStats + [
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Merged PRs per Day", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "mergedSeries", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7", frame: WidgetFrame(height: 118)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassPRVelocityExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 14,
            children: [
                WidgetNode(
                    type: .vstack,
                    spacing: 12,
                    alignment: .leading,
                    children: glassPRVelocityHeaderAndStats + [
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "Merged PR Velocity", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                                WidgetNode(type: .chart, valuesKey: "mergedSeries", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7", frame: WidgetFrame(height: 118)))
                            ],
                            spacing: 6,
                            padding: 12
                        )
                    ],
                    modifiers: WidgetNodeModifiers(frame: WidgetFrame(maxWidth: "infinity"))
                ),
                glassCard(
                    [
                        glassBadge("CI Pass Rate Trend (%)", systemName: "checkmark.shield.fill", accentHex: "#34D399"),
                        WidgetNode(type: .chart, valuesKey: "ciTrend", chartType: .area, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 220)))
                    ],
                    spacing: 10,
                    padding: 14
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        )
    }

    // MARK: - 71. Liquid Glass Golden Hour & Solar Arc

    public static let glassGoldenHourSolar = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111171")!,
        name: "Liquid Glass Golden Hour",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F59E0B",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"city":"Big Sur","sunrise":"06:54","solarNoon":"12:18","sunset":"17:42","goldenHour":"17:04","daylight":"10h 48m","solarProgress":0.62,"lightCurve":[12,38,68,94,88,62,24],"slots":["6a","8a","10a","12p","2p","4p","6p"]}
            """
        ),
        root: glassSolarMediumRoot,
        familyLayouts: [
            .small: glassSolarSmallRoot,
            .medium: glassSolarMediumRoot,
            .large: glassSolarLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Sun",
                value: 0.62,
                valueTemplate: "{{solarProgress}}",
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
                    WidgetNode(type: .text, text: "Golden Hour {{goldenHour}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Rise {{sunrise}} · Set {{sunset}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "Golden Hour {{goldenHour}} · Set {{sunset}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            )
        ]
    )

    private static var glassSolarSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Golden Hour", systemName: "sun.horizon.fill", accentHex: "#F59E0B"),
                WidgetNode(type: .text, text: "{{goldenHour}}", modifiers: WidgetNodeModifiers(font: .size(30), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Sunset {{sunset}} · {{city}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .gauge, label: "Daylight {{daylight}}", value: 0.62, valueTemplate: "{{solarProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSolarMediumRows: [WidgetNode] {
        [
            WidgetNode(
                type: .hstack,
                children: [
                    glassBadge("{{city}} · Solar", systemName: "sun.horizon.fill", accentHex: "#F59E0B"),
                    WidgetNode(type: .spacer),
                    glassBadge("Golden {{goldenHour}}", systemName: "camera.aperture", accentHex: "#FBBF24")
                ]
            ),
            WidgetNode(
                type: .hstack,
                spacing: 8,
                children: [
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "SUNRISE", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{sunrise}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .rounded, monospacedDigit: true))
                        ],
                        spacing: 3,
                        cornerRadius: 14
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "SOLAR NOON", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{solarNoon}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .rounded, monospacedDigit: true))
                        ],
                        spacing: 3,
                        cornerRadius: 14
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "SUNSET", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{sunset}}", modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", font: .style("title3"), weight: .bold, design: .rounded, monospacedDigit: true))
                        ],
                        spacing: 3,
                        cornerRadius: 14
                    )
                ]
            )
        ]
    }

    private static var glassSolarMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: glassSolarMediumRows,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSolarLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: glassSolarMediumRows + [
                glassCard(
                    [
                        WidgetNode(type: .gauge, label: "Daylight Arc · {{daylight}}", value: 0.62, valueTemplate: "{{solarProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B")),
                        WidgetNode(type: .chart, valuesKey: "lightCurve", chartType: .area, labelsKey: "slots", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 72. Liquid Glass Photo Frame & Location Pill (Widgetsmith-class)

    public static let glassFramedPhotoGlass = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111172")!,
        name: "Liquid Glass Photo Frame",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#FDE68A",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"photoURL":"https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=900&q=80","caption":"Yosemite Dawn","location":"Sierra Nevada, CA","camera":"35mm · f/2.0"}
            """
        ),
        root: glassPhotoSmallRoot,
        familyLayouts: [
            .small: glassPhotoSmallRoot,
            .medium: glassPhotoMediumRoot,
            .large: glassPhotoLargeRoot
        ]
    )

    private static var glassPhotoSmallRoot: WidgetNode {
        WidgetNode(
            type: .zstack,
            alignment: .bottom,
            children: [
                WidgetNode(
                    type: .image,
                    systemName: "photo.fill",
                    label: "Featured photo",
                    imageURL: "{{photoURL}}",
                    contentMode: .fill,
                    modifiers: WidgetNodeModifiers(cornerRadius: 16, frame: WidgetFrame(height: 152, maxWidth: "infinity"))
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "{{caption}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, lineLimit: 1)),
                        WidgetNode(type: .text, text: "{{location}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1))
                    ],
                    spacing: 2,
                    padding: 8,
                    cornerRadius: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 8)
        )
    }

    private static var glassPhotoMediumRoot: WidgetNode {
        WidgetNode(
            type: .zstack,
            alignment: .bottom,
            children: [
                WidgetNode(
                    type: .image,
                    systemName: "photo.fill",
                    label: "Featured photo",
                    imageURL: "{{photoURL}}",
                    contentMode: .fill,
                    modifiers: WidgetNodeModifiers(cornerRadius: 16, frame: WidgetFrame(height: 150, maxWidth: "infinity"))
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(
                                    type: .vstack,
                                    spacing: 1,
                                    alignment: .leading,
                                    children: [
                                        WidgetNode(type: .text, text: "{{caption}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, lineLimit: 1)),
                                        WidgetNode(type: .text, text: "{{location}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1))
                                    ]
                                ),
                                WidgetNode(type: .spacer),
                                glassBadge("{{camera}}", systemName: "camera.fill")
                            ]
                        )
                    ],
                    spacing: 4,
                    padding: 10,
                    cornerRadius: 14
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 10)
        )
    }

    private static var glassPhotoLargeRoot: WidgetNode {
        WidgetNode(
            type: .zstack,
            alignment: .bottom,
            children: [
                WidgetNode(
                    type: .image,
                    systemName: "photo.fill",
                    label: "Featured photo",
                    imageURL: "{{photoURL}}",
                    contentMode: .fill,
                    modifiers: WidgetNodeModifiers(cornerRadius: 18, frame: WidgetFrame(height: 340, maxWidth: "infinity"))
                ),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                glassBadge("{{location}}", systemName: "mappin.and.ellipse", accentHex: "#FDE68A"),
                                WidgetNode(type: .spacer),
                                glassBadge("{{camera}}", systemName: "camera.aperture")
                            ]
                        ),
                        WidgetNode(type: .text, text: "{{caption}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .serif, lineLimit: 1)),
                        WidgetNode(type: .text, text: "Captured · {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 6,
                    padding: 12,
                    cornerRadius: 16
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 12)
        )
    }

    // MARK: - 73. Liquid Glass Habit Streak Matrix

    public static let glassHabitStreakMatrix = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111173")!,
        name: "Liquid Glass Habit Streak",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F97316",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"streak":18,"best":34,"weekly":[2,3,3,2,3,3,3],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassStreakMediumRoot,
        familyLayouts: [
            .small: glassStreakSmallRoot,
            .medium: glassStreakMediumRoot,
            .large: glassStreakLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Streak",
                value: 18,
                valueTemplate: "{{streak}}",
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
                    WidgetNode(type: .text, text: "{{streak}}-Day Streak", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Best {{best}}d · Keep going", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassStreakSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Streak", systemName: "flame.fill", accentHex: "#F97316"),
                WidgetNode(type: .text, text: "{{streak}}d", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Best {{best}}d", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .button, systemName: "checkmark", label: "Check In", action: WidgetNodeAction(type: .incrementState, stateKey: "streak_checkins", delta: 1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassStreakMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("Streak", systemName: "flame.fill", accentHex: "#F97316"),
                    WidgetNode(type: .text, text: "{{streak}} days", modifiers: WidgetNodeModifiers(font: .size(24), weight: .bold, design: .rounded, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Record {{best}}d", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                ],
                spacing: 5,
                frame: WidgetFrame(width: 128)
            ),
            glassCard(
                [
                    WidgetNode(type: .toggle, systemName: "book.fill", label: "Read 20m", action: WidgetNodeAction(type: .toggleState, stateKey: "streak_read"), stateKey: "streak_read", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"))),
                    WidgetNode(type: .toggle, systemName: "figure.run", label: "Move 30m", action: WidgetNodeAction(type: .toggleState, stateKey: "streak_move"), stateKey: "streak_move", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"))),
                    WidgetNode(type: .toggle, systemName: "brain.head.profile", label: "Meditate", action: WidgetNodeAction(type: .toggleState, stateKey: "streak_mind"), stateKey: "streak_mind", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                ],
                spacing: 6
            )
        ]
    }

    private static var glassStreakMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassStreakMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassStreakLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassStreakMediumColumns),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Completion Score", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "weekly", chartType: .area, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#F97316", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 74. Liquid Glass Event Countdown Atelier

    public static let glassCountdownAtelier = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111174")!,
        name: "Liquid Glass Countdown Atelier",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#EC4899",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"event1":"WWDC Keynote","progress1":0.78,"targetISO":"2027-06-07T17:00:00Z","event2":"Autumn Marathon","progress2":0.45,"event3":"Ski Season","progress3":0.32}
            """
        ),
        root: glassCountdownMediumRoot,
        familyLayouts: [
            .small: glassCountdownSmallRoot,
            .medium: glassCountdownMediumRoot,
            .large: glassCountdownLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Event",
                value: 0.78,
                valueTemplate: "{{progress1}}",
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
                    WidgetNode(type: .text, text: "{{event1}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true)),
                    WidgetNode(type: .text, text: "{{countdown.2027-06-07}} days left", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{countdown.2027-06-07}}d · {{event1}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            )
        ]
    )

    private static var glassCountdownSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("Countdown", systemName: "calendar.badge.clock", accentHex: "#EC4899"),
                WidgetNode(type: .text, text: "{{countdown.2027-06-07}}d", modifiers: WidgetNodeModifiers(font: .size(32), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{event1}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, lineLimit: 1)),
                WidgetNode(type: .gauge, label: "Ready", value: 0.78, valueTemplate: "{{progress1}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassCountdownMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Upcoming", systemName: "sparkles", accentHex: "#EC4899"),
                        WidgetNode(type: .text, text: "{{countdown.2027-06-07}} days", modifiers: WidgetNodeModifiers(font: .size(26), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{event1}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold, lineLimit: 1)),
                        WidgetNode(type: .liveDate, targetDate: "{{targetISO}}", dateStyle: .relative, modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                    ],
                    spacing: 4
                ),
                glassCard(
                    [
                        WidgetNode(type: .gauge, label: "Ready", value: 0.78, valueTemplate: "{{progress1}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899")),
                        WidgetNode(type: .text, text: "Milestone", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold))
                    ],
                    spacing: 6,
                    alignment: .center,
                    frame: WidgetFrame(width: 112)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static func glassMilestoneRow(title: String, countdownToken: String, progressKey: String, accentHex: String) -> WidgetNode {
        glassCard(
            [
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(type: .text, text: title, modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, lineLimit: 1)),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "\(countdownToken)d", modifiers: WidgetNodeModifiers(foregroundHex: accentHex, font: .style("headline"), weight: .bold, design: .rounded, monospacedDigit: true))
                    ]
                ),
                WidgetNode(type: .gauge, label: "Progress", valueTemplate: progressKey, minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: accentHex))
            ],
            spacing: 6,
            padding: 10,
            cornerRadius: 14
        )
    }

    private static var glassCountdownLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                glassBadge("Milestone Atelier", systemName: "calendar.badge.clock", accentHex: "#EC4899"),
                glassMilestoneRow(title: "{{event1}}", countdownToken: "{{countdown.2027-06-07}}", progressKey: "{{progress1}}", accentHex: "#EC4899"),
                glassMilestoneRow(title: "{{event2}}", countdownToken: "{{countdown.2027-10-12}}", progressKey: "{{progress2}}", accentHex: "#38BDF8"),
                glassMilestoneRow(title: "{{event3}}", countdownToken: "{{countdown.2027-12-01}}", progressKey: "{{progress3}}", accentHex: "#34D399")
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 75. Liquid Glass Executive StandBy Strip (Lock Screen & StandBy)

    public static let glassLockScreenVitalStrip = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111175")!,
        name: "Liquid Glass Executive Strip",
        family: .accessoryRectangular,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"temp":"66°","unread":4,"nextEvent":"10:30 Product Review","status":"In Focus"}
            """
        ),
        root: glassExecutiveRectangularRoot,
        familyLayouts: [
            .accessoryRectangular: glassExecutiveRectangularRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Year",
                valueTemplate: "{{date.yearProgress}}",
                minValue: 0,
                maxValue: 1,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{date.weekdayShort}} {{date.short}} · {{temp}} · {{unread}} unread",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            ),
            .large: standByLargeRoot(badge: "{{status}}", symbol: "sparkles", accentHex: "#38BDF8", headline: "{{nextEvent}}", detail: "{{temp}} · {{unread}} unread"),
            .small: WidgetNode(
                type: .vstack,
                spacing: 6,
                alignment: .leading,
                children: [
                    glassBadge("{{status}}", systemName: "sparkles", accentHex: "#38BDF8"),
                    WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1)),
                    WidgetNode(type: .text, text: "{{temp}} · {{unread}} unread", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            ),
            .medium: WidgetNode(
                type: .hstack,
                spacing: 12,
                children: [
                    glassCard(
                        [
                            glassBadge("{{date.weekdayShort}} {{date.short}}", systemName: "calendar", accentHex: "#38BDF8"),
                            WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(36), weight: .bold, design: .rounded, accentable: true, monospacedDigit: true)),
                            WidgetNode(type: .text, text: "{{status}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold))
                        ],
                        spacing: 4,
                        frame: WidgetFrame(width: 148)
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "NEXT UP", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold, lineLimit: 2)),
                            WidgetNode(type: .spacer),
                            WidgetNode(type: .text, text: "{{temp}} · {{unread}} unread", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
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
                            glassBadge("{{status}} · {{date.weekday}}, {{date.month}} {{date.day}}", systemName: "sparkles", accentHex: "#38BDF8"),
                            WidgetNode(type: .spacer),
                            glassBadge("{{temp}} · {{unread}} unread", systemName: "envelope.badge.fill", accentHex: "#38BDF8")
                        ]
                    ),
                    WidgetNode(type: .spacer),
                    WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(104), weight: .bold, design: .rounded, accentable: true, monospacedDigit: true)),
                    glassCard(
                        [
                            WidgetNode(
                                type: .hstack,
                                children: [
                                    WidgetNode(type: .text, text: "Next: {{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, lineLimit: 1)),
                                    WidgetNode(type: .spacer),
                                    WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(width: 180)))
                                ]
                            )
                        ],
                        padding: 12,
                        cornerRadius: 14
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 20)
            )
        ]
    )

    private static var glassExecutiveRectangularRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 2,
            alignment: .leading,
            children: [
                WidgetNode(type: .text, text: "{{nextEvent}}", modifiers: WidgetNodeModifiers(font: .style("headline"), lineLimit: 1, accentable: true)),
                WidgetNode(type: .text, text: "{{temp}} · {{unread}} unread · {{status}}", modifiers: WidgetNodeModifiers(font: .style("caption"), lineLimit: 1, monospacedDigit: true))
            ]
        )
    }
}
