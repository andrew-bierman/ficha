import Foundation

/// Clocks, countdowns, interactive habits, and quick launcher presets (10–21).
extension FichaPresets {
    // MARK: - Clocks & Time

    /// 10. Retro Split-Flap Clock (Medium)
    public static let retroSplitFlapClock = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111110")!,
        name: "Retro Split-Flap Clock",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#FDE68A",
        background: .gradient("#111827", "#020617", direction: .topLeadingToBottomTrailing),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("clock.fill", size: 14, color: "#FDE68A"),
                        textNode("SPLIT-FLAP", size: 10, weight: .black, color: "#94A3B8"),
                        WidgetNode(type: .spacer),
                        badgeNode(
                            "{{date.weekdayShort}}",
                            systemName: "calendar",
                            color: "#FEF3C7",
                            background: "#78350F",
                            size: 10,
                            padding: 4,
                            cornerRadius: 6
                        )
                    ],
                    spacing: 6
                ),
                hstackNode(
                    [
                        zstackNode(
                            [
                                textNode(
                                    "{{date.time}}",
                                    size: 38,
                                    weight: .black,
                                    color: "#F8FAFC",
                                    design: .monospaced,
                                    lineLimit: 1,
                                    monospacedDigit: true
                                ),
                                shapeNode(
                                    kind: .rectangle,
                                    color: "#020617",
                                    height: 2,
                                    maxWidth: "infinity",
                                    opacity: 0.85
                                )
                            ],
                            alignment: .center,
                            padding: 10,
                            background: "#1E293B",
                            cornerRadius: 14,
                            frame: WidgetFrame(height: 80, maxWidth: "infinity")
                        ),
                        zstackNode(
                            [
                                vstackNode(
                                    [
                                        textNode(
                                            "{{date.day}}",
                                            size: 28,
                                            weight: .black,
                                            color: "#FDE68A",
                                            design: .serif,
                                            monospacedDigit: true
                                        ),
                                        textNode("{{date.month}}", size: 11, weight: .bold, color: "#94A3B8")
                                    ],
                                    spacing: 0,
                                    alignment: .center
                                ),
                                shapeNode(
                                    kind: .rectangle,
                                    color: "#020617",
                                    height: 2,
                                    maxWidth: "infinity",
                                    opacity: 0.85
                                )
                            ],
                            alignment: .center,
                            padding: 10,
                            background: "#1E293B",
                            cornerRadius: 14,
                            frame: WidgetFrame(width: 108, height: 80)
                        )
                    ],
                    spacing: 8
                ),
                hstackNode(
                    [
                        textNode("{{date.time12}}", size: 11, weight: .medium, color: "#94A3B8"),
                        WidgetNode(type: .spacer),
                        textNode(
                            "{{date.year}}",
                            size: 11,
                            weight: .semibold,
                            color: "#64748B",
                            monospacedDigit: true
                        )
                    ],
                    spacing: 6
                )
            ],
            spacing: 8,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("clock.fill", size: 12, color: "#FDE68A"),
                            textNode("SPLIT-FLAP", size: 9, weight: .black, color: "#94A3B8"),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    zstackNode(
                        [
                            textNode("{{date.time}}", size: 32, weight: .black, color: "#F8FAFC", design: .monospaced, lineLimit: 1, monospacedDigit: true),
                            shapeNode(kind: .rectangle, color: "#020617", height: 2, maxWidth: "infinity", opacity: 0.85)
                        ],
                        alignment: .center,
                        padding: 8,
                        background: "#1E293B",
                        cornerRadius: 12,
                        frame: WidgetFrame(height: 68, maxWidth: "infinity")
                    ),
                    hstackNode(
                        [
                            textNode("{{date.weekdayShort}} {{date.short}}", size: 11, weight: .bold, color: "#FDE68A", lineLimit: 1),
                            WidgetNode(type: .spacer),
                            textNode("{{date.year}}", size: 10, weight: .semibold, color: "#64748B", monospacedDigit: true)
                        ],
                        spacing: 4
                    )
                ],
                spacing: 8,
                alignment: .leading,
                padding: 12
            ),
            .extraLarge: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("clock.fill", size: 18, color: "#FDE68A"),
                            textNode("RETRO SPLIT-FLAP BOARD", size: 13, weight: .black, color: "#94A3B8"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{date.weekday}}", systemName: "calendar", color: "#FEF3C7", background: "#78350F", size: 12, padding: 6, cornerRadius: 8)
                        ],
                        spacing: 8
                    ),
                    hstackNode(
                        [
                            zstackNode(
                                [
                                    textNode("{{date.time}}", size: 96, weight: .black, color: "#F8FAFC", design: .monospaced, lineLimit: 1, monospacedDigit: true),
                                    shapeNode(kind: .rectangle, color: "#020617", height: 3, maxWidth: "infinity", opacity: 0.85)
                                ],
                                alignment: .center,
                                padding: 16,
                                background: "#1E293B",
                                cornerRadius: 18,
                                frame: WidgetFrame(height: 180, maxWidth: "infinity")
                            ),
                            zstackNode(
                                [
                                    vstackNode(
                                        [
                                            textNode("{{date.day}}", size: 64, weight: .black, color: "#FDE68A", design: .serif, monospacedDigit: true),
                                            textNode("{{date.month}} {{date.year}}", size: 15, weight: .bold, color: "#94A3B8")
                                        ],
                                        spacing: 2,
                                        alignment: .center
                                    ),
                                    shapeNode(kind: .rectangle, color: "#020617", height: 3, maxWidth: "infinity", opacity: 0.85)
                                ],
                                alignment: .center,
                                padding: 16,
                                background: "#1E293B",
                                cornerRadius: 18,
                                frame: WidgetFrame(width: 210, height: 180)
                            )
                        ],
                        spacing: 14
                    ),
                    hstackNode(
                        [
                            textNode("{{date.time12}}", size: 14, weight: .semibold, color: "#CBD5E1"),
                            WidgetNode(type: .spacer),
                            textNode("Day {{date.dayProgress}}", size: 13, weight: .semibold, color: "#94A3B8", monospacedDigit: true)
                        ],
                        spacing: 8
                    )
                ],
                spacing: 16,
                alignment: .leading,
                padding: 20
            )
        ]
    )

    /// 11. Editorial Serif Date & Time (Small)
    public static let editorialSerifDate = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        name: "Editorial Serif Date & Time",
        family: .small,
        refreshMinutes: 15,
        accentHex: "#B45309",
        background: .gradient("#F5F5F4", "#E7E5E4", direction: .topLeadingToBottomTrailing),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        textNode("{{date.month}} {{date.year}}", size: 11, weight: .bold, color: "#57534E"),
                        WidgetNode(type: .spacer),
                        symbolNode("sun.max.fill", size: 12, weight: .semibold, color: "#B45309")
                    ],
                    spacing: 6
                ),
                WidgetNode(type: .spacer),
                textNode(
                    "{{date.day}}",
                    size: 58,
                    weight: .black,
                    color: "#1C1917",
                    design: .serif,
                    lineLimit: 1,
                    monospacedDigit: true
                ),
                WidgetNode(type: .spacer),
                hstackNode(
                    [
                        textNode("{{date.weekday}}", size: 13, weight: .semibold, color: "#44403C"),
                        WidgetNode(type: .spacer),
                        textNode(
                            "{{date.time12}}",
                            size: 13,
                            weight: .bold,
                            color: "#1C1917",
                            design: .serif,
                            monospacedDigit: true
                        )
                    ],
                    spacing: 6
                )
            ],
            spacing: 4,
            alignment: .leading,
            padding: 16
        ),
        familyLayouts: [
            .medium: hstackNode(
                [
                    vstackNode(
                        [
                            textNode("{{date.month}} {{date.year}}", size: 13, weight: .bold, color: "#57534E"),
                            textNode("{{date.day}}", size: 54, weight: .black, color: "#1C1917", design: .serif, lineLimit: 1, monospacedDigit: true),
                            textNode("{{date.weekday}}", size: 15, weight: .semibold, color: "#44403C")
                        ],
                        spacing: 4,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    vstackNode(
                        [
                            symbolNode("sun.max.fill", size: 18, weight: .semibold, color: "#B45309"),
                            WidgetNode(type: .spacer),
                            textNode("{{date.time12}}", size: 22, weight: .bold, color: "#1C1917", design: .serif, monospacedDigit: true),
                            textNode("{{date.iso}}", size: 11, weight: .medium, color: "#78716C", monospacedDigit: true)
                        ],
                        spacing: 4,
                        alignment: .trailing
                    )
                ],
                spacing: 12,
                padding: 18
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("{{date.month}} {{date.year}}", size: 16, weight: .bold, color: "#57534E"),
                            WidgetNode(type: .spacer),
                            symbolNode("sun.max.fill", size: 18, weight: .semibold, color: "#B45309")
                        ],
                        spacing: 6
                    ),
                    WidgetNode(type: .spacer),
                    textNode("{{date.day}}", size: 70, weight: .black, color: "#1C1917", design: .serif, lineLimit: 1, monospacedDigit: true),
                    textNode("{{date.weekday}}", size: 24, weight: .semibold, color: "#44403C", design: .serif),
                    WidgetNode(type: .spacer),
                    gaugeNode(label: "Day Progress", valueTemplate: "{{date.dayProgress}}", style: .linear, color: "#B45309"),
                    hstackNode(
                        [
                            textNode("{{date.iso}}", size: 13, weight: .medium, color: "#78716C", monospacedDigit: true),
                            WidgetNode(type: .spacer),
                            textNode("{{date.time12}}", size: 16, weight: .bold, color: "#1C1917", design: .serif, monospacedDigit: true)
                        ],
                        spacing: 6
                    )
                ],
                spacing: 10,
                alignment: .leading,
                padding: 20
            )
        ]
    )

    /// 12. World Clock Trio (Medium)
    public static let worldClockTrio = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111112")!,
        name: "World Clock Trio",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#38BDF8",
        background: .gradient("#0F172A", "#1E293B", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "city1": "San Francisco",
              "time1": "{{time.America/Los_Angeles}}",
              "day1": "{{weekday.America/Los_Angeles}}",
              "city2": "New York",
              "time2": "{{time.America/New_York}}",
              "day2": "{{weekday.America/New_York}}",
              "city3": "Tokyo",
              "time3": "{{time.Asia/Tokyo}}",
              "day3": "{{weekday.Asia/Tokyo}}"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("globe.americas.fill", size: 14, color: "#38BDF8"),
                        textNode("WORLD CLOCK", size: 11, weight: .black, color: "#CBD5E1"),
                        WidgetNode(type: .spacer),
                        badgeNode(
                            "Local {{date.time}}",
                            systemName: "clock",
                            color: "#E0F2FE",
                            background: "#075985",
                            size: 10,
                            padding: 4,
                            cornerRadius: 6
                        )
                    ],
                    spacing: 6
                ),
                gridNode(
                    [
                        worldCityColumn(
                            city: "{{city1}}",
                            time: "{{time1}}",
                            day: "{{day1}}",
                            symbol: "sun.max.fill",
                            accent: "#FDE68A"
                        ),
                        worldCityColumn(
                            city: "{{city2}}",
                            time: "{{time2}}",
                            day: "{{day2}}",
                            symbol: "sun.max.fill",
                            accent: "#FDE68A"
                        ),
                        worldCityColumn(
                            city: "{{city3}}",
                            time: "{{time3}}",
                            day: "{{day3}}",
                            symbol: "moon.stars.fill",
                            accent: "#93C5FD"
                        )
                    ],
                    columns: 3,
                    spacing: 8,
                    alignment: .leading,
                    padding: 10,
                    background: "#FFFFFF10",
                    cornerRadius: 12
                )
            ],
            spacing: 10,
            alignment: .leading,
            padding: 14
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("globe.americas.fill", size: 12, color: "#38BDF8"),
                            textNode("WORLD", size: 10, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    hstackNode([textNode("{{city1}}", size: 11, weight: .semibold, color: "#94A3B8", lineLimit: 1), WidgetNode(type: .spacer), textNode("{{time1}}", size: 14, weight: .bold, color: "#F8FAFC", monospacedDigit: true)], spacing: 4),
                    hstackNode([textNode("{{city2}}", size: 11, weight: .semibold, color: "#94A3B8", lineLimit: 1), WidgetNode(type: .spacer), textNode("{{time2}}", size: 14, weight: .bold, color: "#F8FAFC", monospacedDigit: true)], spacing: 4),
                    hstackNode([textNode("{{city3}}", size: 11, weight: .semibold, color: "#94A3B8", lineLimit: 1), WidgetNode(type: .spacer), textNode("{{time3}}", size: 14, weight: .bold, color: "#93C5FD", monospacedDigit: true)], spacing: 4)
                ],
                spacing: 8,
                alignment: .leading,
                padding: 14
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("globe.americas.fill", size: 16, color: "#38BDF8"),
                            textNode("WORLD CLOCK TRIO", size: 13, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer),
                            badgeNode("Local {{date.time}}", systemName: "clock", color: "#E0F2FE", background: "#075985", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 6
                    ),
                    vstackNode([worldCityColumn(city: "{{city1}}", time: "{{time1}}", day: "{{day1}}", symbol: "sun.max.fill", accent: "#FDE68A")], padding: 12, background: "#FFFFFF10", cornerRadius: 12, frame: WidgetFrame(maxWidth: "infinity")),
                    vstackNode([worldCityColumn(city: "{{city2}}", time: "{{time2}}", day: "{{day2}}", symbol: "sun.max.fill", accent: "#FDE68A")], padding: 12, background: "#FFFFFF10", cornerRadius: 12, frame: WidgetFrame(maxWidth: "infinity")),
                    vstackNode([worldCityColumn(city: "{{city3}}", time: "{{time3}}", day: "{{day3}}", symbol: "moon.stars.fill", accent: "#93C5FD")], padding: 12, background: "#FFFFFF10", cornerRadius: 12, frame: WidgetFrame(maxWidth: "infinity"))
                ],
                spacing: 10,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    // MARK: - Countdowns & Progress

    /// 13. Year / Quarter / Month Progress (Medium)
    public static let yearQuarterMonthProgress = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111113")!,
        name: "Year / Quarter / Month Progress",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#8B5CF6",
        background: .gradient("#1E1B4B", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "quarter": "{{date.quarter}}",
              "quarterProgress": "{{date.quarterProgress}}"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("chart.bar.fill", size: 14, color: "#C4B5FD"),
                        textNode("{{date.year}} PROGRESS", size: 12, weight: .black, color: "#F8FAFC"),
                        WidgetNode(type: .spacer),
                        badgeNode("Day {{date.dayProgress}}", systemName: "sun.max.fill", color: "#E0F2FE", background: "#0369A1", size: 9, padding: 4, cornerRadius: 6),
                        badgeNode("{{quarter}}", color: "#FEF3C7", background: "#6D28D9", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 6
                ),
                gaugeNode(
                    label: "Year {{date.yearProgress}}",
                    valueTemplate: "{{date.yearProgress}}",
                    style: .linear,
                    color: "#8B5CF6",
                    frame: WidgetFrame(maxWidth: "infinity")
                ),
                gaugeNode(
                    label: "Quarter {{quarter}}",
                    valueTemplate: "{{quarterProgress}}",
                    style: .linear,
                    color: "#F59E0B",
                    frame: WidgetFrame(maxWidth: "infinity")
                ),
                gaugeNode(
                    label: "Month {{date.month}}",
                    valueTemplate: "{{date.monthProgress}}",
                    style: .linear,
                    color: "#38BDF8",
                    frame: WidgetFrame(maxWidth: "infinity")
                ),
                hstackNode(
                    [
                        liveDateNode(style: .date, size: 11, weight: .medium, color: "#C7D2FE", design: .rounded),
                        WidgetNode(type: .spacer),
                        textNode("{{date.weekdayShort}} · day {{date.day}}", size: 11, weight: .medium, color: "#94A3B8")
                    ],
                    spacing: 6
                )
            ],
            spacing: 6,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("{{date.year}} PROGRESS", size: 12, weight: .black, color: "#F8FAFC"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{quarter}}", color: "#FEF3C7", background: "#6D28D9", size: 10, padding: 3, cornerRadius: 6)
                        ],
                        spacing: 6
                    ),
                    gaugeNode(label: "Year {{date.yearPercent}}", valueTemplate: "{{date.yearProgress}}", style: .linear, color: "#8B5CF6", frame: WidgetFrame(maxWidth: "infinity")),
                    gaugeNode(label: "Quarter {{quarter}}", valueTemplate: "{{quarterProgress}}", style: .linear, color: "#F59E0B", frame: WidgetFrame(maxWidth: "infinity")),
                    gaugeNode(label: "{{date.month}}", valueTemplate: "{{date.monthProgress}}", style: .linear, color: "#38BDF8", frame: WidgetFrame(maxWidth: "infinity"))
                ],
                spacing: 4,
                alignment: .leading,
                padding: 12
            ),
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("{{date.year}}", size: 13, weight: .black, color: "#F8FAFC", monospacedDigit: true),
                            WidgetNode(type: .spacer),
                            badgeNode("{{quarter}}", color: "#FEF3C7", background: "#6D28D9", size: 9, padding: 3, cornerRadius: 5)
                        ],
                        spacing: 4
                    ),
                    gaugeNode(label: "Year", valueTemplate: "{{date.yearProgress}}", style: .linear, color: "#8B5CF6"),
                    gaugeNode(label: "Quarter {{quarter}}", valueTemplate: "{{quarterProgress}}", style: .linear, color: "#F59E0B"),
                    gaugeNode(label: "{{date.month}}", valueTemplate: "{{date.monthProgress}}", style: .linear, color: "#38BDF8")
                ],
                spacing: 5,
                alignment: .leading,
                padding: 12
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("chart.bar.fill", size: 16, color: "#C4B5FD"),
                            textNode("{{date.year}} HORIZON", size: 14, weight: .black, color: "#F8FAFC"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{quarter}}", color: "#FEF3C7", background: "#6D28D9", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 6
                    ),
                    hstackNode(
                        [
                            vstackNode([gaugeNode(label: "Day", valueTemplate: "{{date.dayProgress}}", style: .circularCapacity, color: "#38BDF8"), textNode("Day", size: 11, weight: .bold, color: "#BAE6FD")], spacing: 4, alignment: .center, padding: 10, background: "#FFFFFF0A", cornerRadius: 12, frame: WidgetFrame(maxWidth: "infinity")),
                            vstackNode([gaugeNode(label: "Month", valueTemplate: "{{date.monthProgress}}", style: .circularCapacity, color: "#F59E0B"), textNode("{{date.month}}", size: 11, weight: .bold, color: "#FDE68A", lineLimit: 1)], spacing: 4, alignment: .center, padding: 10, background: "#FFFFFF0A", cornerRadius: 12, frame: WidgetFrame(maxWidth: "infinity")),
                            vstackNode([gaugeNode(label: "Year", valueTemplate: "{{date.yearProgress}}", style: .circularCapacity, color: "#8B5CF6"), textNode("{{date.year}}", size: 11, weight: .bold, color: "#DDD6FE", monospacedDigit: true)], spacing: 4, alignment: .center, padding: 10, background: "#FFFFFF0A", cornerRadius: 12, frame: WidgetFrame(maxWidth: "infinity"))
                        ],
                        spacing: 8
                    ),
                    gaugeNode(label: "Quarter {{quarter}}", valueTemplate: "{{quarterProgress}}", style: .linear, color: "#F59E0B"),
                    gaugeNode(label: "Year {{date.year}}", valueTemplate: "{{date.yearProgress}}", style: .linear, color: "#8B5CF6"),
                    WidgetNode(type: .spacer),
                    liveDateNode(style: .date, size: 12, weight: .semibold, color: "#C7D2FE", design: .rounded)
                ],
                spacing: 12,
                alignment: .leading,
                padding: 16
            ),
            .accessoryCircular: gaugeNode(
                label: "Year",
                valueTemplate: "{{date.yearProgress}}",
                style: .circularCapacity,
                accentable: true
            )
        ]
    )

    /// 14. Trip Countdown Hero (Medium)
    public static let tripCountdownHero = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111114")!,
        name: "Trip Countdown Hero",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#FDE68A",
        background: .solid("#0F172A"),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "destination": "Kyoto, Japan",
              "heroImage": "https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?auto=format&fit=crop&w=900&q=80",
              "targetDate": "2027-07-01T09:00:00Z",
              "gate": "SFO → KIX · NH 175",
              "tripProgress": 0.72
            }
            """
        ),
        root: zstackNode(
            [
                imageNode(
                    url: "{{heroImage}}",
                    systemName: "airplane",
                    label: "Trip hero image",
                    contentMode: .fill,
                    height: 170,
                    maxWidth: "infinity",
                    cornerRadius: 0
                ),
                shapeNode(
                    kind: .roundedRectangle,
                    color: "#020617",
                    height: 170,
                    maxWidth: "infinity",
                    cornerRadius: 0,
                    opacity: 0.42
                ),
                vstackNode(
                    [
                        hstackNode(
                            [
                                symbolNode("airplane", size: 13, weight: .semibold, color: "#FDE68A"),
                                textNode("{{destination}}", size: 14, weight: .bold, color: "#FFFFFF", lineLimit: 1),
                                WidgetNode(type: .spacer),
                                gaugeNode(
                                    label: "Trip",
                                    valueTemplate: "{{tripProgress}}",
                                    minValue: 0,
                                    maxValue: 1,
                                    style: .circular,
                                    color: "#FDE68A",
                                    frame: WidgetFrame(width: 38, height: 38)
                                ),
                                badgeNode(
                                    "{{date.short}}",
                                    systemName: "calendar",
                                    color: "#FEF3C7",
                                    background: "#78350F",
                                    size: 10,
                                    padding: 4,
                                    cornerRadius: 6
                                )
                            ],
                            spacing: 6
                        ),
                        WidgetNode(type: .spacer),
                        hstackNode(
                            [
                                textNode(
                                    "{{countdown.2027-07-01}}",
                                    size: 40,
                                    weight: .black,
                                    color: "#FFFFFF",
                                    design: .rounded,
                                    lineLimit: 1,
                                    monospacedDigit: true
                                ),
                                textNode("days", size: 13, weight: .semibold, color: "#FDE68A")
                            ],
                            spacing: 4,
                            alignment: .bottom
                        ),
                        hstackNode(
                            [
                                liveDateNode(
                                    target: "{{targetDate}}",
                                    style: .relative,
                                    size: 11,
                                    weight: .semibold,
                                    color: "#FDE68A",
                                    monospacedDigit: true
                                ),
                                WidgetNode(type: .spacer),
                                textNode("{{gate}}", size: 10, weight: .medium, color: "#E2E8F0", lineLimit: 1)
                            ],
                            spacing: 4
                        )
                    ],
                    spacing: 4,
                    alignment: .leading,
                    padding: 14,
                    frame: WidgetFrame(maxWidth: "infinity")
                )
            ],
            alignment: .bottom,
            padding: 0,
            frame: WidgetFrame(maxWidth: "infinity", maxHeight: "infinity")
        ),
        familyLayouts: [
            .small: zstackNode(
                [
                    imageNode(url: "{{heroImage}}", systemName: "airplane", label: "Trip hero image", contentMode: .fill, height: 170, maxWidth: "infinity", cornerRadius: 0),
                    shapeNode(kind: .roundedRectangle, color: "#020617", height: 170, maxWidth: "infinity", cornerRadius: 0, opacity: 0.45),
                    vstackNode(
                        [
                            hstackNode([symbolNode("airplane", size: 12, color: "#FDE68A"), textNode("{{destination}}", size: 12, weight: .bold, color: "#FFFFFF", lineLimit: 1), WidgetNode(type: .spacer)], spacing: 4),
                            WidgetNode(type: .spacer),
                            textNode("{{countdown.2027-07-01}}d", size: 34, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                            textNode("{{gate}}", size: 10, weight: .semibold, color: "#FDE68A", lineLimit: 1)
                        ],
                        spacing: 4,
                        alignment: .leading,
                        padding: 12,
                        frame: WidgetFrame(maxWidth: "infinity")
                    )
                ],
                alignment: .bottom,
                padding: 0,
                frame: WidgetFrame(maxWidth: "infinity", maxHeight: "infinity")
            ),
            .accessoryRectangular: vstackNode(
                [
                    textNode("{{destination}}", size: 12, weight: .bold, lineLimit: 1, accentable: true),
                    textNode("{{countdown.2027-07-01}}d · {{gate}}", size: 12, weight: .semibold, lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 2,
                alignment: .leading
            )
        ]
    )

    // MARK: - Interactive Habits & Checklists

    /// 15. Interactive Daily Checklist (Medium + Large familyLayouts)
    public static let interactiveDailyChecklist = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111115")!,
        name: "Interactive Daily Checklist",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#F472B6",
        background: .gradient("#18181B", "#09090B", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "date": "2026-12-28",
              "task1": "Morning stretch",
              "task2": "Deep work block",
              "task3": "Workout",
              "task4": "Read 20 pages",
              "task5": "Meal prep",
              "task6": "Evening review"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("checkmark.circle.fill", size: 15, color: "#F9A8D4"),
                        textNode("Daily Checklist", size: 14, weight: .bold, color: "#FAFAFA"),
                        WidgetNode(type: .spacer),
                        badgeNode("{{date.short}}", systemName: "calendar", color: "#FCE7F3", background: "#831843", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 6
                ),
                gridNode(
                    [
                        toggleNode(symbol: "circle", label: "{{task1}}", stateKey: "todo_1", defaultValue: true, color: "#F9A8D4", size: 12),
                        toggleNode(symbol: "circle", label: "{{task2}}", stateKey: "todo_2", defaultValue: false, color: "#F9A8D4", size: 12),
                        toggleNode(symbol: "circle", label: "{{task3}}", stateKey: "todo_3", defaultValue: false, color: "#F9A8D4", size: 12),
                        toggleNode(symbol: "circle", label: "{{task4}}", stateKey: "todo_4", defaultValue: false, color: "#F9A8D4", size: 12)
                    ],
                    columns: 2,
                    spacing: 8,
                    alignment: .leading
                )
            ],
            spacing: 10,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    textNode("Checklist", size: 12, weight: .bold, color: "#FAFAFA"),
                    toggleNode(symbol: "circle", label: "{{task1}}", stateKey: "todo_1", defaultValue: true, color: "#F9A8D4", size: 11),
                    toggleNode(symbol: "circle", label: "{{task2}}", stateKey: "todo_2", defaultValue: false, color: "#F9A8D4", size: 11),
                    toggleNode(symbol: "circle", label: "{{task3}}", stateKey: "todo_3", defaultValue: false, color: "#F9A8D4", size: 11),
                    toggleNode(symbol: "circle", label: "{{task4}}", stateKey: "todo_4", defaultValue: false, color: "#F9A8D4", size: 11)
                ],
                spacing: 4,
                alignment: .leading,
                padding: 10
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("checkmark.circle.fill", size: 17, color: "#F9A8D4"),
                            textNode("Daily Checklist", size: 17, weight: .bold, color: "#FAFAFA"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{date.short}}", systemName: "calendar", color: "#FCE7F3", background: "#831843", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 8
                    ),
                    vstackNode(
                        [
                            toggleNode(symbol: "circle", label: "{{task1}}", stateKey: "todo_1", defaultValue: true, color: "#F9A8D4", size: 15),
                            toggleNode(symbol: "circle", label: "{{task2}}", stateKey: "todo_2", defaultValue: false, color: "#F9A8D4", size: 15),
                            toggleNode(symbol: "circle", label: "{{task3}}", stateKey: "todo_3", defaultValue: false, color: "#F9A8D4", size: 15),
                            toggleNode(symbol: "circle", label: "{{task4}}", stateKey: "todo_4", defaultValue: false, color: "#F9A8D4", size: 15),
                            toggleNode(symbol: "circle", label: "{{task5}}", stateKey: "todo_5", defaultValue: false, color: "#F9A8D4", size: 15),
                            toggleNode(symbol: "circle", label: "{{task6}}", stateKey: "todo_6", defaultValue: false, color: "#F9A8D4", size: 15)
                        ],
                        spacing: 11,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    hstackNode(
                        [
                            symbolNode("sparkles", size: 11, color: "#F472B6"),
                            textNode("Tap any row to check it off", size: 11, weight: .medium, color: "#A1A1AA")
                        ],
                        spacing: 5
                    )
                ],
                spacing: 12,
                alignment: .leading,
                padding: 18
            )
        ]
    )

    /// 16. 2×2 Habit Tally Grid (Medium)
    public static let habitTallyGrid = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111116")!,
        name: "2×2 Habit Tally Grid",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#38BDF8",
        background: .gradient("#082F49", "#0C4A6E", direction: .topLeadingToBottomTrailing),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("square.grid.2x2.fill", size: 13, color: "#7DD3FC"),
                        textNode("HABIT TALLY", size: 11, weight: .black, color: "#E0F2FE"),
                        WidgetNode(type: .spacer),
                        badgeNode("Tap to add", systemName: "hand.tap.fill", color: "#E0F2FE", background: "#0369A1", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 6
                ),
                gridNode(
                    [
                        tallyTile(
                            symbol: "drop.fill",
                            title: "Water",
                            countTemplate: "{{state.water_tally | 0}}",
                            stateKey: "water_tally",
                            symbolColor: "#7DD3FC",
                            background: "#075985"
                        ),
                        tallyTile(
                            symbol: "figure.walk",
                            title: "Steps",
                            countTemplate: "{{state.steps_tally | 0}}",
                            stateKey: "steps_tally",
                            symbolColor: "#86EFAC",
                            background: "#166534"
                        ),
                        tallyTile(
                            symbol: "book.fill",
                            title: "Pages",
                            countTemplate: "{{state.pages_tally | 0}}",
                            stateKey: "pages_tally",
                            symbolColor: "#FDE68A",
                            background: "#854D0E"
                        ),
                        tallyTile(
                            symbol: "brain.head.profile",
                            title: "Focus",
                            countTemplate: "{{state.focus_tally | 0}}",
                            stateKey: "focus_tally",
                            symbolColor: "#F0ABFC",
                            background: "#6B21A8"
                        )
                    ],
                    columns: 2,
                    spacing: 8,
                    alignment: .leading
                )
            ],
            spacing: 8,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("square.grid.2x2.fill", size: 13, color: "#7DD3FC"),
                            textNode("HABIT TALLY", size: 11, weight: .black, color: "#E0F2FE"),
                            WidgetNode(type: .spacer),
                            badgeNode("Tap to add", systemName: "hand.tap.fill", color: "#E0F2FE", background: "#0369A1", size: 10, padding: 4, cornerRadius: 6)
                        ],
                        spacing: 6
                    ),
                    gridNode(
                        [
                            tallyTile(symbol: "drop.fill", title: "Water", countTemplate: "{{state.water_tally | 0}}", stateKey: "water_tally", symbolColor: "#7DD3FC", background: "#075985"),
                            tallyTile(symbol: "figure.walk", title: "Steps", countTemplate: "{{state.steps_tally | 0}}", stateKey: "steps_tally", symbolColor: "#86EFAC", background: "#166534"),
                            tallyTile(symbol: "book.fill", title: "Pages", countTemplate: "{{state.pages_tally | 0}}", stateKey: "pages_tally", symbolColor: "#FDE68A", background: "#854D0E"),
                            tallyTile(symbol: "brain.head.profile", title: "Focus", countTemplate: "{{state.focus_tally | 0}}", stateKey: "focus_tally", symbolColor: "#F0ABFC", background: "#6B21A8")
                        ],
                        columns: 4,
                        spacing: 6
                    )
                ],
                spacing: 8,
                alignment: .leading,
                padding: 12
            ),
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("square.grid.2x2.fill", size: 12, color: "#7DD3FC"),
                            textNode("TALLY", size: 10, weight: .black, color: "#E0F2FE"),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    gridNode(
                        [
                            tallyTile(symbol: "drop.fill", title: "Water", countTemplate: "{{state.water_tally | 0}}", stateKey: "water_tally", symbolColor: "#7DD3FC", background: "#075985"),
                            tallyTile(symbol: "figure.walk", title: "Steps", countTemplate: "{{state.steps_tally | 0}}", stateKey: "steps_tally", symbolColor: "#86EFAC", background: "#166534")
                        ],
                        columns: 2,
                        spacing: 6
                    ),
                    textNode("Tap to increment", size: 9, weight: .medium, color: "#BAE6FD")
                ],
                spacing: 8,
                alignment: .leading,
                padding: 12
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("square.grid.2x2.fill", size: 16, color: "#7DD3FC"),
                            textNode("DAILY HABIT TALLIES", size: 13, weight: .black, color: "#E0F2FE"),
                            WidgetNode(type: .spacer),
                            badgeNode("Interactive", systemName: "hand.tap.fill", color: "#E0F2FE", background: "#0369A1", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 6
                    ),
                    gridNode(
                        [
                            tallyTile(symbol: "drop.fill", title: "Water", countTemplate: "{{state.water_tally | 0}}", stateKey: "water_tally", symbolColor: "#7DD3FC", background: "#075985"),
                            tallyTile(symbol: "figure.walk", title: "Steps", countTemplate: "{{state.steps_tally | 0}}", stateKey: "steps_tally", symbolColor: "#86EFAC", background: "#166534"),
                            tallyTile(symbol: "book.fill", title: "Pages", countTemplate: "{{state.pages_tally | 0}}", stateKey: "pages_tally", symbolColor: "#FDE68A", background: "#854D0E"),
                            tallyTile(symbol: "brain.head.profile", title: "Focus", countTemplate: "{{state.focus_tally | 0}}", stateKey: "focus_tally", symbolColor: "#F0ABFC", background: "#6B21A8")
                        ],
                        columns: 2,
                        spacing: 12
                    ),
                    WidgetNode(type: .spacer),
                    textNode("Each tile logs directly to App Group state via AppIntents", size: 11, weight: .medium, color: "#BAE6FD")
                ],
                spacing: 12,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    /// 17. Mood & Energy Check-In (Small + Medium)
    public static let moodEnergyCheckIn = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111117")!,
        name: "Mood & Energy Check-In",
        family: .small,
        refreshMinutes: 30,
        accentHex: "#C084FC",
        background: .gradient("#1E1B4B", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("face.smiling.fill", size: 13, color: "#E9D5FF"),
                        textNode("MOOD", size: 10, weight: .black, color: "#C4B5FD"),
                        WidgetNode(type: .spacer),
                        badgeNode("{{state.mood | Focused}}", color: "#1E1B4B", background: "#E9D5FF", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 5
                ),
                gridNode(
                    [
                        moodButton(symbol: "brain.head.profile", label: "Focused", color: "#C4B5FD", background: "#4C1D95", size: 10),
                        moodButton(symbol: "leaf.fill", label: "Calm", color: "#86EFAC", background: "#14532D", size: 10),
                        moodButton(symbol: "bolt.fill", label: "Energized", color: "#FDE68A", background: "#854D0E", size: 10),
                        moodButton(symbol: "moon.zzz.fill", label: "Tired", color: "#93C5FD", background: "#1E3A8A", size: 10)
                    ],
                    columns: 2,
                    spacing: 6,
                    alignment: .leading
                )
            ],
            spacing: 8,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("face.smiling.fill", size: 16, color: "#E9D5FF"),
                            textNode("How are you feeling?", size: 15, weight: .bold, color: "#F8FAFC"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{state.mood | Focused}}", systemName: "sparkles", color: "#1E1B4B", background: "#E9D5FF", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 7
                    ),
                    gridNode(
                        [
                            moodButton(symbol: "brain.head.profile", label: "Focused", color: "#C4B5FD", background: "#4C1D95", size: 13),
                            moodButton(symbol: "leaf.fill", label: "Calm", color: "#86EFAC", background: "#14532D", size: 13),
                            moodButton(symbol: "bolt.fill", label: "Energized", color: "#FDE68A", background: "#854D0E", size: 13),
                            moodButton(symbol: "moon.zzz.fill", label: "Tired", color: "#93C5FD", background: "#1E3A8A", size: 13)
                        ],
                        columns: 2,
                        spacing: 8,
                        alignment: .leading
                    ),
                    hstackNode(
                        [
                            textNode("Tap a mood to update your check-in", size: 10, weight: .medium, color: "#94A3B8"),
                            WidgetNode(type: .spacer),
                            textNode("{{date.short}}", size: 10, weight: .semibold, color: "#C4B5FD")
                        ],
                        spacing: 4
                    )
                ],
                spacing: 10,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    /// 18. Focus Session & Break Counter (Small)
    public static let focusSessionCounter = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111118")!,
        name: "Focus Session & Break Counter",
        family: .small,
        refreshMinutes: 15,
        accentHex: "#FB923C",
        background: .gradient("#431407", "#1C1917", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "sessionLabel": "Deep Work",
              "sessionEnd": "today 23:59",
              "breakHint": "Break · 5 min"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("timer", size: 13, color: "#FB923C"),
                        textNode("{{sessionLabel}}", size: 12, weight: .bold, color: "#FFF7ED", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        badgeNode("Focus", color: "#431407", background: "#FDBA74", size: 9, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 5
                ),
                liveDateNode(
                    target: "{{sessionEnd}}",
                    style: .timer,
                    size: 34,
                    weight: .black,
                    color: "#FFFFFF",
                    design: .rounded,
                    lineLimit: 1,
                    monospacedDigit: true
                ),
                textNode("{{breakHint}}", size: 10, weight: .semibold, color: "#FDBA74"),
                hstackNode(
                    [
                        buttonNode(
                            symbol: "plus",
                            label: "1",
                            action: WidgetNodeAction(type: .incrementState, stateKey: "sessions", delta: 1),
                            color: "#FFFFFF",
                            background: "#EA580C",
                            padding: 6,
                            cornerRadius: 9,
                            size: 11
                        ),
                        WidgetNode(type: .spacer),
                        textNode(
                            "{{state.sessions | 0}} done",
                            size: 11,
                            weight: .bold,
                            color: "#FDBA74",
                            lineLimit: 1,
                            monospacedDigit: true
                        ),
                        WidgetNode(type: .spacer),
                        buttonNode(
                            symbol: "arrow.clockwise",
                            label: "",
                            action: WidgetNodeAction(type: .refresh),
                            color: "#E7E5E4",
                            background: "#44403C",
                            padding: 6,
                            cornerRadius: 9,
                            size: 11
                        )
                    ],
                    spacing: 4
                )
            ],
            spacing: 6,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .medium: hstackNode(
                [
                    vstackNode(
                        [
                            hstackNode([symbolNode("timer", size: 14, color: "#FB923C"), textNode("{{sessionLabel}}", size: 14, weight: .bold, color: "#FFF7ED"), WidgetNode(type: .spacer)], spacing: 6),
                            liveDateNode(target: "{{sessionEnd}}", style: .timer, size: 38, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                            textNode("{{breakHint}}", size: 11, weight: .semibold, color: "#FDBA74")
                        ],
                        spacing: 6,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    vstackNode(
                        [
                            textNode("{{state.sessions | 0}} done", size: 16, weight: .bold, color: "#FDBA74", monospacedDigit: true),
                            buttonNode(symbol: "plus", label: "Log", action: WidgetNodeAction(type: .incrementState, stateKey: "sessions", delta: 1), color: "#FFFFFF", background: "#EA580C", padding: 8, cornerRadius: 10, size: 12),
                            buttonNode(symbol: "arrow.clockwise", label: "Sync", action: WidgetNodeAction(type: .refresh), color: "#E7E5E4", background: "#44403C", padding: 7, cornerRadius: 10, size: 11)
                        ],
                        spacing: 6,
                        alignment: .center,
                        padding: 10,
                        background: "#FFFFFF0A",
                        cornerRadius: 12
                    )
                ],
                spacing: 12,
                padding: 14
            ),
            .accessoryRectangular: vstackNode(
                [
                    textNode("{{sessionLabel}} · {{state.sessions | 0}} done", size: 12, weight: .bold, lineLimit: 1, monospacedDigit: true, accentable: true),
                    liveDateNode(target: "{{sessionEnd}}", style: .timer, size: 16, weight: .black, design: .rounded, lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 2,
                alignment: .leading
            )
        ]
    )

    // MARK: - Quick Launchers & Smart Home

    /// 19. App & Shortcut Dock (Small 2×2 + Medium 4×2 familyLayouts)
    public static let appShortcutDock = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111119")!,
        name: "App & Shortcut Dock",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#38BDF8",
        background: .gradient("#0F172A", "#1E293B", direction: .topLeadingToBottomTrailing),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("square.grid.2x2.fill", size: 12, color: "#7DD3FC"),
                        textNode("DOCK", size: 10, weight: .black, color: "#CBD5E1"),
                        WidgetNode(type: .spacer),
                        symbolNode("chevron.right", size: 10, weight: .bold, color: "#64748B")
                    ],
                    spacing: 5
                ),
                gridNode(
                    [
                        actionTile(symbol: "bolt.fill", title: "Shortcuts", color: "#FDE68A", url: "shortcuts://"),
                        actionTile(symbol: "calendar", title: "Calendar", color: "#F87171", url: "calshow://"),
                        actionTile(symbol: "note.text", title: "Notes", color: "#FBBF24", url: "mobilenotes://"),
                        actionTile(symbol: "gearshape.fill", title: "Settings", color: "#94A3B8", url: "x-apple.systempreferences:")
                    ],
                    columns: 2,
                    spacing: 5,
                    alignment: .leading
                )
            ],
            spacing: 5,
            alignment: .leading,
            padding: 9
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("square.grid.2x2.fill", size: 14, color: "#7DD3FC"),
                            textNode("APP & SHORTCUT DOCK", size: 11, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer),
                            liveDateNode(style: .time, size: 12, weight: .bold, color: "#7DD3FC", monospacedDigit: true)
                        ],
                        spacing: 6
                    ),
                    gridNode(
                        [
                            actionTile(symbol: "bolt.fill", title: "Shortcuts", color: "#FDE68A", url: "shortcuts://", compact: true),
                            actionTile(symbol: "calendar", title: "Calendar", color: "#F87171", url: "calshow://", compact: true),
                            actionTile(symbol: "note.text", title: "Notes", color: "#FBBF24", url: "mobilenotes://", compact: true),
                            actionTile(symbol: "gearshape.fill", title: "Settings", color: "#94A3B8", url: "x-apple.systempreferences:", compact: true),
                            actionTile(symbol: "checklist", title: "Reminders", color: "#FDBA74", url: "x-apple.reminders:", compact: true),
                            actionTile(symbol: "envelope.fill", title: "Mail", color: "#93C5FD", url: "mailto:hello@ficha.app", compact: true),
                            actionTile(symbol: "music.note", title: "Music", color: "#F472B6", url: "music://", compact: true),
                            actionTile(symbol: "map.fill", title: "Maps", color: "#86EFAC", url: "maps://", compact: true)
                        ],
                        columns: 4,
                        spacing: 6,
                        alignment: .leading
                    )
                ],
                spacing: 8,
                alignment: .leading,
                padding: 12
            )
        ]
    )

    /// 20. VIP Speed Dial (Medium)
    public static let vipSpeedDial = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111120")!,
        name: "VIP Speed Dial",
        family: .medium,
        refreshMinutes: 60,
        accentHex: "#60A5FA",
        background: .gradient("#0F172A", "#1E293B", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "contact1": "Alex",
              "contact2": "Jordan",
              "contact3": "Sam",
              "contact4": "Riley"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("person.2.fill", size: 13, color: "#93C5FD"),
                        textNode("VIP SPEED DIAL", size: 11, weight: .black, color: "#CBD5E1"),
                        WidgetNode(type: .spacer),
                        badgeNode("Tap to connect", systemName: "phone.fill", color: "#E0F2FE", background: "#1D4ED8", size: 9, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 6
                ),
                gridNode(
                    [
                        contactCard(name: "{{contact1}}", phone: "15550101", email: "alex@example.com", symbol: "person.crop.circle.fill", color: "#60A5FA"),
                        contactCard(name: "{{contact2}}", phone: "15550102", email: "jordan@example.com", symbol: "person.crop.circle.fill", color: "#34D399"),
                        contactCard(name: "{{contact3}}", phone: "15550103", email: "sam@example.com", symbol: "person.crop.circle.fill", color: "#A78BFA"),
                        contactCard(name: "{{contact4}}", phone: "15550104", email: "riley@example.com", symbol: "person.crop.circle.fill", color: "#FBBF24")
                    ],
                    columns: 2,
                    spacing: 8,
                    alignment: .leading
                )
            ],
            spacing: 8,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("person.2.fill", size: 12, color: "#93C5FD"),
                            textNode("VIP", size: 10, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    contactCard(name: "{{contact1}}", phone: "15550101", email: "alex@example.com", symbol: "person.crop.circle.fill", color: "#60A5FA"),
                    contactCard(name: "{{contact2}}", phone: "15550102", email: "jordan@example.com", symbol: "person.crop.circle.fill", color: "#34D399")
                ],
                spacing: 6,
                alignment: .leading,
                padding: 12
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("person.2.fill", size: 15, color: "#93C5FD"),
                            textNode("VIP SPEED DIAL", size: 13, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer),
                            badgeNode("4 contacts", systemName: "phone.fill", color: "#E0F2FE", background: "#1D4ED8", size: 10, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 6
                    ),
                    contactCard(name: "{{contact1}}", phone: "15550101", email: "alex@example.com", symbol: "person.crop.circle.fill", color: "#60A5FA"),
                    contactCard(name: "{{contact2}}", phone: "15550102", email: "jordan@example.com", symbol: "person.crop.circle.fill", color: "#34D399"),
                    contactCard(name: "{{contact3}}", phone: "15550103", email: "sam@example.com", symbol: "person.crop.circle.fill", color: "#A78BFA"),
                    contactCard(name: "{{contact4}}", phone: "15550104", email: "riley@example.com", symbol: "person.crop.circle.fill", color: "#FBBF24")
                ],
                spacing: 10,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    /// 21. Smart Home Scene Pad (Medium)
    public static let smartHomeScenePad = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111121")!,
        name: "Smart Home Scene Pad",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .gradient("#0B1120", "#1E293B", direction: .topLeadingToBottomTrailing),
        dataSource: nil,
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("house.fill", size: 14, color: "#38BDF8"),
                        textNode("SCENES", size: 11, weight: .black, color: "#CBD5E1"),
                        WidgetNode(type: .spacer),
                        liveDateNode(style: .time, size: 12, weight: .bold, color: "#7DD3FC", monospacedDigit: true)
                    ],
                    spacing: 6
                ),
                gridNode(
                    [
                        buttonTile(
                            symbol: "sunrise.fill",
                            title: "Morning",
                            action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/morning", method: "POST"),
                            symbolColor: "#FDE68A",
                            background: "#78350F",
                            height: 46
                        ),
                        buttonTile(
                            symbol: "brain.head.profile",
                            title: "Focus",
                            action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/focus", method: "POST"),
                            symbolColor: "#C4B5FD",
                            background: "#3730A3",
                            height: 46
                        ),
                        buttonTile(
                            symbol: "film.fill",
                            title: "Movie",
                            action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/movie", method: "POST"),
                            symbolColor: "#F9A8D4",
                            background: "#831843",
                            height: 46
                        ),
                        buttonTile(
                            symbol: "moon.stars.fill",
                            title: "Goodnight",
                            action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/goodnight", method: "POST"),
                            symbolColor: "#93C5FD",
                            background: "#1E3A8A",
                            height: 46
                        )
                    ],
                    columns: 2,
                    spacing: 8,
                    alignment: .leading
                )
            ],
            spacing: 8,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("house.fill", size: 12, color: "#38BDF8"),
                            textNode("SCENES", size: 10, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    gridNode(
                        [
                            buttonTile(symbol: "sunrise.fill", title: "Morning", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/morning", method: "POST"), symbolColor: "#FDE68A", background: "#78350F", height: 50),
                            buttonTile(symbol: "moon.stars.fill", title: "Night", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/goodnight", method: "POST"), symbolColor: "#93C5FD", background: "#1E3A8A", height: 50)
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
                            symbolNode("house.fill", size: 16, color: "#38BDF8"),
                            textNode("SMART HOME SCENES", size: 13, weight: .black, color: "#CBD5E1"),
                            WidgetNode(type: .spacer),
                            liveDateNode(style: .time, size: 13, weight: .bold, color: "#7DD3FC", monospacedDigit: true)
                        ],
                        spacing: 6
                    ),
                    gridNode(
                        [
                            buttonTile(symbol: "sunrise.fill", title: "Morning", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/morning", method: "POST"), symbolColor: "#FDE68A", background: "#78350F", height: 84),
                            buttonTile(symbol: "brain.head.profile", title: "Focus", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/focus", method: "POST"), symbolColor: "#C4B5FD", background: "#3730A3", height: 84),
                            buttonTile(symbol: "film.fill", title: "Movie", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/movie", method: "POST"), symbolColor: "#F9A8D4", background: "#831843", height: 84),
                            buttonTile(symbol: "moon.stars.fill", title: "Goodnight", action: WidgetNodeAction(type: .webhook, webhookURL: "https://hooks.example.com/ficha/scene/goodnight", method: "POST"), symbolColor: "#93C5FD", background: "#1E3A8A", height: 84)
                        ],
                        columns: 2,
                        spacing: 12
                    ),
                    WidgetNode(type: .spacer),
                    textNode("Triggers HTTPS webhooks directly from Home Screen", size: 11, color: "#94A3B8")
                ],
                spacing: 12,
                alignment: .leading,
                padding: 16
            )
        ]
    )
}
