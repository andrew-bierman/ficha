import Foundation

/// Expanded Ro/Widgetsmith/Widgy-inspired presets (34–50).
extension FichaPresets {
    // MARK: - Expanded Catalog (Ro Widgets, Widgetsmith & Widgy Inspired)

    /// 34. Calendar & Agenda Today (Medium + Large)
    public static let calendarAgendaToday = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111134")!,
        name: "Calendar & Agenda Today",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F43F5E",
        background: .gradient("#18181B", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "event1Time": "09:30",
              "event1Title": "Design Critique",
              "event2Time": "11:00",
              "event2Title": "iOS Sync",
              "event3Time": "14:30",
              "event3Title": "Ship Review",
              "event4Time": "16:00",
              "event4Title": "1:1 with Sam",
              "event5Time": "18:30",
              "event5Title": "Run Club"
            }
            """
        ),
        root: hstackNode(
            [
                vstackNode(
                    [
                        textNode("{{date.weekdayShort}}", size: 11, weight: .bold, color: "#FB7185"),
                        textNode("{{date.day}}", size: 42, weight: .black, color: "#FAFAFA", design: .rounded, lineLimit: 1, monospacedDigit: true),
                        textNode("{{date.month}}", size: 11, weight: .semibold, color: "#A1A1AA", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        badgeNode("3 events", systemName: "calendar", color: "#FFE4E6", background: "#881337", size: 9, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 2,
                    alignment: .leading,
                    frame: WidgetFrame(width: 96)
                ),
                WidgetNode(type: .divider),
                vstackNode(
                    [
                        agendaRow(time: "{{event1Time}}", title: "{{event1Title}}", color: "#FB7185"),
                        agendaRow(time: "{{event2Time}}", title: "{{event2Title}}", color: "#38BDF8"),
                        agendaRow(time: "{{event3Time}}", title: "{{event3Title}}", color: "#34D399")
                    ],
                    spacing: 8,
                    alignment: .leading
                )
            ],
            spacing: 12,
            alignment: .center,
            padding: 14
        ),
        familyLayouts: [
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            vstackNode(
                                [
                                    textNode("{{date.weekday}}", size: 12, weight: .bold, color: "#FB7185"),
                                    textNode("{{date.month}} {{date.day}}", size: 26, weight: .black, color: "#FAFAFA", design: .rounded, lineLimit: 1)
                                ],
                                spacing: 1,
                                alignment: .leading
                            ),
                            WidgetNode(type: .spacer),
                            badgeNode("5 today", systemName: "calendar", color: "#FFE4E6", background: "#881337", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 8
                    ),
                    WidgetNode(type: .divider),
                    vstackNode(
                        [
                            agendaRow(time: "{{event1Time}}", title: "{{event1Title}}", color: "#FB7185"),
                            agendaRow(time: "{{event2Time}}", title: "{{event2Title}}", color: "#38BDF8"),
                            agendaRow(time: "{{event3Time}}", title: "{{event3Title}}", color: "#34D399"),
                            agendaRow(time: "{{event4Time}}", title: "{{event4Title}}", color: "#FBBF24"),
                            agendaRow(time: "{{event5Time}}", title: "{{event5Title}}", color: "#A78BFA")
                        ],
                        spacing: 10,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    hstackNode(
                        [
                            symbolNode("calendar.badge.clock", size: 11, color: "#FB7185"),
                            textNode("Tap to open Calendar", size: 11, weight: .medium, color: "#A1A1AA")
                        ],
                        spacing: 5
                    )
                ],
                spacing: 12,
                alignment: .leading,
                padding: 18
            )
        ],
        widgetURL: "calshow://"
    )

    /// 35. Minimalist Swiss Clock (Small + ExtraLarge)
    public static let minimalistSwissClock = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111135")!,
        name: "Minimalist Swiss Clock",
        family: .small,
        refreshMinutes: 15,
        accentHex: "#EF4444",
        background: .solid("#F8FAFC"),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        shapeNode(kind: .circle, color: "#EF4444", width: 8, height: 8),
                        textNode("{{date.weekdayShort}}", size: 11, weight: .bold, color: "#0F172A", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        textNode("{{date.short}}", size: 11, weight: .semibold, color: "#64748B", lineLimit: 1)
                    ],
                    spacing: 6
                ),
                WidgetNode(type: .spacer),
                textNode("{{date.time}}", size: 42, weight: .black, color: "#0F172A", lineLimit: 1, monospacedDigit: true),
                WidgetNode(type: .spacer),
                hstackNode(
                    [
                        textNode("{{date.year}}", size: 10, weight: .bold, color: "#94A3B8", monospacedDigit: true),
                        WidgetNode(type: .spacer),
                        textNode("LOCAL", size: 10, weight: .black, color: "#EF4444")
                    ],
                    spacing: 4
                )
            ],
            spacing: 4,
            alignment: .leading,
            padding: 14
        ),
        familyLayouts: [
            .extraLarge: hstackNode(
                [
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    shapeNode(kind: .circle, color: "#EF4444", width: 12, height: 12),
                                    textNode("STUDIO CLOCK", size: 13, weight: .black, color: "#475569")
                                ],
                                spacing: 8
                            ),
                            WidgetNode(type: .spacer),
                            textNode("{{date.time}}", size: 112, weight: .black, color: "#0F172A", lineLimit: 1, monospacedDigit: true),
                            WidgetNode(type: .spacer),
                            textNode("{{date.weekday}}, {{date.month}} {{date.day}}, {{date.year}}", size: 18, weight: .semibold, color: "#475569", lineLimit: 1)
                        ],
                        spacing: 8,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    vstackNode(
                        [
                            textNode("DAY PROGRESS", size: 11, weight: .black, color: "#64748B"),
                            gaugeNode(label: "Day", valueTemplate: "{{date.dayProgress}}", style: .circularCapacity, color: "#EF4444", frame: WidgetFrame(width: 72, height: 72)),
                            WidgetNode(type: .spacer),
                            gaugeNode(label: "Month", valueTemplate: "{{date.monthProgress}}", style: .linear, color: "#0F172A", frame: WidgetFrame(maxWidth: "infinity")),
                            gaugeNode(label: "Year", valueTemplate: "{{date.yearProgress}}", style: .linear, color: "#EF4444", frame: WidgetFrame(maxWidth: "infinity"))
                        ],
                        spacing: 10,
                        alignment: .leading,
                        padding: 16,
                        background: "#E2E8F0",
                        cornerRadius: 16,
                        frame: WidgetFrame(width: 210)
                    )
                ],
                spacing: 20,
                alignment: .center,
                padding: 24
            )
        ]
    )

    /// 36. Daylight & Life Progress Rings (Small + Medium)
    public static let daylightLifeProgress = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111136")!,
        name: "Daylight & Life Progress Rings",
        family: .small,
        refreshMinutes: 30,
        accentHex: "#38BDF8",
        background: .gradient("#0F172A", "#1E1B4B", direction: .topLeadingToBottomTrailing),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("circle.dotted.and.circle", size: 13, color: "#38BDF8"),
                        textNode("TIME RINGS", size: 10, weight: .black, color: "#CBD5E1"),
                        WidgetNode(type: .spacer),
                        textNode("{{date.year}}", size: 10, weight: .bold, color: "#94A3B8", monospacedDigit: true)
                    ],
                    spacing: 5
                ),
                WidgetNode(type: .spacer),
                hstackNode(
                    [
                        vstackNode(
                            [
                                gaugeNode(label: "Day", valueTemplate: "{{date.dayProgress}}", style: .circularCapacity, color: "#38BDF8", frame: WidgetFrame(width: 48, height: 48)),
                                textNode("DAY", size: 9, weight: .bold, color: "#7DD3FC")
                            ],
                            spacing: 4,
                            alignment: .center
                        ),
                        WidgetNode(type: .spacer),
                        vstackNode(
                            [
                                gaugeNode(label: "Year", valueTemplate: "{{date.yearProgress}}", style: .circularCapacity, color: "#A78BFA", frame: WidgetFrame(width: 48, height: 48)),
                                textNode("YEAR", size: 9, weight: .bold, color: "#C4B5FD")
                            ],
                            spacing: 4,
                            alignment: .center
                        )
                    ],
                    spacing: 8
                ),
                WidgetNode(type: .spacer),
                gaugeNode(label: "{{date.month}}", valueTemplate: "{{date.monthProgress}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity"))
            ],
            spacing: 3,
            alignment: .leading,
            padding: 10
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("circle.dotted.and.circle", size: 14, color: "#38BDF8"),
                            textNode("DAYLIGHT & YEAR RINGS", size: 11, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{date.short}}", color: "#E0F2FE", background: "#075985", size: 10, padding: 4, cornerRadius: 6)
                        ],
                        spacing: 6
                    ),
                    WidgetNode(type: .spacer),
                    gridNode(
                        [
                            vstackNode(
                                [
                                    gaugeNode(label: "Day", valueTemplate: "{{date.dayProgress}}", style: .circularCapacity, color: "#38BDF8", frame: WidgetFrame(width: 56, height: 56)),
                                    textNode("Today", size: 11, weight: .bold, color: "#E0F2FE")
                                ],
                                spacing: 5,
                                alignment: .center,
                                frame: WidgetFrame(maxWidth: "infinity")
                            ),
                            vstackNode(
                                [
                                    gaugeNode(label: "Month", valueTemplate: "{{date.monthProgress}}", style: .circularCapacity, color: "#34D399", frame: WidgetFrame(width: 56, height: 56)),
                                    textNode("{{date.month}}", size: 11, weight: .bold, color: "#D1FAE5", lineLimit: 1)
                                ],
                                spacing: 5,
                                alignment: .center,
                                frame: WidgetFrame(maxWidth: "infinity")
                            ),
                            vstackNode(
                                [
                                    gaugeNode(label: "Year", valueTemplate: "{{date.yearProgress}}", style: .circularCapacity, color: "#A78BFA", frame: WidgetFrame(width: 56, height: 56)),
                                    textNode("{{date.year}}", size: 11, weight: .bold, color: "#EDE9FE")
                                ],
                                spacing: 5,
                                alignment: .center,
                                frame: WidgetFrame(maxWidth: "infinity")
                            )
                        ],
                        columns: 3,
                        spacing: 10,
                        alignment: .center
                    ),
                    WidgetNode(type: .spacer)
                ],
                spacing: 8,
                alignment: .leading,
                padding: 14
            )
        ]
    )

    /// 37. Multi-Event Countdown Board (Large)
    public static let multiEventCountdowns = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111137")!,
        name: "Multi-Event Countdown Board",
        family: .large,
        refreshMinutes: 60,
        accentHex: "#F59E0B",
        background: .gradient("#18181B", "#1E1B4B", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "event1": "Spring Half Marathon",
              "date1": "May 18",
              "prog1": 0.68,
              "event2": "Kyoto Trip",
              "date2": "Jul 1",
              "prog2": 0.54,
              "event3": "Ficha 2.0 Release",
              "date3": "Dec 31",
              "prog3": 0.82
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("flag.checkered", size: 15, color: "#FBBF24"),
                        textNode("MILESTONES", size: 12, weight: .black, color: "#FDE68A"),
                        WidgetNode(type: .spacer),
                        textNode("{{date.short}}", size: 11, weight: .semibold, color: "#94A3B8")
                    ],
                    spacing: 6
                ),
                countdownMilestoneRow(
                    title: "{{event1}}",
                    days: "{{countdown.2027-05-18}}",
                    subtitle: "{{date1}}",
                    progressTemplate: "{{prog1}}",
                    color: "#34D399"
                ),
                countdownMilestoneRow(
                    title: "{{event2}}",
                    days: "{{countdown.2027-07-01}}",
                    subtitle: "{{date2}}",
                    progressTemplate: "{{prog2}}",
                    color: "#38BDF8"
                ),
                countdownMilestoneRow(
                    title: "{{event3}}",
                    days: "{{countdown.2027-12-31}}",
                    subtitle: "{{date3}}",
                    progressTemplate: "{{prog3}}",
                    color: "#F59E0B"
                )
            ],
            spacing: 10,
            alignment: .leading,
            padding: 16
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("flag.checkered", size: 12, color: "#FBBF24"),
                            textNode("NEXT UP", size: 10, weight: .black, color: "#FDE68A"),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    textNode("{{countdown.2027-05-18}}d", size: 32, weight: .black, color: "#34D399", design: .rounded, lineLimit: 1, monospacedDigit: true),
                    textNode("{{event1}}", size: 12, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                    gaugeNode(label: "{{date1}}", valueTemplate: "{{prog1}}", style: .linear, color: "#34D399")
                ],
                spacing: 6,
                alignment: .leading,
                padding: 13
            ),
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("flag.checkered", size: 13, color: "#FBBF24"),
                            textNode("MILESTONES", size: 11, weight: .black, color: "#FDE68A"),
                            WidgetNode(type: .spacer),
                            textNode("{{date.short}}", size: 10, weight: .semibold, color: "#94A3B8")
                        ],
                        spacing: 5
                    ),
                    hstackNode(
                        [
                            vstackNode([textNode("{{countdown.2027-05-18}}d", size: 22, weight: .black, color: "#34D399", design: .rounded, monospacedDigit: true), textNode("{{event1}}", size: 11, weight: .semibold, color: "#F8FAFC", lineLimit: 1)], spacing: 3, alignment: .leading, padding: 8, background: "#FFFFFF0A", cornerRadius: 10, frame: WidgetFrame(maxWidth: "infinity")),
                            vstackNode([textNode("{{countdown.2027-07-01}}d", size: 22, weight: .black, color: "#38BDF8", design: .rounded, monospacedDigit: true), textNode("{{event2}}", size: 11, weight: .semibold, color: "#F8FAFC", lineLimit: 1)], spacing: 3, alignment: .leading, padding: 8, background: "#FFFFFF0A", cornerRadius: 10, frame: WidgetFrame(maxWidth: "infinity")),
                            vstackNode([textNode("{{countdown.2027-12-31}}d", size: 22, weight: .black, color: "#F59E0B", design: .rounded, monospacedDigit: true), textNode("{{event3}}", size: 11, weight: .semibold, color: "#F8FAFC", lineLimit: 1)], spacing: 3, alignment: .leading, padding: 8, background: "#FFFFFF0A", cornerRadius: 10, frame: WidgetFrame(maxWidth: "infinity"))
                        ],
                        spacing: 8
                    )
                ],
                spacing: 8,
                alignment: .leading,
                padding: 14
            )
        ]
    )

    /// 38. Activity Rings & Steps (Small + Medium)
    public static let activityRingsSteps = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111138")!,
        name: "Activity Rings & Steps",
        family: .small,
        refreshMinutes: 15,
        accentHex: "#F43F5E",
        background: .solid("#09090B"),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "move": 0.78,
              "exercise": 0.85,
              "stand": 0.92,
              "goalSteps": 10
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("figure.walk", size: 13, color: "#34D399"),
                        textNode("ACTIVITY", size: 10, weight: .black, color: "#A1A1AA"),
                        WidgetNode(type: .spacer),
                        textNode("{{state.steps_k | 7}}k", size: 13, weight: .bold, color: "#FAFAFA", lineLimit: 1, monospacedDigit: true)
                    ],
                    spacing: 5
                ),
                WidgetNode(type: .spacer),
                hstackNode(
                    [
                        gaugeNode(label: "Move", valueTemplate: "{{move}}", style: .circularCapacity, color: "#F43F5E", frame: WidgetFrame(width: 42, height: 42)),
                        gaugeNode(label: "Ex", valueTemplate: "{{exercise}}", style: .circularCapacity, color: "#84CC16", frame: WidgetFrame(width: 42, height: 42)),
                        gaugeNode(label: "Std", valueTemplate: "{{stand}}", style: .circularCapacity, color: "#22D3EE", frame: WidgetFrame(width: 42, height: 42))
                    ],
                    spacing: 6
                ),
                WidgetNode(type: .spacer),
                buttonNode(
                    symbol: "plus",
                    label: "1k Steps",
                    action: WidgetNodeAction(type: .incrementState, stateKey: "steps_k", delta: 1),
                    color: "#FFFFFF",
                    background: "#27272A",
                    padding: 6,
                    cornerRadius: 8,
                    size: 11
                )
            ],
            spacing: 6,
            alignment: .leading,
            padding: 13
        ),
        familyLayouts: [
            .medium: hstackNode(
                [
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("figure.walk", size: 14, color: "#34D399"),
                                    textNode("DAILY ACTIVITY", size: 11, weight: .black, color: "#A1A1AA")
                                ],
                                spacing: 5
                            ),
                            WidgetNode(type: .spacer),
                            textNode("{{state.steps_k | 7}},420", size: 32, weight: .black, color: "#FAFAFA", design: .rounded, lineLimit: 1, monospacedDigit: true),
                            textNode("Goal {{goalSteps}},000 steps", size: 11, weight: .medium, color: "#A1A1AA", lineLimit: 1),
                            buttonNode(
                                symbol: "plus",
                                label: "Log 1k Steps",
                                action: WidgetNodeAction(type: .incrementState, stateKey: "steps_k", delta: 1),
                                color: "#09090B",
                                background: "#84CC16",
                                padding: 7,
                                cornerRadius: 9,
                                size: 11
                            )
                        ],
                        spacing: 6,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    gridNode(
                        [
                            vstackNode(
                                [
                                    gaugeNode(label: "Move", valueTemplate: "{{move}}", style: .circularCapacity, color: "#F43F5E", frame: WidgetFrame(width: 48, height: 48)),
                                    textNode("MOVE", size: 9, weight: .bold, color: "#FDA4AF")
                                ],
                                spacing: 3,
                                alignment: .center
                            ),
                            vstackNode(
                                [
                                    gaugeNode(label: "Ex", valueTemplate: "{{exercise}}", style: .circularCapacity, color: "#84CC16", frame: WidgetFrame(width: 48, height: 48)),
                                    textNode("EXER", size: 9, weight: .bold, color: "#BEF264")
                                ],
                                spacing: 3,
                                alignment: .center
                            ),
                            vstackNode(
                                [
                                    gaugeNode(label: "Std", valueTemplate: "{{stand}}", style: .circularCapacity, color: "#22D3EE", frame: WidgetFrame(width: 48, height: 48)),
                                    textNode("STAND", size: 9, weight: .bold, color: "#67E8F9")
                                ],
                                spacing: 3,
                                alignment: .center
                            )
                        ],
                        columns: 3,
                        spacing: 8,
                        alignment: .center
                    )
                ],
                spacing: 12,
                alignment: .center,
                padding: 14
            )
        ]
    )

    /// 39. 7-Day Habit Streak Tracker (Medium + Large)
    public static let sevenDayStreakTracker = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111139")!,
        name: "7-Day Habit Streak Tracker",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F97316",
        background: .gradient("#1C1917", "#292524", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "habit": "Read 20 Pages",
              "days": ["M", "T", "W", "T", "F", "S", "S"],
              "minutes": [22, 25, 18, 30, 24, 35, 28]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("flame.fill", size: 15, color: "#FB923C"),
                        textNode("{{habit}}", size: 14, weight: .bold, color: "#FAFAF9", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        badgeNode("{{state.read_streak | 12}}d streak", color: "#431407", background: "#FDBA74", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 6
                ),
                chartNode(
                    valuesKey: "minutes",
                    chartType: .bar,
                    labelsKey: "days",
                    showAxes: true,
                    color: "#FB923C",
                    height: 68,
                    frameMaxWidth: "infinity"
                ),
                hstackNode(
                    [
                        textNode("Minutes read this week", size: 10, weight: .medium, color: "#A8A29E"),
                        WidgetNode(type: .spacer),
                        buttonNode(
                            symbol: "checkmark",
                            label: "Check In",
                            action: WidgetNodeAction(type: .incrementState, stateKey: "read_streak", delta: 1),
                            color: "#FFFFFF",
                            background: "#EA580C",
                            padding: 5,
                            cornerRadius: 8,
                            size: 11
                        )
                    ],
                    spacing: 6
                )
            ],
            spacing: 7,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("flame.fill", size: 18, color: "#FB923C"),
                            vstackNode(
                                [
                                    textNode("{{habit}}", size: 18, weight: .bold, color: "#FAFAF9"),
                                    textNode("7-day consistency", size: 11, weight: .medium, color: "#A8A29E")
                                ],
                                spacing: 1,
                                alignment: .leading
                            ),
                            WidgetNode(type: .spacer),
                            badgeNode("{{state.read_streak | 12}}d streak", color: "#431407", background: "#FDBA74", size: 12, padding: 6, cornerRadius: 8)
                        ],
                        spacing: 8
                    ),
                    chartNode(
                        valuesKey: "minutes",
                        chartType: .bar,
                        labelsKey: "days",
                        showAxes: true,
                        color: "#FB923C",
                        height: 175,
                        frameMaxWidth: "infinity"
                    ),
                    WidgetNode(type: .spacer),
                    hstackNode(
                        [
                            textNode("Tap to extend your daily streak", size: 12, weight: .medium, color: "#D6D3D1"),
                            WidgetNode(type: .spacer),
                            buttonNode(
                                symbol: "checkmark.circle.fill",
                                label: "Complete Today",
                                action: WidgetNodeAction(type: .incrementState, stateKey: "read_streak", delta: 1),
                                color: "#FFFFFF",
                                background: "#EA580C",
                                padding: 9,
                                cornerRadius: 10,
                                size: 12
                            )
                        ],
                        spacing: 8
                    )
                ],
                spacing: 12,
                alignment: .leading,
                padding: 18
            )
        ]
    )

    /// 40. Pomodoro Focus Timer (Medium)
    public static let pomodoroFocusTimer = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111140")!,
        name: "Pomodoro Focus Timer",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#F43F5E",
        background: .gradient("#1E1B4B", "#31102F", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "target": "2027-12-31T23:59:59Z"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("timer", size: 14, color: "#FB7185"),
                        textNode("POMODORO", size: 11, weight: .black, color: "#FECDD3"),
                        WidgetNode(type: .spacer),
                        badgeNode("{{state.pomo_mode | Focus 25m}}", color: "#FFE4E6", background: "#9F1239", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 6
                ),
                hstackNode(
                    [
                        liveDateNode(target: "{{target}}", style: .timer, size: 32, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                        WidgetNode(type: .spacer),
                        textNode("{{state.pomo_rounds | 3}} rounds", size: 13, weight: .bold, color: "#FDA4AF", lineLimit: 1, monospacedDigit: true)
                    ],
                    spacing: 8
                ),
                hstackNode(
                    [
                        buttonNode(symbol: "flame.fill", label: "Focus", action: WidgetNodeAction(type: .setState, stateKey: "pomo_mode", value: "Focus 25m"), color: "#FFFFFF", background: "#E11D48", padding: 6, cornerRadius: 8, size: 11),
                        buttonNode(symbol: "cup.and.saucer.fill", label: "Break", action: WidgetNodeAction(type: .setState, stateKey: "pomo_mode", value: "Break 5m"), color: "#E2E8F0", background: "#334155", padding: 6, cornerRadius: 8, size: 11),
                        WidgetNode(type: .spacer),
                        buttonNode(symbol: "plus", label: "Round", action: WidgetNodeAction(type: .incrementState, stateKey: "pomo_rounds", delta: 1), color: "#FFE4E6", background: "#881337", padding: 6, cornerRadius: 8, size: 11),
                        buttonNode(symbol: "bell.slash.fill", label: "", action: WidgetNodeAction(type: .toggleState, stateKey: "pomo_dnd"), color: "#E2E8F0", background: "#334155", padding: 6, cornerRadius: 8, size: 11)
                    ],
                    spacing: 6
                )
            ],
            spacing: 10,
            alignment: .leading,
            padding: 13
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("timer", size: 12, color: "#FB7185"),
                            badgeNode("{{state.pomo_mode | Focus 25m}}", color: "#FFE4E6", background: "#9F1239", size: 9, padding: 3, cornerRadius: 5),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    liveDateNode(target: "{{target}}", style: .timer, size: 26, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                    hstackNode(
                        [
                            textNode("{{state.pomo_rounds | 3}} rnds", size: 11, weight: .bold, color: "#FDA4AF", monospacedDigit: true),
                            WidgetNode(type: .spacer),
                            buttonNode(symbol: "plus", label: "1", action: WidgetNodeAction(type: .incrementState, stateKey: "pomo_rounds", delta: 1), color: "#FFFFFF", background: "#E11D48", padding: 5, cornerRadius: 7, size: 10)
                        ],
                        spacing: 4
                    )
                ],
                spacing: 8,
                alignment: .leading,
                padding: 12
            ),
            .accessoryRectangular: vstackNode(
                [
                    textNode("{{state.pomo_mode | Focus 25m}} · {{state.pomo_rounds | 3}}r", size: 12, weight: .bold, lineLimit: 1, monospacedDigit: true, accentable: true),
                    liveDateNode(target: "{{target}}", style: .timer, size: 16, weight: .black, design: .rounded, lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 2,
                alignment: .leading
            ),
            .accessoryInline: hstackNode(
                [
                    symbolNode("timer", size: 11, accentable: true),
                    textNode("{{state.pomo_mode | Focus 25m}} · {{state.pomo_rounds | 3}}r", size: 12, weight: .semibold, monospacedDigit: true, accentable: true)
                ],
                spacing: 4
            )
        ]
    )

    /// 41. Workspace Quick Actions Bar (Medium)
    public static let quickNotesLinksBar = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111141")!,
        name: "Workspace Quick Actions",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#38BDF8",
        background: .gradient("#0F172A", "#1E293B", direction: .leadingToTrailing),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("bolt.horizontal.fill", size: 14, color: "#38BDF8"),
                        textNode("WORKSPACE ACTIONS", size: 11, weight: .black, color: "#CBD5E1"),
                        WidgetNode(type: .spacer),
                        textNode("{{date.weekdayShort}} · {{date.time}}", size: 11, weight: .semibold, color: "#7DD3FC", monospacedDigit: true)
                    ],
                    spacing: 6
                ),
                WidgetNode(type: .spacer),
                gridNode(
                    [
                        actionTile(symbol: "note.text", title: "New Note", color: "#FBBF24", url: "mobilenotes://"),
                        actionTile(symbol: "checklist", title: "Tasks", color: "#FB7185", url: "x-apple.reminders:"),
                        actionTile(symbol: "calendar", title: "Calendar", color: "#38BDF8", url: "calshow://"),
                        actionTile(symbol: "sparkles", title: "Ficha", color: "#A78BFA", url: "ficha://gallery")
                    ],
                    columns: 4,
                    spacing: 8,
                    alignment: .center
                ),
                WidgetNode(type: .spacer)
            ],
            spacing: 8,
            alignment: .leading,
            padding: 14
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("bolt.horizontal.fill", size: 12, color: "#38BDF8"),
                            textNode("ACTIONS", size: 10, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    gridNode(
                        [
                            actionTile(symbol: "note.text", title: "Note", color: "#FBBF24", url: "mobilenotes://", compact: true),
                            actionTile(symbol: "checklist", title: "Tasks", color: "#FB7185", url: "x-apple.reminders:", compact: true),
                            actionTile(symbol: "calendar", title: "Cal", color: "#38BDF8", url: "calshow://", compact: true),
                            actionTile(symbol: "sparkles", title: "Ficha", color: "#A78BFA", url: "ficha://gallery", compact: true)
                        ],
                        columns: 2,
                        spacing: 6
                    )
                ],
                spacing: 8,
                alignment: .leading,
                padding: 12
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("bolt.horizontal.fill", size: 16, color: "#38BDF8"),
                            textNode("WORKSPACE ACTIONS", size: 13, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer),
                            textNode("{{date.weekdayShort}} · {{date.time}}", size: 12, weight: .semibold, color: "#7DD3FC", monospacedDigit: true)
                        ],
                        spacing: 6
                    ),
                    gridNode(
                        [
                            actionTile(symbol: "note.text", title: "New Note", color: "#FBBF24", url: "mobilenotes://"),
                            actionTile(symbol: "checklist", title: "Tasks", color: "#FB7185", url: "x-apple.reminders:"),
                            actionTile(symbol: "calendar", title: "Calendar", color: "#38BDF8", url: "calshow://"),
                            actionTile(symbol: "sparkles", title: "Ficha Studio", color: "#A78BFA", url: "ficha://gallery")
                        ],
                        columns: 2,
                        spacing: 12
                    ),
                    WidgetNode(type: .spacer),
                    textNode("One-tap system & app deep links", size: 11, color: "#94A3B8")
                ],
                spacing: 12,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    /// 42. System, Battery & Storage Gauges (Small + Medium)
    public static let systemStorageBattery = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111142")!,
        name: "System, Battery & Storage",
        family: .small,
        refreshMinutes: 15,
        accentHex: "#22D3EE",
        background: .solid("#09090B"),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "host": "MacBook Pro",
              "cpu": 0.34,
              "memory": 0.68,
              "battery": 0.86,
              "storage": 0.61,
              "loadTrend": [24, 28, 35, 31, 42, 38, 34]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("cpu", size: 12, color: "#22D3EE"),
                        textNode("{{host}}", size: 11, weight: .bold, color: "#FAFAFA", lineLimit: 1),
                        WidgetNode(type: .spacer)
                    ],
                    spacing: 5
                ),
                WidgetNode(type: .spacer),
                hstackNode(
                    [
                        vstackNode(
                            [
                                gaugeNode(label: "CPU", valueTemplate: "{{cpu}}", style: .circularCapacity, color: "#22D3EE", frame: WidgetFrame(width: 44, height: 44)),
                                textNode("CPU", size: 9, weight: .bold, color: "#67E8F9")
                            ],
                            spacing: 3,
                            alignment: .center
                        ),
                        WidgetNode(type: .spacer),
                        vstackNode(
                            [
                                gaugeNode(label: "RAM", valueTemplate: "{{memory}}", style: .circularCapacity, color: "#A78BFA", frame: WidgetFrame(width: 44, height: 44)),
                                textNode("RAM", size: 9, weight: .bold, color: "#C4B5FD")
                            ],
                            spacing: 3,
                            alignment: .center
                        )
                    ],
                    spacing: 8
                ),
                WidgetNode(type: .spacer),
                gaugeNode(label: "Storage", valueTemplate: "{{storage}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity"))
            ],
            spacing: 5,
            alignment: .leading,
            padding: 13
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("desktopcomputer", size: 14, color: "#22D3EE"),
                            textNode("{{host}}", size: 13, weight: .bold, color: "#FAFAFA", lineLimit: 1),
                            WidgetNode(type: .spacer),
                            badgeNode("Healthy", color: "#052E16", background: "#34D399", size: 10, padding: 4, cornerRadius: 6)
                        ],
                        spacing: 6
                    ),
                    gridNode(
                        [
                            vstackNode([gaugeNode(label: "CPU", valueTemplate: "{{cpu}}", style: .circularCapacity, color: "#22D3EE", frame: WidgetFrame(width: 48, height: 48)), textNode("CPU", size: 9, weight: .bold, color: "#A1A1AA")], spacing: 3, alignment: .center, frame: WidgetFrame(maxWidth: "infinity")),
                            vstackNode([gaugeNode(label: "RAM", valueTemplate: "{{memory}}", style: .circularCapacity, color: "#A78BFA", frame: WidgetFrame(width: 48, height: 48)), textNode("MEM", size: 9, weight: .bold, color: "#A1A1AA")], spacing: 3, alignment: .center, frame: WidgetFrame(maxWidth: "infinity")),
                            vstackNode([gaugeNode(label: "BAT", valueTemplate: "{{battery}}", style: .circularCapacity, color: "#34D399", frame: WidgetFrame(width: 48, height: 48)), textNode("BAT", size: 9, weight: .bold, color: "#A1A1AA")], spacing: 3, alignment: .center, frame: WidgetFrame(maxWidth: "infinity")),
                            vstackNode([gaugeNode(label: "SSD", valueTemplate: "{{storage}}", style: .circularCapacity, color: "#FBBF24", frame: WidgetFrame(width: 48, height: 48)), textNode("DISK", size: 9, weight: .bold, color: "#A1A1AA")], spacing: 3, alignment: .center, frame: WidgetFrame(maxWidth: "infinity"))
                        ],
                        columns: 4,
                        spacing: 8,
                        alignment: .center
                    ),
                    sparklineNode(valuesKey: "loadTrend", color: "#22D3EE", height: 34)
                ],
                spacing: 8,
                alignment: .leading,
                padding: 13
            )
        ]
    )

    /// 43. macOS / iPadOS Control Center (ExtraLarge + Large)
    public static let macStudioControlCenter = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111143")!,
        name: "Studio Control Center",
        family: .extraLarge,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .gradient("#09090B", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "cluster": "studio-mac-01",
              "cpu": 0.28,
              "ram": 0.56,
              "disk": 0.44,
              "hours": ["08", "10", "12", "14", "16", "18", "20"],
              "netMbps": [120, 240, 195, 310, 280, 340, 265]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("server.rack", size: 16, color: "#38BDF8"),
                        textNode("{{cluster}}", size: 16, weight: .bold, color: "#F8FAFC", design: .monospaced),
                        WidgetNode(type: .spacer),
                        badgeNode("Online", systemName: "checkmark.circle.fill", color: "#052E16", background: "#34D399", size: 11, padding: 5, cornerRadius: 7),
                        buttonNode(symbol: "arrow.clockwise", label: "Sync", action: WidgetNodeAction(type: .refresh), color: "#E0F2FE", background: "#0369A1", padding: 6, cornerRadius: 8, size: 11)
                    ],
                    spacing: 8
                ),
                hstackNode(
                    [
                        vstackNode(
                            [
                                textNode("RESOURCES", size: 10, weight: .black, color: "#94A3B8"),
                                gaugeNode(label: "CPU Load", valueTemplate: "{{cpu}}", style: .linear, color: "#38BDF8", frame: WidgetFrame(maxWidth: "infinity")),
                                gaugeNode(label: "Memory", valueTemplate: "{{ram}}", style: .linear, color: "#A78BFA", frame: WidgetFrame(maxWidth: "infinity")),
                                gaugeNode(label: "NVMe Disk", valueTemplate: "{{disk}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity")),
                                WidgetNode(type: .spacer)
                            ],
                            spacing: 12,
                            alignment: .leading,
                            padding: 14,
                            background: "#FFFFFF08",
                            cornerRadius: 14,
                            frame: WidgetFrame(width: 210)
                        ),
                        vstackNode(
                            [
                                textNode("NETWORK THROUGHPUT (MBPS)", size: 10, weight: .black, color: "#94A3B8"),
                                chartNode(valuesKey: "netMbps", chartType: .area, labelsKey: "hours", showAxes: true, color: "#38BDF8", height: 220, frameMaxWidth: "infinity")
                            ],
                            spacing: 10,
                            alignment: .leading,
                            padding: 14,
                            background: "#FFFFFF08",
                            cornerRadius: 14,
                            frame: WidgetFrame(maxWidth: "infinity")
                        ),
                        vstackNode(
                            [
                                textNode("ACTIONS", size: 10, weight: .black, color: "#94A3B8"),
                                buttonTile(symbol: "hammer.fill", title: "Build", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/build", method: "POST"), symbolColor: "#FDE68A", background: "#78350F", height: 76),
                                buttonTile(symbol: "paperplane.fill", title: "Deploy", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/deploy", method: "POST"), symbolColor: "#6EE7B7", background: "#064E3B", height: 76)
                            ],
                            spacing: 10,
                            alignment: .leading,
                            frame: WidgetFrame(width: 130)
                        )
                    ],
                    spacing: 14,
                    alignment: .top
                )
            ],
            spacing: 14,
            alignment: .leading,
            padding: 18
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("server.rack", size: 13, color: "#38BDF8"),
                            textNode("{{cluster}}", size: 12, weight: .bold, color: "#F8FAFC", design: .monospaced, lineLimit: 1)
                        ],
                        spacing: 5
                    ),
                    gaugeNode(label: "CPU Load", valueTemplate: "{{cpu}}", style: .linear, color: "#38BDF8", frame: WidgetFrame(maxWidth: "infinity")),
                    gaugeNode(label: "Memory", valueTemplate: "{{ram}}", style: .linear, color: "#A78BFA", frame: WidgetFrame(maxWidth: "infinity")),
                    gaugeNode(label: "NVMe Disk", valueTemplate: "{{disk}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity"))
                ],
                spacing: 5,
                alignment: .leading,
                padding: 12
            ),
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("server.rack", size: 14, color: "#38BDF8"),
                            textNode("{{cluster}}", size: 14, weight: .bold, color: "#F8FAFC", design: .monospaced, lineLimit: 1),
                            WidgetNode(type: .spacer),
                            badgeNode("Online", systemName: "checkmark.circle.fill", color: "#052E16", background: "#34D399", size: 10, padding: 3, cornerRadius: 6),
                            buttonNode(symbol: "arrow.clockwise", label: "Sync", action: WidgetNodeAction(type: .refresh), color: "#E0F2FE", background: "#0369A1", padding: 4, cornerRadius: 7, size: 10)
                        ],
                        spacing: 6
                    ),
                    hstackNode(
                        [
                            vstackNode(
                                [
                                gaugeNode(label: "CPU Load", valueTemplate: "{{cpu}}", style: .linear, color: "#38BDF8", frame: WidgetFrame(maxWidth: "infinity")),
                                gaugeNode(label: "Memory", valueTemplate: "{{ram}}", style: .linear, color: "#A78BFA", frame: WidgetFrame(maxWidth: "infinity")),
                                gaugeNode(label: "NVMe Disk", valueTemplate: "{{disk}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity"))
                                ],
                                spacing: 4,
                                alignment: .leading,
                                frame: WidgetFrame(maxWidth: "infinity")
                            ),
                            vstackNode(
                                [
                                    buttonTile(symbol: "hammer.fill", title: "Build", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/build", method: "POST"), symbolColor: "#FDE68A", background: "#78350F", height: 48),
                                    buttonTile(symbol: "paperplane.fill", title: "Deploy", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/deploy", method: "POST"), symbolColor: "#6EE7B7", background: "#064E3B", height: 48)
                                ],
                                spacing: 6,
                                frame: WidgetFrame(width: 90)
                            )
                        ],
                        spacing: 10,
                        alignment: .top
                    )
                ],
                spacing: 7,
                alignment: .leading,
                padding: 12
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("server.rack", size: 15, color: "#38BDF8"),
                            textNode("{{cluster}}", size: 15, weight: .bold, color: "#F8FAFC", design: .monospaced),
                            WidgetNode(type: .spacer),
                            badgeNode("Online", color: "#052E16", background: "#34D399", size: 10, padding: 4, cornerRadius: 6)
                        ],
                        spacing: 6
                    ),
                    chartNode(valuesKey: "netMbps", chartType: .line, labelsKey: "hours", showAxes: true, color: "#38BDF8", height: 140, frameMaxWidth: "infinity"),
                    gaugeNode(label: "CPU", valueTemplate: "{{cpu}}", style: .linear, color: "#38BDF8", frame: WidgetFrame(maxWidth: "infinity")),
                    gaugeNode(label: "Memory", valueTemplate: "{{ram}}", style: .linear, color: "#A78BFA", frame: WidgetFrame(maxWidth: "infinity")),
                    gaugeNode(label: "Disk", valueTemplate: "{{disk}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity"))
                ],
                spacing: 10,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    /// 44. Sunrise, Sunset & Golden Hour (Small + Medium)
    public static let sunlightGoldenHour = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111144")!,
        name: "Sunlight & Golden Hour",
        family: .small,
        refreshMinutes: 30,
        accentHex: "#F59E0B",
        background: .gradient("#431407", "#1E1B4B", direction: .topToBottom),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "sunrise": "07:22",
              "sunset": "16:58",
              "goldenHour": "16:14",
              "daylightLeft": "2h 18m",
              "solarProgress": 0.74
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("sun.horizon.fill", size: 14, color: "#FBBF24"),
                        textNode("SUNLIGHT", size: 10, weight: .black, color: "#FDE68A"),
                        WidgetNode(type: .spacer)
                    ],
                    spacing: 5
                ),
                WidgetNode(type: .spacer),
                textNode("{{sunset}}", size: 32, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                textNode("Golden hr {{goldenHour}}", size: 11, weight: .semibold, color: "#FDBA74", lineLimit: 1),
                gaugeNode(label: "Daylight", valueTemplate: "{{solarProgress}}", style: .linear, color: "#F59E0B", frame: WidgetFrame(maxWidth: "infinity"))
            ],
            spacing: 5,
            alignment: .leading,
            padding: 13
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("sun.horizon.fill", size: 16, color: "#FBBF24"),
                            textNode("SOLAR & GOLDEN HOUR", size: 11, weight: .black, color: "#FDE68A"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{daylightLeft}} left", systemName: "sun.max.fill", color: "#451A03", background: "#FBBF24", size: 10, padding: 4, cornerRadius: 6)
                        ],
                        spacing: 6
                    ),
                    gridNode(
                        [
                            metricColumn(label: "SUNRISE", value: "{{sunrise}}", color: "#FDE68A"),
                            metricColumn(label: "GOLDEN HOUR", value: "{{goldenHour}}", color: "#FDBA74"),
                            metricColumn(label: "SUNSET", value: "{{sunset}}", color: "#FB923C")
                        ],
                        columns: 3,
                        spacing: 8,
                        alignment: .leading,
                        padding: 10,
                        background: "#FFFFFF10",
                        cornerRadius: 12
                    ),
                    gaugeNode(label: "Solar Arc", valueTemplate: "{{solarProgress}}", style: .linear, color: "#F59E0B", frame: WidgetFrame(maxWidth: "infinity"))
                ],
                spacing: 10,
                alignment: .leading,
                padding: 14
            )
        ]
    )

    /// 45. Moon Phase & Illumination (Small + Medium)
    public static let moonPhaseAstronomy = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111145")!,
        name: "Moon Phase & Illumination",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#C4B5FD",
        background: .gradient("#020617", "#1E1B4B", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "phase": "Waxing Gibbous",
              "illumination": 0.84,
              "moonrise": "15:40",
              "moonset": "05:12",
              "nextFull": "4d"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("moon.stars.fill", size: 13, color: "#DDD6FE"),
                        textNode("LUNAR", size: 10, weight: .black, color: "#C4B5FD"),
                        WidgetNode(type: .spacer),
                        textNode("Full {{nextFull}}", size: 10, weight: .semibold, color: "#94A3B8")
                    ],
                    spacing: 5
                ),
                WidgetNode(type: .spacer),
                hstackNode(
                    [
                        gaugeNode(label: "Lit", valueTemplate: "{{illumination}}", style: .circularCapacity, color: "#C4B5FD", frame: WidgetFrame(width: 48, height: 48)),
                        WidgetNode(type: .spacer)
                    ],
                    spacing: 6
                ),
                textNode("{{phase}}", size: 13, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                textNode("Rise {{moonrise}} · Set {{moonset}}", size: 10, weight: .medium, color: "#A5B4FC", lineLimit: 1, monospacedDigit: true)
            ],
            spacing: 5,
            alignment: .leading,
            padding: 13
        ),
        familyLayouts: [
            .medium: hstackNode(
                [
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("moon.stars.fill", size: 15, color: "#DDD6FE"),
                                    textNode("MOON PHASE", size: 11, weight: .black, color: "#C4B5FD")
                                ],
                                spacing: 6
                            ),
                            WidgetNode(type: .spacer),
                            textNode("{{phase}}", size: 22, weight: .black, color: "#FFFFFF", lineLimit: 1),
                            hstackNode(
                                [
                                    metricColumn(label: "MOONRISE", value: "{{moonrise}}", color: "#A5B4FC"),
                                    metricColumn(label: "MOONSET", value: "{{moonset}}", color: "#A5B4FC"),
                                    metricColumn(label: "FULL MOON", value: "{{nextFull}}", color: "#DDD6FE")
                                ],
                                spacing: 14
                            )
                        ],
                        spacing: 8,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    gaugeNode(label: "Illumination", valueTemplate: "{{illumination}}", style: .circularCapacity, color: "#C4B5FD", frame: WidgetFrame(width: 72, height: 72))
                ],
                spacing: 12,
                alignment: .center,
                padding: 15
            )
        ]
    )

    /// 46. Savings Goal & Runway (Small + Medium)
    public static let savingsGoalTracker = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111146")!,
        name: "Savings Goal & Runway",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#10B981",
        background: .gradient("#064E3B", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "goalName": "Emergency Fund",
              "saved": "$18,400",
              "target": "$25,000",
              "progress": 0.74,
              "months": ["Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
              "balances": [11200, 12800, 14100, 15500, 17000, 18400]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("banknote.fill", size: 12, color: "#6EE7B7"),
                        textNode("{{goalName}}", size: 11, weight: .bold, color: "#ECFDF5", lineLimit: 1),
                        WidgetNode(type: .spacer)
                    ],
                    spacing: 5
                ),
                WidgetNode(type: .spacer),
                textNode("{{saved}}", size: 26, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                textNode("of {{target}}", size: 11, weight: .semibold, color: "#A7F3D0", lineLimit: 1),
                gaugeNode(label: "Goal", valueTemplate: "{{progress}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity"))
            ],
            spacing: 5,
            alignment: .leading,
            padding: 13
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("banknote.fill", size: 14, color: "#6EE7B7"),
                            textNode("{{goalName}}", size: 14, weight: .bold, color: "#ECFDF5", lineLimit: 1),
                            WidgetNode(type: .spacer),
                            textNode("{{saved}} / {{target}}", size: 13, weight: .bold, color: "#34D399", lineLimit: 1, monospacedDigit: true)
                        ],
                        spacing: 6
                    ),
                    chartNode(valuesKey: "balances", chartType: .area, labelsKey: "months", showAxes: true, color: "#34D399", height: 74, frameMaxWidth: "infinity"),
                    gaugeNode(label: "Progress", valueTemplate: "{{progress}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity"))
                ],
                spacing: 6,
                alignment: .leading,
                padding: 13
            )
        ]
    )

    /// 47. Daily Affirmation Gradient (Small + Medium)
    public static let dailyAffirmationGradient = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111147")!,
        name: "Daily Affirmation",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#F472B6",
        background: .gradient("#4C1D95", "#831843", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "affirmation": "Focus on what matters today.",
              "theme": "Clarity",
              "entries": [
                {
                  "date": "2026-12-28T08:00:00Z",
                  "affirmation": "Focus on what matters today.",
                  "theme": "Clarity"
                },
                {
                  "date": "2026-12-29T08:00:00Z",
                  "affirmation": "Small steps compound into mastery.",
                  "theme": "Momentum"
                }
              ]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("sparkles", size: 12, color: "#F9A8D4"),
                        badgeNode("{{theme}}", color: "#FDF2F8", background: "#FFFFFF20", size: 9, padding: 4, cornerRadius: 6),
                        WidgetNode(type: .spacer)
                    ],
                    spacing: 5
                ),
                WidgetNode(type: .spacer),
                textNode("{{affirmation}}", size: 17, weight: .semibold, color: "#FFFFFF", design: .serif, lineLimit: 4),
                WidgetNode(type: .spacer),
                textNode("{{date.weekdayShort}} · {{date.short}}", size: 10, weight: .medium, color: "#FBCFE8", lineLimit: 1)
            ],
            spacing: 6,
            alignment: .leading,
            padding: 14
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("sparkles", size: 14, color: "#F9A8D4"),
                            textNode("DAILY AFFIRMATION", size: 10, weight: .black, color: "#FBCFE8"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{theme}}", color: "#FDF2F8", background: "#FFFFFF20", size: 10, padding: 4, cornerRadius: 6)
                        ],
                        spacing: 6
                    ),
                    WidgetNode(type: .spacer),
                    textNode("{{affirmation}}", size: 24, weight: .semibold, color: "#FFFFFF", design: .serif, lineLimit: 3),
                    WidgetNode(type: .spacer),
                    textNode("{{date.weekday}}, {{date.short}}", size: 11, weight: .medium, color: "#FBCFE8", lineLimit: 1)
                ],
                spacing: 8,
                alignment: .leading,
                padding: 16
            )
        ],
        entriesPath: "entries"
    )

    /// 48. Polaroid Photo Frame (Small + Medium + Large)
    public static let polaroidPhotoMemory = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111148")!,
        name: "Polaroid Photo Frame",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#B45309",
        background: .solid("#FAF9F6"),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "photoURL": "https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=900&q=80",
              "caption": "Yosemite Valley",
              "taken": "Autumn 2026"
            }
            """
        ),
        root: vstackNode(
            [
                imageNode(url: "{{photoURL}}", systemName: "photo.fill", label: "Polaroid photo", contentMode: .fill, height: 112, maxWidth: "infinity", cornerRadius: 6),
                hstackNode(
                    [
                        textNode("{{caption}}", size: 12, weight: .bold, color: "#1C1917", design: .serif, lineLimit: 1),
                        WidgetNode(type: .spacer),
                        textNode("{{taken}}", size: 9, weight: .medium, color: "#78716C", lineLimit: 1)
                    ],
                    spacing: 4
                )
            ],
            spacing: 8,
            alignment: .leading,
            padding: 10
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    imageNode(url: "{{photoURL}}", systemName: "photo.fill", label: "Polaroid photo", contentMode: .fill, height: 118, maxWidth: "infinity", cornerRadius: 8),
                    hstackNode(
                        [
                            textNode("{{caption}}", size: 14, weight: .bold, color: "#1C1917", design: .serif, lineLimit: 1),
                            WidgetNode(type: .spacer),
                            textNode("{{taken}}", size: 11, weight: .medium, color: "#78716C", lineLimit: 1)
                        ],
                        spacing: 6
                    )
                ],
                spacing: 8,
                alignment: .leading,
                padding: 10
            ),
            .large: vstackNode(
                [
                    imageNode(url: "{{photoURL}}", systemName: "photo.fill", label: "Polaroid photo", contentMode: .fill, height: 292, maxWidth: "infinity", cornerRadius: 10),
                    hstackNode(
                        [
                            textNode("{{caption}}", size: 18, weight: .bold, color: "#1C1917", design: .serif, lineLimit: 1),
                            WidgetNode(type: .spacer),
                            textNode("{{taken}}", size: 12, weight: .medium, color: "#78716C", lineLimit: 1)
                        ],
                        spacing: 8
                    )
                ],
                spacing: 10,
                alignment: .leading,
                padding: 14
            )
        ]
    )

    /// 49. Lock Screen Weather & UV (Accessory Circular + Rectangular + Inline)
    public static let lockScreenWeatherTemp = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111149")!,
        name: "Lock Screen Weather & UV",
        family: .accessoryCircular,
        refreshMinutes: 30,
        accentHex: "#38BDF8",
        background: .system,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "temp": "64°",
              "condition": "Partly Cloudy",
              "high": "68°",
              "low": "54°",
              "uvProgress": 0.6
            }
            """
        ),
        root: gaugeNode(
            label: "{{temp}}",
            valueTemplate: "{{uvProgress}}",
            minValue: 0,
            maxValue: 1,
            style: .circular,
            color: "#38BDF8",
            frame: WidgetFrame(maxWidth: "infinity", maxHeight: "infinity"),
            accentable: true
        ),
        familyLayouts: [
            .accessoryRectangular: hstackNode(
                [
                    gaugeNode(
                        label: "UV",
                        valueTemplate: "{{uvProgress}}",
                        minValue: 0,
                        maxValue: 1,
                        style: .circular,
                        color: "#38BDF8",
                        frame: WidgetFrame(width: 44, height: 44),
                        accentable: true
                    ),
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("cloud.sun.fill", size: 12, accentable: true),
                                    textNode("{{temp}} · {{condition}}", size: 12, weight: .bold, lineLimit: 1, accentable: true)
                                ],
                                spacing: 4
                            ),
                            textNode("H {{high}} · L {{low}}", size: 11, weight: .medium, lineLimit: 1, monospacedDigit: true, accentable: true)
                        ],
                        spacing: 2,
                        alignment: .leading
                    )
                ],
                spacing: 8,
                alignment: .leading,
                accentable: true
            ),
            .accessoryInline: hstackNode(
                [
                    symbolNode("cloud.sun.fill", size: 11, accentable: true),
                    textNode("{{temp}} {{condition}}", size: 12, weight: .semibold, lineLimit: 1, accentable: true)
                ],
                spacing: 4
            )
        ]
    )

    /// 50. Lock Screen Streak Ring (Accessory Circular + Rectangular + Inline)
    public static let lockScreenStreakRing = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111150")!,
        name: "Lock Screen Streak Ring",
        family: .accessoryCircular,
        refreshMinutes: 30,
        accentHex: "#FB923C",
        background: .system,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "goal": 30,
              "habit": "Reading"
            }
            """
        ),
        root: gaugeNode(
            label: "Streak",
            valueTemplate: "{{state.read_streak | 12}}",
            minValue: 0,
            maxValue: 30,
            style: .circularCapacity,
            color: "#FB923C",
            frame: WidgetFrame(maxWidth: "infinity", maxHeight: "infinity"),
            accentable: true
        ),
        familyLayouts: [
            .accessoryRectangular: hstackNode(
                [
                    gaugeNode(
                        label: "Days",
                        valueTemplate: "{{state.read_streak | 12}}",
                        minValue: 0,
                        maxValue: 30,
                        style: .circularCapacity,
                        color: "#FB923C",
                        frame: WidgetFrame(width: 44, height: 44),
                        accentable: true
                    ),
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("flame.fill", size: 11, accentable: true),
                                    textNode("{{habit}}", size: 12, weight: .bold, lineLimit: 1, accentable: true)
                                ],
                                spacing: 4
                            ),
                            textNode("{{state.read_streak | 12}} / {{goal}} days", size: 11, weight: .medium, lineLimit: 1, monospacedDigit: true, accentable: true)
                        ],
                        spacing: 2,
                        alignment: .leading
                    )
                ],
                spacing: 8,
                alignment: .leading,
                accentable: true
            ),
            .accessoryInline: hstackNode(
                [
                    symbolNode("flame.fill", size: 11, accentable: true),
                    textNode("{{state.read_streak | 12}}d {{habit}}", size: 12, weight: .semibold, lineLimit: 1, monospacedDigit: true, accentable: true)
                ],
                spacing: 4
            )
        ]
    )
}
