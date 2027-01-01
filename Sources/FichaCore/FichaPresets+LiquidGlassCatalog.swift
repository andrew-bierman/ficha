import Foundation

/// Widgetsmith & Ro-class Liquid Glass multi-family catalog expansion (54–65).
extension FichaPresets {
    // MARK: - 54. Liquid Glass Readiness & Vitals (Ro Health-class)

    public static let glassRoHealthReadiness = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111154")!,
        name: "Liquid Glass Readiness & Vitals",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#2DD4BF",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"readiness":91,"hrv":68,"sleep":"7h 48m","rhr":54,"steps":"8,420","hrvTrend":[58,61,60,64,66,65,68],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassRoReadinessMediumRoot,
        familyLayouts: [
            .small: glassRoReadinessSmallRoot,
            .medium: glassRoReadinessMediumRoot,
            .large: glassRoReadinessLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Ready",
                value: 91,
                valueTemplate: "{{readiness}}",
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
                    WidgetNode(type: .text, text: "Readiness {{readiness}}%", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "HRV {{hrv}} ms · Sleep {{sleep}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassRoReadinessSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Readiness", systemName: "heart.text.square.fill", accentHex: "#2DD4BF"),
                        WidgetNode(type: .spacer)
                    ]
                ),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(type: .gauge, label: "Score", value: 91, valueTemplate: "{{readiness}}", minValue: 0, maxValue: 100, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#2DD4BF")),
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "HRV {{hrv}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold, monospacedDigit: true)),
                                WidgetNode(type: .text, text: "{{sleep}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                            ]
                        )
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .toggle,
                    systemName: "checkmark.seal.fill",
                    label: "Check-In",
                    action: WidgetNodeAction(type: .toggleState, stateKey: "ro_daily_checkin"),
                    stateKey: "ro_daily_checkin",
                    modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassRoReadinessMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("Readiness", systemName: "waveform.path.ecg", accentHex: "#2DD4BF"),
                    WidgetNode(
                        type: .hstack,
                        spacing: 10,
                        children: [
                            WidgetNode(type: .gauge, label: "Ready", value: 91, valueTemplate: "{{readiness}}", minValue: 0, maxValue: 100, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#2DD4BF")),
                            WidgetNode(
                                type: .vstack,
                                spacing: 2,
                                alignment: .leading,
                                children: [
                                    WidgetNode(type: .text, text: "{{readiness}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, monospacedDigit: true)),
                                    WidgetNode(type: .text, text: "Optimal", modifiers: WidgetNodeModifiers(foregroundHex: "#2DD4BF", font: .style("caption2"), weight: .semibold))
                                ]
                            )
                        ]
                    )
                ],
                spacing: 8
            ),
            glassCard(
                [
                    WidgetNode(type: .text, text: "Sleep · {{sleep}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "HRV {{hrv}} ms · RHR {{rhr}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Steps {{steps}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                    WidgetNode(
                        type: .toggle,
                        systemName: "checkmark.circle.fill",
                        label: "Daily Check-In",
                        action: WidgetNodeAction(type: .toggleState, stateKey: "ro_daily_checkin"),
                        stateKey: "ro_daily_checkin",
                        modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold)
                    )
                ],
                spacing: 5
            )
        ]
    }

    private static var glassRoReadinessMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassRoReadinessMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassRoReadinessLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassRoReadinessMediumColumns),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "7-Day HRV Trend", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "{{hrv}} ms today", modifiers: WidgetNodeModifiers(foregroundHex: "#2DD4BF", font: .style("caption2"), weight: .bold, monospacedDigit: true))
                            ]
                        ),
                        WidgetNode(type: .chart, valuesKey: "hrvTrend", chartType: .area, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#2DD4BF", frame: WidgetFrame(height: 118)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 55. Liquid Glass Clock & Agenda (Widgetsmith-class)

    public static let glassWidgetsmithClockCalendar = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111155")!,
        name: "Liquid Glass Clock & Agenda",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#60A5FA",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"e1Time":"09:30","e1Title":"Design Crit","e2Time":"11:00","e2Title":"WidgetKit Sync","e3Time":"14:15","e3Title":"Ship v1.4","e4Time":"16:30","e4Title":"Gym Session","e5Time":"19:00","e5Title":"Dinner"}
            """
        ),
        root: glassClockAgendaMediumRoot,
        familyLayouts: [
            .small: glassClockAgendaSmallRoot,
            .medium: glassClockAgendaMediumRoot,
            .large: glassClockAgendaLargeRoot,
            .extraLarge: glassClockAgendaExtraLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{date.weekdayShort}} {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true)),
                    WidgetNode(type: .text, text: "{{e1Time}} {{e1Title}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{e1Time}} · {{e1Title}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            )
        ]
    )

    private static var glassClockAgendaSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("{{date.weekdayShort}} · {{date.short}}", systemName: "calendar"),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(38), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Next: {{e1Time}} {{e1Title}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), lineLimit: 1, monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static func glassAgendaRow(time: String, title: String, color: String) -> WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 6,
            children: [
                WidgetNode(type: .shape, shapeKind: .capsule, cornerRadius: 2, modifiers: WidgetNodeModifiers(foregroundHex: color, frame: WidgetFrame(width: 3, height: 16))),
                WidgetNode(type: .text, text: time, modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold, lineLimit: 1, monospacedDigit: true)),
                WidgetNode(type: .text, text: title, modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .medium, lineLimit: 1)),
                WidgetNode(type: .spacer)
            ]
        )
    }

    private static var glassClockAgendaMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("{{date.weekdayShort}}", systemName: "clock.fill", accentHex: "#60A5FA"),
                        WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(32), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{date.month}} {{date.day}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .medium))
                    ],
                    spacing: 6,
                    frame: WidgetFrame(width: 132)
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "UP NEXT", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        glassAgendaRow(time: "{{e1Time}}", title: "{{e1Title}}", color: "#60A5FA"),
                        glassAgendaRow(time: "{{e2Time}}", title: "{{e2Title}}", color: "#A855F7"),
                        glassAgendaRow(time: "{{e3Time}}", title: "{{e3Title}}", color: "#34D399")
                    ],
                    spacing: 7
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassClockAgendaLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(
                                    type: .vstack,
                                    spacing: 2,
                                    alignment: .leading,
                                    children: [
                                        WidgetNode(type: .text, text: "{{date.weekday}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                                        WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(42), weight: .bold, design: .rounded, monospacedDigit: true))
                                    ]
                                ),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#60A5FA"))
                            ]
                        )
                    ],
                    padding: 12
                ),
                glassCard(
                    [
                        glassBadge("Today's Schedule", systemName: "calendar.day.timeline.left"),
                        glassAgendaRow(time: "{{e1Time}}", title: "{{e1Title}}", color: "#60A5FA"),
                        glassAgendaRow(time: "{{e2Time}}", title: "{{e2Title}}", color: "#A855F7"),
                        glassAgendaRow(time: "{{e3Time}}", title: "{{e3Title}}", color: "#34D399"),
                        glassAgendaRow(time: "{{e4Time}}", title: "{{e4Title}}", color: "#F59E0B"),
                        glassAgendaRow(time: "{{e5Time}}", title: "{{e5Title}}", color: "#FB7185")
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassClockAgendaExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 16,
            children: [
                glassCard(
                    [
                        glassBadge("{{date.weekday}} · {{date.short}}", systemName: "clock.fill", accentHex: "#60A5FA"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(76), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .gauge, label: "Day Progress", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#60A5FA"))
                    ],
                    spacing: 12,
                    padding: 18
                ),
                glassCard(
                    [
                        glassBadge("Agenda", systemName: "calendar"),
                        glassAgendaRow(time: "{{e1Time}}", title: "{{e1Title}}", color: "#60A5FA"),
                        glassAgendaRow(time: "{{e2Time}}", title: "{{e2Title}}", color: "#A855F7"),
                        glassAgendaRow(time: "{{e3Time}}", title: "{{e3Title}}", color: "#34D399"),
                        glassAgendaRow(time: "{{e4Time}}", title: "{{e4Title}}", color: "#F59E0B"),
                        glassAgendaRow(time: "{{e5Time}}", title: "{{e5Title}}", color: "#FB7185"),
                        WidgetNode(type: .spacer)
                    ],
                    spacing: 12,
                    padding: 18
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        )
    }

    // MARK: - 56. Liquid Glass StandBy Nightstand (Lock Screen & StandBy)

    public static let glassStandByNightstand = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111156")!,
        name: "Liquid Glass StandBy Nightstand",
        family: .accessoryRectangular,
        refreshMinutes: 15,
        accentHex: "#F59E0B",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"temp":"62°","alarm":"06:45","battery":94,"condition":"Clear"}
            """
        ),
        root: glassStandByRectangularRoot,
        familyLayouts: [
            .accessoryRectangular: glassStandByRectangularRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Day",
                valueTemplate: "{{date.dayProgress}}",
                minValue: 0,
                maxValue: 1,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{date.weekdayShort}} {{date.short}} · {{temp}} · Alarm {{alarm}}",
                modifiers: WidgetNodeModifiers(accentable: true, monospacedDigit: true)
            ),
            .large: standByLargeRoot(badge: "Alarm {{alarm}}", symbol: "alarm.fill", accentHex: "#F59E0B", headline: "{{temp}} · {{condition}}", detail: "Battery {{battery}}%"),
            .small: WidgetNode(
                type: .vstack,
                spacing: 6,
                alignment: .leading,
                children: [
                    glassBadge("Alarm {{alarm}}", systemName: "alarm.fill", accentHex: "#F59E0B"),
                    WidgetNode(type: .spacer),
                    WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(40), weight: .bold, design: .rounded, accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{temp}} · {{condition}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .medium))
                ],
                modifiers: WidgetNodeModifiers(padding: 14)
            ),
            .medium: WidgetNode(
                type: .hstack,
                spacing: 12,
                children: [
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "{{date.weekday}} · {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                            WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(44), weight: .bold, design: .rounded, accentable: true, monospacedDigit: true))
                        ],
                        spacing: 4
                    ),
                    glassCard(
                        [
                            glassBadge("{{alarm}}", systemName: "alarm.fill", accentHex: "#F59E0B"),
                            WidgetNode(type: .text, text: "{{temp}} {{condition}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold)),
                            WidgetNode(type: .gauge, label: "Battery", value: 94, valueTemplate: "{{battery}}", minValue: 0, maxValue: 100, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399"))
                        ],
                        spacing: 6,
                        frame: WidgetFrame(width: 132)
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
                            glassBadge("StandBy · {{date.weekday}}, {{date.month}} {{date.day}}", systemName: "moon.stars.fill", accentHex: "#F59E0B"),
                            WidgetNode(type: .spacer),
                            glassBadge("Alarm {{alarm}}", systemName: "alarm.fill", accentHex: "#F59E0B")
                        ]
                    ),
                    WidgetNode(type: .spacer),
                    WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(112), weight: .bold, design: .rounded, accentable: true, monospacedDigit: true)),
                    WidgetNode(
                        type: .hstack,
                        spacing: 12,
                        children: [
                            glassBadge("{{temp}} · {{condition}}", systemName: "cloud.moon.fill"),
                            glassBadge("Battery {{battery}}%", systemName: "battery.100percent", accentHex: "#34D399"),
                            WidgetNode(type: .spacer)
                        ]
                    )
                ],
                modifiers: WidgetNodeModifiers(padding: 20)
            )
        ]
    )

    private static var glassStandByRectangularRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 2,
            alignment: .leading,
            children: [
                WidgetNode(type: .text, text: "{{date.time}} · {{temp}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                WidgetNode(type: .text, text: "Alarm {{alarm}} · Battery {{battery}}%", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
            ]
        )
    }

    // MARK: - 57. Liquid Glass Flight & Trip Boarding Pass

    public static let glassFlightBoardingPass = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111157")!,
        name: "Liquid Glass Flight Boarding Pass",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"origin":"SFO","destination":"NRT","flight":"JL 001","gate":"G94","seat":"4A","status":"On Time","progress":0.74,"departISO":"2026-12-31T18:30:00Z"}
            """
        ),
        root: glassFlightMediumRoot,
        familyLayouts: [
            .small: glassFlightSmallRoot,
            .medium: glassFlightMediumRoot,
            .large: glassFlightLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{origin}} → {{destination}} · {{flight}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true)),
                    WidgetNode(type: .text, text: "Gate {{gate}} · Seat {{seat}} · {{status}}", modifiers: WidgetNodeModifiers(font: .style("caption")))
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .text,
                text: "{{origin}}→{{destination}} Gate {{gate}}",
                modifiers: WidgetNodeModifiers(accentable: true)
            )
        ]
    )

    private static var glassFlightSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                glassBadge("{{flight}} · {{status}}", systemName: "airplane", accentHex: "#38BDF8"),
                WidgetNode(type: .text, text: "{{origin}} → {{destination}}", modifiers: WidgetNodeModifiers(font: .size(24), weight: .bold, design: .rounded)),
                WidgetNode(type: .text, text: "Gate {{gate}} · Seat {{seat}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .gauge, label: "Boarding", value: 0.74, valueTemplate: "{{progress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassFlightCoreRows: [WidgetNode] {
        [
            WidgetNode(
                type: .hstack,
                children: [
                    glassBadge("{{flight}} · {{status}}", systemName: "airplane.departure", accentHex: "#38BDF8"),
                    WidgetNode(type: .spacer),
                    glassBadge("Gate {{gate}}", systemName: "door.left.hand.open")
                ]
            ),
            WidgetNode(
                type: .hstack,
                spacing: 10,
                children: [
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "ROUTE", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{origin}} → {{destination}}", modifiers: WidgetNodeModifiers(font: .size(22), weight: .bold, design: .rounded)),
                            WidgetNode(type: .gauge, label: "Trip Readiness", value: 0.74, valueTemplate: "{{progress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8"))
                        ],
                        spacing: 4
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "SEAT", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{seat}}", modifiers: WidgetNodeModifiers(font: .size(22), weight: .bold, design: .rounded)),
                            WidgetNode(type: .liveDate, targetDate: "{{departISO}}", dateStyle: .relative, modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                        ],
                        spacing: 4,
                        frame: WidgetFrame(width: 110)
                    )
                ]
            )
        ]
    }

    private static var glassFlightMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: glassFlightCoreRows,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassFlightLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: glassFlightCoreRows + [
                glassCard(
                    [
                        glassBadge("Pre-Flight Checklist", systemName: "checklist"),
                        WidgetNode(type: .toggle, systemName: "doc.text.fill", label: "Passport & Boarding Pass", action: WidgetNodeAction(type: .toggleState, stateKey: "flight_passport"), stateKey: "flight_passport", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption"))),
                        WidgetNode(type: .toggle, systemName: "suitcase.rolling.fill", label: "Carry-On Packed", action: WidgetNodeAction(type: .toggleState, stateKey: "flight_bag"), stateKey: "flight_bag", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption")))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 58. Liquid Glass Medication & Hydration Protocol (Ro-class)

    public static let glassHydrationMedication = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111158")!,
        name: "Liquid Glass Dose & Hydration",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#0EA5E9",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"goal":8,"adherence":[7,8,6,8,8,7,8],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassHydrationMediumRoot,
        familyLayouts: [
            .small: glassHydrationSmallRoot,
            .medium: glassHydrationMediumRoot,
            .large: glassHydrationLargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "Cups",
                value: 5,
                valueTemplate: "{{state.glass_cups|5}}",
                minValue: 0,
                maxValue: 8,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            )
        ]
    )

    private static var glassHydrationSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("Hydration", systemName: "drop.fill", accentHex: "#0EA5E9"),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(type: .gauge, label: "Cups", value: 5, valueTemplate: "{{state.glass_cups|5}}", minValue: 0, maxValue: 8, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#0EA5E9")),
                        WidgetNode(type: .text, text: "{{state.glass_cups|5}}/{{goal}}", modifiers: WidgetNodeModifiers(font: .size(22), weight: .bold, design: .rounded, monospacedDigit: true))
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .button,
                    systemName: "plus",
                    label: "+1 Cup",
                    action: WidgetNodeAction(type: .incrementState, stateKey: "glass_cups", delta: 1),
                    modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption"), weight: .semibold)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassHydrationMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("Hydration", systemName: "drop.fill", accentHex: "#0EA5E9"),
                    WidgetNode(type: .text, text: "{{state.glass_cups|5}} / {{goal}} cups", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .bold, design: .rounded, monospacedDigit: true)),
                    WidgetNode(
                        type: .hstack,
                        spacing: 6,
                        children: [
                            WidgetNode(type: .button, systemName: "minus", label: "", action: WidgetNodeAction(type: .incrementState, stateKey: "glass_cups", delta: -1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10)),
                            WidgetNode(type: .button, systemName: "plus", label: "Cup", action: WidgetNodeAction(type: .incrementState, stateKey: "glass_cups", delta: 1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold))
                        ]
                    )
                ],
                spacing: 6
            ),
            glassCard(
                [
                    glassBadge("Daily Doses", systemName: "pills.fill", accentHex: "#FB7185"),
                    WidgetNode(type: .toggle, systemName: "sunrise.fill", label: "AM Dose", action: WidgetNodeAction(type: .toggleState, stateKey: "dose_am"), stateKey: "dose_am", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"))),
                    WidgetNode(type: .toggle, systemName: "moon.stars.fill", label: "PM Dose", action: WidgetNodeAction(type: .toggleState, stateKey: "dose_pm"), stateKey: "dose_pm", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                ],
                spacing: 6
            )
        ]
    }

    private static var glassHydrationMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassHydrationMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassHydrationLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassHydrationMediumColumns),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "7-Day Hydration Adherence", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "adherence", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#0EA5E9", frame: WidgetFrame(height: 118)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 59. Liquid Glass Market & Portfolio Pulse

    public static let glassMarketPortfolioPulse = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111159")!,
        name: "Liquid Glass Market Pulse",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#34D399",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"symbol":"NVDA","price":"$148.20","change":"+2.4%","portfolio":"$124,850","dayPL":"+$1,940","trend":[138,140,139,143,145,146,148.2],"a1Sym":"AAPL","a1Val":"$234.10","a1Chg":"+1.1%","a2Sym":"MSFT","a2Val":"$448.60","a2Chg":"+0.8%","a3Sym":"BTC","a3Val":"$96.4k","a3Chg":"+3.2%","a4Sym":"ETH","a4Val":"$3,620","a4Chg":"+1.9%"}
            """
        ),
        root: glassMarketMediumRoot,
        familyLayouts: [
            .small: glassMarketSmallRoot,
            .medium: glassMarketMediumRoot,
            .large: glassMarketLargeRoot,
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "{{symbol}} {{price}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "{{change}} · Portfolio {{dayPL}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassMarketSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{symbol}}", systemName: "chart.line.uptrend.xyaxis", accentHex: "#34D399"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{change}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .bold, monospacedDigit: true))
                    ]
                ),
                WidgetNode(type: .text, text: "{{price}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .sparkline, valuesKey: "trend", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 36)))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static func glassTickerRow(symbol: String, value: String, change: String) -> WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 6,
            children: [
                WidgetNode(type: .text, text: symbol, modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .bold)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: value, modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .medium, monospacedDigit: true)),
                WidgetNode(type: .text, text: change, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .bold, monospacedDigit: true))
            ]
        )
    }

    private static var glassMarketMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: [
                glassCard(
                    [
                        glassBadge("Portfolio", systemName: "chart.xyaxis.line", accentHex: "#34D399"),
                        WidgetNode(type: .text, text: "{{portfolio}}", modifiers: WidgetNodeModifiers(font: .size(22), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .text, text: "{{dayPL}} today", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption"), weight: .semibold, monospacedDigit: true)),
                        WidgetNode(type: .sparkline, valuesKey: "trend", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 24)))
                    ],
                    spacing: 4
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "WATCHLIST", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        glassTickerRow(symbol: "{{a1Sym}}", value: "{{a1Val}}", change: "{{a1Chg}}"),
                        glassTickerRow(symbol: "{{a2Sym}}", value: "{{a2Val}}", change: "{{a2Chg}}"),
                        glassTickerRow(symbol: "{{a3Sym}}", value: "{{a3Val}}", change: "{{a3Chg}}")
                    ],
                    spacing: 8
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassMarketLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                glassBadge("Portfolio Pulse", systemName: "chart.line.uptrend.xyaxis", accentHex: "#34D399"),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "{{dayPL}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("subheadline"), weight: .bold, monospacedDigit: true))
                            ]
                        ),
                        WidgetNode(type: .text, text: "{{portfolio}}", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, monospacedDigit: true)),
                        WidgetNode(type: .chart, valuesKey: "trend", chartType: .area, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 82)))
                    ],
                    spacing: 6,
                    padding: 12
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassCard([glassTickerRow(symbol: "{{a1Sym}}", value: "{{a1Val}}", change: "{{a1Chg}}")], padding: 10, cornerRadius: 12),
                        glassCard([glassTickerRow(symbol: "{{a2Sym}}", value: "{{a2Val}}", change: "{{a2Chg}}")], padding: 10, cornerRadius: 12),
                        glassCard([glassTickerRow(symbol: "{{a3Sym}}", value: "{{a3Val}}", change: "{{a3Chg}}")], padding: 10, cornerRadius: 12),
                        glassCard([glassTickerRow(symbol: "{{a4Sym}}", value: "{{a4Val}}", change: "{{a4Chg}}")], padding: 10, cornerRadius: 12)
                    ],
                    columns: 2
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 60. Liquid Glass Air Quality & UV Dial

    public static let glassAirQualityUVIndex = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111160")!,
        name: "Liquid Glass Air Quality & UV",
        family: .small,
        refreshMinutes: 30,
        accentHex: "#34D399",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"aqi":28,"category":"Good","uv":4,"pm25":"6.2 µg","humidity":"44%","hourlyAqi":[24,26,28,31,29,27,25],"hours":["9a","11a","1p","3p","5p","7p","9p"]}
            """
        ),
        root: glassAQISmallRoot,
        familyLayouts: [
            .small: glassAQISmallRoot,
            .medium: glassAQIMediumRoot,
            .large: glassAQILargeRoot,
            .accessoryCircular: WidgetNode(
                type: .gauge,
                label: "AQI",
                value: 28,
                valueTemplate: "{{aqi}}",
                minValue: 0,
                maxValue: 300,
                gaugeStyle: .circularCapacity,
                modifiers: WidgetNodeModifiers(accentable: true)
            ),
            .accessoryRectangular: WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .leading,
                children: [
                    WidgetNode(type: .text, text: "AQI {{aqi}} · {{category}}", modifiers: WidgetNodeModifiers(font: .style("headline"), accentable: true, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "UV {{uv}} · PM2.5 {{pm25}}", modifiers: WidgetNodeModifiers(font: .style("caption"), monospacedDigit: true))
                ]
            )
        ]
    )

    private static var glassAQISmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("AQI · {{category}}", systemName: "aqi.low", accentHex: "#34D399"),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(type: .gauge, label: "AQI", value: 28, valueTemplate: "{{aqi}}", minValue: 0, maxValue: 300, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "{{aqi}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, monospacedDigit: true)),
                                WidgetNode(type: .text, text: "UV {{uv}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, monospacedDigit: true))
                            ]
                        )
                    ]
                ),
                WidgetNode(type: .text, text: "PM2.5 {{pm25}} · {{humidity}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassAQIMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("Air Quality", systemName: "aqi.low", accentHex: "#34D399"),
                    WidgetNode(
                        type: .hstack,
                        spacing: 10,
                        children: [
                            WidgetNode(type: .gauge, label: "AQI", value: 28, valueTemplate: "{{aqi}}", minValue: 0, maxValue: 300, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                            WidgetNode(
                                type: .vstack,
                                spacing: 2,
                                alignment: .leading,
                                children: [
                                    WidgetNode(type: .text, text: "{{aqi}}", modifiers: WidgetNodeModifiers(font: .size(26), weight: .bold, design: .rounded, monospacedDigit: true)),
                                    WidgetNode(type: .text, text: "{{category}}", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .style("caption2"), weight: .bold))
                                ]
                            )
                        ]
                    ),
                    WidgetNode(type: .text, text: "PM2.5 {{pm25}} · UV {{uv}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                ],
                spacing: 6
            ),
            glassCard(
                [
                    WidgetNode(type: .text, text: "Hourly AQI", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold)),
                    WidgetNode(type: .chart, valuesKey: "hourlyAqi", chartType: .bar, labelsKey: "hours", modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 80)))
                ],
                spacing: 6
            )
        ]
    }

    private static var glassAQIMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassAQIMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassAQILargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassAQIMediumColumns),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                glassBadge("Outdoor Index", systemName: "leaf.fill", accentHex: "#34D399"),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "Humidity {{humidity}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                            ]
                        ),
                        WidgetNode(type: .gauge, label: "UV Exposure {{uv}} / 11", value: 4, valueTemplate: "{{uv}}", minValue: 0, maxValue: 11, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B")),
                        WidgetNode(type: .chart, valuesKey: "hourlyAqi", chartType: .line, labelsKey: "hours", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", frame: WidgetFrame(height: 82)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 61. Liquid Glass CI/CD Deploy & Uptime Ops

    public static let glassDeployPipelineOps = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111161")!,
        name: "Liquid Glass Deploy Ops",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#22C55E",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"service":"Edge API","uptime":"99.98%","p95":"21 ms","errors":"0.01%","release":"v2.14.0","latency":[24,22,20,23,19,21,21],"deploys":[4,6,3,8,5,7,6],"days":["M","T","W","T","F","S","S"]}
            """
        ),
        root: glassDeployMediumRoot,
        familyLayouts: [
            .small: glassDeploySmallRoot,
            .medium: glassDeployMediumRoot,
            .large: glassDeployLargeRoot,
            .extraLarge: glassDeployExtraLargeRoot
        ]
    )

    private static var glassDeploySmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{release}}", systemName: "checkmark.seal.fill", accentHex: "#22C55E"),
                        WidgetNode(type: .spacer),
                        glassIconRefreshButton(cornerRadius: 8)
                    ]
                ),
                WidgetNode(type: .text, text: "{{uptime}}", modifiers: WidgetNodeModifiers(font: .size(28), weight: .bold, design: .rounded, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{service}} · P95 {{p95}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true)),
                WidgetNode(type: .sparkline, valuesKey: "latency", modifiers: WidgetNodeModifiers(foregroundHex: "#22C55E", frame: WidgetFrame(height: 24)))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDeployMediumRows: [WidgetNode] {
        [
            WidgetNode(
                type: .hstack,
                children: [
                    glassBadge("{{service}} · {{release}}", systemName: "shippingbox.fill", accentHex: "#22C55E"),
                    WidgetNode(type: .spacer),
                    WidgetNode(type: .button, systemName: "arrow.clockwise", label: "Sync", action: WidgetNodeAction(type: .refresh), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold))
                ]
            ),
            WidgetNode(
                type: .hstack,
                spacing: 10,
                children: [
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "UPTIME", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{uptime}}", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true)),
                            WidgetNode(type: .text, text: "Err {{errors}}", modifiers: WidgetNodeModifiers(foregroundHex: "#22C55E", font: .style("caption2"), weight: .semibold, monospacedDigit: true))
                        ],
                        spacing: 4,
                        cornerRadius: 14
                    ),
                    glassCard(
                        [
                            WidgetNode(type: .text, text: "P95 LATENCY", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                            WidgetNode(type: .text, text: "{{p95}}", modifiers: WidgetNodeModifiers(font: .style("title2"), weight: .bold, design: .rounded, monospacedDigit: true)),
                            WidgetNode(type: .sparkline, valuesKey: "latency", modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 20)))
                        ],
                        spacing: 4,
                        cornerRadius: 14
                    )
                ]
            )
        ]
    }

    private static var glassDeployMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: glassDeployMediumRows,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDeployLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: glassDeployMediumRows + [
                glassCard(
                    [
                        WidgetNode(type: .text, text: "Daily Deploys (7d)", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                        WidgetNode(type: .chart, valuesKey: "deploys", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#22C55E", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassDeployExtraLargeRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 14,
            children: [
                WidgetNode(
                    type: .vstack,
                    spacing: 12,
                    alignment: .leading,
                    children: glassDeployMediumRows + [
                        glassCard(
                            [
                                WidgetNode(type: .text, text: "P95 Latency Curve", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                                WidgetNode(type: .chart, valuesKey: "latency", chartType: .line, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", frame: WidgetFrame(height: 112)))
                            ],
                            spacing: 6,
                            padding: 12
                        )
                    ],
                    modifiers: WidgetNodeModifiers(frame: WidgetFrame(maxWidth: "infinity"))
                ),
                glassCard(
                    [
                        glassBadge("Weekly Deploy Velocity", systemName: "bolt.horizontal.circle.fill", accentHex: "#22C55E"),
                        WidgetNode(type: .chart, valuesKey: "deploys", chartType: .bar, labelsKey: "days", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#22C55E", frame: WidgetFrame(height: 220)))
                    ],
                    spacing: 10,
                    padding: 14
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        )
    }

    // MARK: - 62. Liquid Glass Command Launcher Dock (Widgetsmith-class)

    public static let glassCommandLauncher = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111162")!,
        name: "Liquid Glass Command Dock",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#818CF8",
        background: .liquidGlass,
        dataSource: nil,
        root: glassLauncherMediumRoot,
        familyLayouts: [
            .small: glassLauncherSmallRoot,
            .medium: glassLauncherMediumRoot,
            .large: glassLauncherLargeRoot
        ]
    )

    private static func glassLaunchTile(symbol: String, title: String, accentHex: String, url: String) -> WidgetNode {
        glassCard(
            [
                WidgetNode(type: .symbol, systemName: symbol, modifiers: WidgetNodeModifiers(foregroundHex: accentHex, font: .size(18), weight: .semibold)),
                WidgetNode(type: .text, text: title, modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1))
            ],
            spacing: 4,
            alignment: .center,
            padding: 8,
            cornerRadius: 14,
            url: url
        )
    }

    private static var glassLauncherSmallRoot: WidgetNode {
        WidgetNode(
            type: .grid,
            spacing: 8,
            children: [
                glassLaunchTile(symbol: "note.text", title: "Notes", accentHex: "#FACC15", url: "ficha://open/notes"),
                glassLaunchTile(symbol: "calendar", title: "Calendar", accentHex: "#FB7185", url: "ficha://open/calendar"),
                glassLaunchTile(symbol: "envelope.fill", title: "Mail", accentHex: "#38BDF8", url: "ficha://open/mail"),
                glassLaunchTile(symbol: "timer", title: "Focus", accentHex: "#A855F7", url: "ficha://open/focus")
            ],
            columns: 2,
            modifiers: WidgetNodeModifiers(padding: 12)
        )
    }

    private static var glassLauncherMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Quick Launch", systemName: "square.grid.2x2.fill", accentHex: "#818CF8"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "bolt.fill", label: "Capture ({{state.quick_captures|0}})", action: WidgetNodeAction(type: .incrementState, stateKey: "quick_captures", delta: 1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold))
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        glassLaunchTile(symbol: "note.text", title: "Notes", accentHex: "#FACC15", url: "ficha://open/notes"),
                        glassLaunchTile(symbol: "calendar", title: "Agenda", accentHex: "#FB7185", url: "ficha://open/calendar"),
                        glassLaunchTile(symbol: "terminal.fill", title: "Shell", accentHex: "#34D399", url: "ficha://open/terminal"),
                        glassLaunchTile(symbol: "sparkles", title: "Studio", accentHex: "#818CF8", url: "ficha://open/studio")
                    ],
                    columns: 4
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassLauncherLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Command Deck", systemName: "command", accentHex: "#818CF8"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .button, systemName: "plus", label: "Capture ({{state.quick_captures|0}})", action: WidgetNodeAction(type: .incrementState, stateKey: "quick_captures", delta: 1), modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"), weight: .semibold))
                    ]
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 10,
                    children: [
                        glassLaunchTile(symbol: "note.text", title: "Daily Note", accentHex: "#FACC15", url: "ficha://open/notes"),
                        glassLaunchTile(symbol: "calendar", title: "Today's Agenda", accentHex: "#FB7185", url: "ficha://open/calendar"),
                        glassLaunchTile(symbol: "terminal.fill", title: "Terminal", accentHex: "#34D399", url: "ficha://open/terminal"),
                        glassLaunchTile(symbol: "envelope.fill", title: "Inbox", accentHex: "#38BDF8", url: "ficha://open/mail"),
                        glassLaunchTile(symbol: "timer", title: "Deep Focus", accentHex: "#A855F7", url: "ficha://open/focus"),
                        glassLaunchTile(symbol: "sparkles", title: "Ficha Builder", accentHex: "#818CF8", url: "ficha://open/studio")
                    ],
                    columns: 2
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 63. Liquid Glass Editorial Quote & Reflection

    public static let glassEditorialQuotePhoto = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111163")!,
        name: "Liquid Glass Editorial Quote",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#F472B6",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "entries": [
                {"quote":"Simplicity is about subtracting the obvious and adding the meaningful.","author":"John Maeda","topic":"Design","prompt":"What can you remove today?"},
                {"quote":"Good design is as little design as possible.","author":"Dieter Rams","topic":"Craft","prompt":"Keep only what serves the user."},
                {"quote":"Details are not the details. They make the design.","author":"Charles Eames","topic":"Detail","prompt":"Polish one edge interaction."}
              ]
            }
            """
        ),
        root: glassQuoteSmallRoot,
        familyLayouts: [
            .small: glassQuoteSmallRoot,
            .medium: glassQuoteMediumRoot,
            .large: glassQuoteLargeRoot
        ],
        entriesPath: "entries"
    )

    private static var glassQuoteSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("{{topic}}", systemName: "text.quote", accentHex: "#F472B6"),
                WidgetNode(type: .text, text: "“{{quote}}”", modifiers: WidgetNodeModifiers(font: .size(14), weight: .medium, design: .serif, lineLimit: 4)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "— {{author}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold, lineLimit: 1))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassQuoteMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{topic}} · {{date.short}}", systemName: "text.quote", accentHex: "#F472B6"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .toggle, systemName: "bookmark.fill", label: "Save", action: WidgetNodeAction(type: .toggleState, stateKey: "quote_saved"), stateKey: "quote_saved", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                    ]
                ),
                WidgetNode(type: .text, text: "“{{quote}}”", modifiers: WidgetNodeModifiers(font: .size(17), weight: .medium, design: .serif, lineLimit: 3)),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "— {{author}}", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassQuoteLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                glassBadge("{{topic}} · Daily Digest", systemName: "text.quote", accentHex: "#F472B6"),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .toggle, systemName: "bookmark.fill", label: "Saved", action: WidgetNodeAction(type: .toggleState, stateKey: "quote_saved"), stateKey: "quote_saved", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                            ]
                        ),
                        WidgetNode(type: .text, text: "“{{quote}}”", modifiers: WidgetNodeModifiers(font: .size(22), weight: .medium, design: .serif, lineLimit: 5)),
                        WidgetNode(type: .text, text: "— {{author}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .semibold))
                    ],
                    spacing: 10,
                    padding: 14
                ),
                glassCard(
                    [
                        WidgetNode(type: .text, text: "REFLECTION PROMPT", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold)),
                        WidgetNode(type: .text, text: "{{prompt}}", modifiers: WidgetNodeModifiers(font: .style("callout"), design: .serif)),
                        WidgetNode(type: .gauge, label: "Day Progress", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#F472B6"))
                    ],
                    spacing: 6,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 64. Liquid Glass Day / Month / Year Horizon Rings

    public static let glassYearHorizonRings = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111164")!,
        name: "Liquid Glass Horizon Rings",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#38BDF8",
        background: .liquidGlass,
        dataSource: nil,
        root: glassHorizonMediumRoot,
        familyLayouts: [
            .small: glassHorizonSmallRoot,
            .medium: glassHorizonMediumRoot,
            .large: glassHorizonLargeRoot
        ]
    )

    private static var glassHorizonSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                glassBadge("{{date.year}} Horizon", systemName: "circle.dotted.and.circle", accentHex: "#38BDF8"),
                WidgetNode(
                    type: .hstack,
                    spacing: 10,
                    children: [
                        WidgetNode(type: .gauge, label: "Year", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(type: .text, text: "{{date.month}}", modifiers: WidgetNodeModifiers(font: .style("subheadline"), weight: .bold)),
                                WidgetNode(type: .text, text: "{{date.weekdayShort}} {{date.day}}", modifiers: WidgetNodeModifiers(font: .style("caption2")))
                            ]
                        )
                    ]
                ),
                WidgetNode(type: .gauge, label: "Today", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7"))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassHorizonRingRow: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 10,
            children: [
                glassCard(
                    [
                        WidgetNode(type: .gauge, label: "Day", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                        WidgetNode(type: .text, text: "Day", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold))
                    ],
                    spacing: 6,
                    alignment: .center,
                    cornerRadius: 14
                ),
                glassCard(
                    [
                        WidgetNode(type: .gauge, label: "Month", valueTemplate: "{{date.monthProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7")),
                        WidgetNode(type: .text, text: "{{date.month}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold, lineLimit: 1))
                    ],
                    spacing: 6,
                    alignment: .center,
                    cornerRadius: 14
                ),
                glassCard(
                    [
                        WidgetNode(type: .gauge, label: "Year", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .circularCapacity, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399")),
                        WidgetNode(type: .text, text: "{{date.year}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .bold, monospacedDigit: true))
                    ],
                    spacing: 6,
                    alignment: .center,
                    cornerRadius: 14
                )
            ]
        )
    }

    private static var glassHorizonMediumRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("Time Horizon", systemName: "circle.dotted.and.circle", accentHex: "#38BDF8"),
                        WidgetNode(type: .spacer),
                        WidgetNode(type: .text, text: "{{date.weekdayShort}} {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), weight: .semibold))
                    ]
                ),
                glassHorizonRingRow
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassHorizonLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                glassBadge("{{date.year}} Time Horizon", systemName: "circle.dotted.and.circle", accentHex: "#38BDF8"),
                glassHorizonRingRow,
                glassCard(
                    [
                        WidgetNode(type: .gauge, label: "Day Elapsed", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8")),
                        WidgetNode(type: .gauge, label: "Month Elapsed", valueTemplate: "{{date.monthProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#A855F7")),
                        WidgetNode(type: .gauge, label: "Year Elapsed", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: "#34D399"))
                    ],
                    spacing: 10,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    // MARK: - 65. Liquid Glass Smart Home Climate & Scenes

    public static let glassSmartHomeControl = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111165")!,
        name: "Liquid Glass Home & Climate",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F59E0B",
        background: .liquidGlass,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {"indoor":"70°","mode":"Eco","energyKwh":"14.2 kWh","usage":[1.8,2.1,2.6,1.9,2.4,1.7,1.7],"hours":["6a","9a","12p","3p","6p","9p","12a"]}
            """
        ),
        root: glassSmartHomeMediumRoot,
        familyLayouts: [
            .small: glassSmartHomeSmallRoot,
            .medium: glassSmartHomeMediumRoot,
            .large: glassSmartHomeLargeRoot
        ]
    )

    private static var glassSmartHomeSmallRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        glassBadge("{{indoor}} · {{mode}}", systemName: "house.fill", accentHex: "#F59E0B"),
                        WidgetNode(type: .spacer)
                    ]
                ),
                WidgetNode(type: .toggle, systemName: "lightbulb.fill", label: "Studio Lights", action: WidgetNodeAction(type: .toggleState, stateKey: "glass_lights"), stateKey: "glass_lights", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"))),
                WidgetNode(type: .toggle, systemName: "moon.fill", label: "Night Scene", action: WidgetNodeAction(type: .toggleState, stateKey: "glass_night_scene"), stateKey: "glass_night_scene", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSmartHomeMediumColumns: [WidgetNode] {
        [
            glassCard(
                [
                    glassBadge("Climate · {{mode}}", systemName: "thermometer.medium", accentHex: "#F59E0B"),
                    WidgetNode(type: .text, text: "{{indoor}}", modifiers: WidgetNodeModifiers(font: .size(34), weight: .bold, design: .rounded, monospacedDigit: true)),
                    WidgetNode(type: .text, text: "Today {{energyKwh}}", modifiers: WidgetNodeModifiers(font: .style("caption2"), monospacedDigit: true))
                ],
                spacing: 4,
                frame: WidgetFrame(width: 132)
            ),
            glassCard(
                [
                    WidgetNode(type: .toggle, systemName: "lightbulb.fill", label: "Living Room", action: WidgetNodeAction(type: .toggleState, stateKey: "glass_lights"), stateKey: "glass_lights", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"))),
                    WidgetNode(type: .toggle, systemName: "lamp.desk.fill", label: "Desk Lamp", action: WidgetNodeAction(type: .toggleState, stateKey: "glass_desk_lamp"), stateKey: "glass_desk_lamp", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2"))),
                    WidgetNode(type: .toggle, systemName: "moon.stars.fill", label: "Night Mode", action: WidgetNodeAction(type: .toggleState, stateKey: "glass_night_scene"), stateKey: "glass_night_scene", modifiers: WidgetNodeModifiers(padding: 6, surface: .liquidGlass, cornerRadius: 10, font: .style("caption2")))
                ],
                spacing: 6
            )
        ]
    }

    private static var glassSmartHomeMediumRoot: WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: 12,
            children: glassSmartHomeMediumColumns,
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }

    private static var glassSmartHomeLargeRoot: WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(type: .hstack, spacing: 12, children: glassSmartHomeMediumColumns),
                glassCard(
                    [
                        WidgetNode(
                            type: .hstack,
                            children: [
                                WidgetNode(type: .text, text: "Hourly Energy Draw", modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold)),
                                WidgetNode(type: .spacer),
                                WidgetNode(type: .text, text: "{{energyKwh}}", modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", font: .style("caption2"), weight: .bold, monospacedDigit: true))
                            ]
                        ),
                        WidgetNode(type: .chart, valuesKey: "usage", chartType: .bar, labelsKey: "hours", showAxes: true, modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B", frame: WidgetFrame(height: 112)))
                    ],
                    spacing: 8,
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    }
}
