import Foundation

/// Core starter presets (1–9).
extension FichaPresets {
    /// 1. Minimal Clock (Small)
    public static let minimalClock = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111101")!,
        name: "Minimal Clock",
        family: .small,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .gradient("#0F172A", "#1E293B", direction: .topLeadingToBottomTrailing),
        dataSource: nil,
        root: WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 6,
                    children: [
                        WidgetNode(
                            type: .symbol,
                            systemName: "clock.fill",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#38BDF8", font: .size(14))
                        ),
                        WidgetNode(
                            type: .text,
                            text: "{{date.weekdayShort}}",
                            modifiers: WidgetNodeModifiers(
                                foregroundHex: "#94A3B8",
                                font: .size(13),
                                weight: .semibold,
                                design: .rounded
                            )
                        ),
                        WidgetNode(type: .spacer)
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .text,
                    text: "{{date.time}}",
                    modifiers: WidgetNodeModifiers(
                        foregroundHex: "#F8FAFC",
                        font: .size(38),
                        weight: .bold,
                        design: .rounded,
                        lineLimit: 1,
                        monospacedDigit: true
                    )
                ),
                WidgetNode(
                    type: .text,
                    text: "{{date.short}}",
                    modifiers: WidgetNodeModifiers(
                        foregroundHex: "#CBD5E1",
                        font: .size(14),
                        weight: .medium,
                        lineLimit: 1
                    )
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        )
    )

    /// 2. API Metric Card (Medium)
    public static let apiMetricCard = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111102")!,
        name: "API Metric Card",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#10B981",
        background: .solid("#111827"),
        dataSource: WidgetDataSource(
            url: "",
            sampleJSON: """
            {
              "service": "Ficha API",
              "status": "Healthy",
              "requestsPerMin": "1,482",
              "delta": "+12.4%",
              "uptime": 0.994
            }
            """
        ),
        root: WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 8,
                    children: [
                        WidgetNode(
                            type: .symbol,
                            systemName: "server.rack",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#10B981", font: .size(15))
                        ),
                        WidgetNode(
                            type: .text,
                            text: "{{service}}",
                            modifiers: WidgetNodeModifiers(
                                foregroundHex: "#F9FAFB",
                                font: .size(15),
                                weight: .semibold
                            )
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .badge,
                            text: "{{status}}",
                            systemName: "checkmark.circle.fill",
                            modifiers: WidgetNodeModifiers(
                                padding: 6,
                                background: "#064E3B",
                                foregroundHex: "#34D399",
                                cornerRadius: 8,
                                font: .size(11),
                                weight: .semibold
                            )
                        )
                    ]
                ),
                WidgetNode(type: .divider),
                WidgetNode(
                    type: .hstack,
                    spacing: 12,
                    alignment: .bottom,
                    children: [
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(
                                    type: .text,
                                    text: "{{requestsPerMin}}",
                                    modifiers: WidgetNodeModifiers(
                                        foregroundHex: "#FFFFFF",
                                        font: .size(30),
                                        weight: .bold,
                                        design: .monospaced,
                                        monospacedDigit: true
                                    )
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "req / min",
                                    modifiers: WidgetNodeModifiers(
                                        foregroundHex: "#9CA3AF",
                                        font: .size(12)
                                    )
                                )
                            ]
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .badge,
                            text: "{{delta}}",
                            systemName: "arrow.up.right",
                            modifiers: WidgetNodeModifiers(
                                padding: 6,
                                background: "#1F2937",
                                foregroundHex: "#10B981",
                                cornerRadius: 8,
                                font: .size(12),
                                weight: .bold
                            )
                        )
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("server.rack", size: 13, color: "#10B981"),
                            textNode("{{service}}", size: 12, weight: .semibold, color: "#F9FAFB", lineLimit: 1),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 6
                    ),
                    WidgetNode(type: .spacer),
                    textNode("{{requestsPerMin}}", size: 28, weight: .bold, color: "#FFFFFF", design: .monospaced, lineLimit: 1, monospacedDigit: true),
                    hstackNode(
                        [
                            textNode("req/m", size: 11, weight: .medium, color: "#9CA3AF"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{delta}}", color: "#10B981", background: "#064E3B", size: 10, padding: 4, cornerRadius: 6)
                        ],
                        spacing: 4
                    )
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("server.rack", size: 16, color: "#10B981"),
                            textNode("{{service}}", size: 17, weight: .bold, color: "#F9FAFB"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{status}}", systemName: "checkmark.circle.fill", color: "#34D399", background: "#064E3B", size: 11, padding: 6, cornerRadius: 8)
                        ],
                        spacing: 8
                    ),
                    WidgetNode(type: .divider),
                    hstackNode(
                        [
                            vstackNode(
                                [
                                    textNode("THROUGHPUT", size: 10, weight: .bold, color: "#9CA3AF"),
                                    textNode("{{requestsPerMin}}", size: 38, weight: .bold, color: "#FFFFFF", design: .monospaced, monospacedDigit: true),
                                    textNode("requests / min", size: 12, color: "#9CA3AF")
                                ],
                                spacing: 3,
                                alignment: .leading
                            ),
                            WidgetNode(type: .spacer),
                            badgeNode("{{delta}}", systemName: "arrow.up.right", color: "#10B981", background: "#1F2937", size: 13, weight: .bold, padding: 8, cornerRadius: 10)
                        ],
                        spacing: 12,
                        alignment: .bottom
                    ),
                    WidgetNode(type: .spacer),
                    gaugeNode(label: "30-Day Uptime", value: 0.994, valueTemplate: "{{uptime}}", minValue: 0, maxValue: 1, style: .linear, color: "#10B981")
                ],
                spacing: 12,
                alignment: .leading,
                padding: 18
            ),
            .accessoryRectangular: vstackNode(
                [
                    textNode("{{service}} · {{status}}", size: 12, weight: .bold, lineLimit: 1, accentable: true),
                    textNode("{{requestsPerMin}} req/m ({{delta}})", size: 13, weight: .semibold, lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 2,
                alignment: .leading
            )
        ]
    )

    /// 3. Countdown (Small)
    public static let countdown = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111103")!,
        name: "Launch Countdown",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#F59E0B",
        background: .gradient("#1C1917", "#292524", direction: .topToBottom),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "event": "v1.0 Launch",
              "daysLeft": "{{countdown.2027-07-01}}",
              "progress": 0.72
            }
            """
        ),
        root: WidgetNode(
            type: .vstack,
            spacing: 8,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(
                            type: .badge,
                            text: "GOAL",
                            systemName: "flag.fill",
                            modifiers: WidgetNodeModifiers(
                                padding: 5,
                                background: "#451A03",
                                foregroundHex: "#FBBF24",
                                cornerRadius: 6,
                                font: .size(10),
                                weight: .bold
                            )
                        ),
                        WidgetNode(type: .spacer)
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .text,
                    text: "{{daysLeft}}d",
                    modifiers: WidgetNodeModifiers(
                        foregroundHex: "#FEF3C7",
                        font: .size(36),
                        weight: .heavy,
                        design: .rounded,
                        monospacedDigit: true
                    )
                ),
                WidgetNode(
                    type: .text,
                    text: "{{event}}",
                    modifiers: WidgetNodeModifiers(
                        foregroundHex: "#D6D3D1",
                        font: .size(13),
                        weight: .medium,
                        lineLimit: 1
                    )
                ),
                WidgetNode(
                    type: .gauge,
                    label: "Readiness",
                    value: 0.72,
                    valueTemplate: "{{progress}}",
                    minValue: 0,
                    maxValue: 1,
                    gaugeStyle: .linear,
                    modifiers: WidgetNodeModifiers(foregroundHex: "#F59E0B")
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        ),
        familyLayouts: [
            .medium: hstackNode(
                [
                    vstackNode(
                        [
                            badgeNode("GOAL", systemName: "flag.fill", color: "#FBBF24", background: "#451A03", size: 10, weight: .bold, padding: 5, cornerRadius: 6),
                            WidgetNode(type: .spacer),
                            textNode("{{daysLeft}}d", size: 42, weight: .heavy, color: "#FEF3C7", design: .rounded, lineLimit: 1, monospacedDigit: true),
                            textNode("{{event}}", size: 14, weight: .semibold, color: "#D6D3D1", lineLimit: 1)
                        ],
                        spacing: 6,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    vstackNode(
                        [
                            gaugeNode(label: "Ready", value: 0.72, valueTemplate: "{{progress}}", minValue: 0, maxValue: 1, style: .circularCapacity, color: "#F59E0B"),
                            textNode("Readiness", size: 11, weight: .semibold, color: "#FDE68A")
                        ],
                        spacing: 6,
                        alignment: .center,
                        padding: 10,
                        background: "#FFFFFF0A",
                        cornerRadius: 14
                    )
                ],
                spacing: 12,
                padding: 16
            ),
            .accessoryCircular: gaugeNode(
                label: "Goal",
                value: 0.72,
                valueTemplate: "{{progress}}",
                minValue: 0,
                maxValue: 1,
                style: .circularCapacity,
                accentable: true
            ),
            .accessoryRectangular: vstackNode(
                [
                    textNode("{{event}}", size: 12, weight: .bold, lineLimit: 1, accentable: true),
                    textNode("{{daysLeft}} days left", size: 16, weight: .heavy, design: .rounded, lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 2,
                alignment: .leading
            )
        ]
    )

    /// 4. Sparkline Monitor (Medium)
    public static let sparklineMonitor = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111104")!,
        name: "Sparkline Monitor",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#A855F7",
        background: .gradient("#13111C", "#1E1B2E", direction: .leadingToTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "cluster": "us-east-prod",
              "latencyMs": "24ms",
              "series": [28, 26, 31, 24, 22, 27, 25, 21, 24, 23, 20, 24]
            }
            """
        ),
        root: WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 8,
                    children: [
                        WidgetNode(
                            type: .symbol,
                            systemName: "waveform.path.ecg",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#C084FC", font: .size(15))
                        ),
                        WidgetNode(
                            type: .text,
                            text: "{{cluster}}",
                            modifiers: WidgetNodeModifiers(
                                foregroundHex: "#F3E8FF",
                                font: .size(14),
                                weight: .semibold,
                                design: .monospaced
                            )
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .text,
                            text: "{{latencyMs}}",
                            modifiers: WidgetNodeModifiers(
                                foregroundHex: "#C084FC",
                                font: .size(18),
                                weight: .bold,
                                design: .monospaced,
                                monospacedDigit: true
                            )
                        )
                    ]
                ),
                WidgetNode(
                    type: .sparkline,
                    values: [28, 26, 31, 24, 22, 27, 25, 21, 24, 23, 20, 24],
                    valuesKey: "series",
                    modifiers: WidgetNodeModifiers(
                        foregroundHex: "#A855F7",
                        frame: WidgetFrame(height: 68)
                    )
                ),
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(
                            type: .text,
                            text: "p95 latency · last 12 samples",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#9CA3AF", font: .size(11))
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .text,
                            text: "{{date.time}}",
                            modifiers: WidgetNodeModifiers(
                                foregroundHex: "#9CA3AF",
                                font: .size(11),
                                design: .monospaced,
                                monospacedDigit: true
                            )
                        )
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("waveform.path.ecg", size: 13, color: "#C084FC"),
                            textNode("{{cluster}}", size: 11, weight: .semibold, color: "#F3E8FF", design: .monospaced, lineLimit: 1),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 5
                    ),
                    textNode("{{latencyMs}}", size: 28, weight: .bold, color: "#C084FC", design: .monospaced, lineLimit: 1, monospacedDigit: true),
                    sparklineNode(valuesKey: "series", color: "#A855F7", height: 48),
                    textNode("p95 · {{date.time}}", size: 10, color: "#9CA3AF", design: .monospaced, monospacedDigit: true)
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("waveform.path.ecg", size: 16, color: "#C084FC"),
                            textNode("{{cluster}}", size: 16, weight: .bold, color: "#F3E8FF", design: .monospaced),
                            WidgetNode(type: .spacer),
                            badgeNode("{{latencyMs}}", color: "#F3E8FF", background: "#581C87", size: 13, weight: .bold, padding: 6, cornerRadius: 8)
                        ],
                        spacing: 8
                    ),
                    chartNode(valuesKey: "series", chartType: .area, showAxes: true, color: "#A855F7", height: 170, frameMaxWidth: "infinity"),
                    hstackNode(
                        [
                            textNode("p95 latency · last 12 samples", size: 12, color: "#9CA3AF"),
                            WidgetNode(type: .spacer),
                            textNode("Updated {{date.time}}", size: 12, color: "#C084FC", design: .monospaced, monospacedDigit: true)
                        ],
                        spacing: 6
                    )
                ],
                spacing: 12,
                alignment: .leading,
                padding: 18
            )
        ]
    )

    /// 5. Daily Focus (Large)
    public static let dailyFocus = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111105")!,
        name: "Daily Focus",
        family: .large,
        refreshMinutes: 60,
        accentHex: "#EC4899",
        background: .gradient("#18181B", "#27272A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "task1": "Ship FichaCore Swift Package",
              "task2": "Review WidgetKit Timeline",
              "task3": "Publish Open Source Repo",
              "completion": 0.67
            }
            """
        ),
        root: WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(
                                    type: .text,
                                    text: "DAILY FOCUS",
                                    modifiers: WidgetNodeModifiers(
                                        foregroundHex: "#F472B6",
                                        font: .size(11),
                                        weight: .bold
                                    )
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{date.weekday}}, {{date.short}}",
                                    modifiers: WidgetNodeModifiers(
                                        foregroundHex: "#FAFAFA",
                                        font: .size(20),
                                        weight: .bold,
                                        design: .rounded
                                    )
                                )
                            ]
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .symbol,
                            systemName: "sparkles",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899", font: .size(22))
                        )
                    ]
                ),
                WidgetNode(type: .divider),
                WidgetNode(
                    type: .vstack,
                    spacing: 10,
                    alignment: .leading,
                    children: [
                        WidgetNode(
                            type: .hstack,
                            spacing: 10,
                            children: [
                                WidgetNode(
                                    type: .symbol,
                                    systemName: "checkmark.circle.fill",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899", font: .size(16))
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{task1}}",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#F4F4F5", font: .size(15), weight: .medium)
                                )
                            ]
                        ),
                        WidgetNode(
                            type: .hstack,
                            spacing: 10,
                            children: [
                                WidgetNode(
                                    type: .symbol,
                                    systemName: "checkmark.circle.fill",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899", font: .size(16))
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{task2}}",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#F4F4F5", font: .size(15), weight: .medium)
                                )
                            ]
                        ),
                        WidgetNode(
                            type: .hstack,
                            spacing: 10,
                            children: [
                                WidgetNode(
                                    type: .symbol,
                                    systemName: "circle",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#71717A", font: .size(16))
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{task3}}",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#D4D4D8", font: .size(15), weight: .regular)
                                )
                            ]
                        )
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .gauge,
                    label: "Daily Progress",
                    value: 0.67,
                    valueTemplate: "{{completion}}",
                    minValue: 0,
                    maxValue: 1,
                    gaugeStyle: .linear,
                    modifiers: WidgetNodeModifiers(foregroundHex: "#EC4899")
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 18)
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("FOCUS", size: 10, weight: .bold, color: "#F472B6"),
                            WidgetNode(type: .spacer),
                            symbolNode("sparkles", size: 13, color: "#EC4899")
                        ],
                        spacing: 4
                    ),
                    textNode("• {{task1}}", size: 12, weight: .semibold, color: "#F4F4F5", lineLimit: 1),
                    textNode("• {{task2}}", size: 12, weight: .medium, color: "#E4E4E7", lineLimit: 1),
                    WidgetNode(type: .spacer),
                    gaugeNode(label: "Progress", value: 0.67, valueTemplate: "{{completion}}", minValue: 0, maxValue: 1, style: .linear, color: "#EC4899")
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            ),
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("DAILY FOCUS · {{date.short}}", size: 11, weight: .bold, color: "#F472B6"),
                            WidgetNode(type: .spacer),
                            symbolNode("sparkles", size: 15, color: "#EC4899")
                        ],
                        spacing: 6
                    ),
                    textNode("✓ {{task1}}", size: 13, weight: .semibold, color: "#F4F4F5", lineLimit: 1),
                    textNode("✓ {{task2}}", size: 13, weight: .medium, color: "#E4E4E7", lineLimit: 1),
                    textNode("○ {{task3}}", size: 13, weight: .regular, color: "#A1A1AA", lineLimit: 1),
                    gaugeNode(label: "Daily Progress", value: 0.67, valueTemplate: "{{completion}}", minValue: 0, maxValue: 1, style: .linear, color: "#EC4899")
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            )
        ]
    )

    /// 6. Interactive Habit Counter (Medium) — AppIntent button & toggle state
    public static let interactiveHabitCounter = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111106")!,
        name: "Interactive Habit Counter (Hydration)",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#22D3EE",
        background: .gradient("#082F49", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "habit": "Hydration",
              "goal": 8
            }
            """
        ),
        root: WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 8,
                    children: [
                        WidgetNode(
                            type: .symbol,
                            systemName: "drop.fill",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#22D3EE", font: .size(16))
                        ),
                        WidgetNode(
                            type: .text,
                            text: "{{habit}}",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#F8FAFC", font: .size(16), weight: .semibold)
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .toggle,
                            systemName: "bell.fill",
                            label: "Remind",
                            stateKey: "hydration_remind",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#CBD5E1", font: .size(12))
                        )
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .hstack,
                    spacing: 12,
                    children: [
                        WidgetNode(
                            type: .text,
                            text: "{{state.water_cups | 0}} / {{goal}} cups",
                            modifiers: WidgetNodeModifiers(
                                foregroundHex: "#F8FAFC",
                                font: .size(24),
                                weight: .bold,
                                design: .rounded,
                                monospacedDigit: true
                            )
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .button,
                            systemName: "minus",
                            label: "",
                            action: WidgetNodeAction(type: .incrementState, stateKey: "water_cups", delta: -1),
                            modifiers: WidgetNodeModifiers(
                                padding: 8,
                                background: "#1E293B",
                                foregroundHex: "#94A3B8",
                                cornerRadius: 10,
                                font: .size(14),
                                weight: .bold
                            )
                        ),
                        WidgetNode(
                            type: .button,
                            systemName: "plus",
                            label: "Add",
                            action: WidgetNodeAction(type: .incrementState, stateKey: "water_cups", delta: 1),
                            modifiers: WidgetNodeModifiers(
                                padding: 8,
                                background: "#0EA5E9",
                                foregroundHex: "#FFFFFF",
                                cornerRadius: 10,
                                font: .size(14),
                                weight: .bold
                            )
                        )
                    ]
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("drop.fill", size: 14, color: "#22D3EE"),
                            textNode("{{habit}}", size: 13, weight: .semibold, color: "#F8FAFC", lineLimit: 1),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 6
                    ),
                    textNode("{{state.water_cups | 0}} / {{goal}}", size: 30, weight: .bold, color: "#F8FAFC", design: .rounded, lineLimit: 1, monospacedDigit: true),
                    WidgetNode(type: .spacer),
                    hstackNode(
                        [
                            buttonNode(symbol: "minus", label: "", action: WidgetNodeAction(type: .incrementState, stateKey: "water_cups", delta: -1), color: "#94A3B8", background: "#1E293B", padding: 7, cornerRadius: 9, size: 12),
                            buttonNode(symbol: "plus", label: "Cup", action: WidgetNodeAction(type: .incrementState, stateKey: "water_cups", delta: 1), color: "#FFFFFF", background: "#0EA5E9", padding: 7, cornerRadius: 9, size: 12)
                        ],
                        spacing: 6
                    )
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            ),
            .accessoryCircular: gaugeNode(
                label: "Cups",
                valueTemplate: "{{state.water_cups | 0}}",
                minValue: 0,
                maxValue: 8,
                style: .circularCapacity,
                accentable: true
            )
        ]
    )

    /// 7. Lock Screen Focus Timer (Accessory Rectangular + Circular/Inline variants)
    public static let lockScreenFocus = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111107")!,
        name: "Lock Screen Focus",
        family: .accessoryRectangular,
        refreshMinutes: 15,
        accentHex: "#F59E0B",
        background: .system,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "session": "Deep Work",
              "endsAt": "today 23:59"
            }
            """
        ),
        root: WidgetNode(
            type: .vstack,
            spacing: 2,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 4,
                    children: [
                        WidgetNode(
                            type: .symbol,
                            systemName: "timer",
                            modifiers: WidgetNodeModifiers(font: .size(12), weight: .semibold, accentable: true)
                        ),
                        WidgetNode(
                            type: .text,
                            text: "{{session}}",
                            modifiers: WidgetNodeModifiers(font: .style("caption"), weight: .semibold, lineLimit: 1, accentable: true)
                        )
                    ]
                ),
                WidgetNode(
                    type: .liveDate,
                    targetDate: "{{endsAt}}",
                    dateStyle: .timer,
                    modifiers: WidgetNodeModifiers(
                        font: .size(22),
                        weight: .bold,
                        design: .rounded,
                        lineLimit: 1,
                        accentable: true
                    )
                )
            ]
        ),
        familyLayouts: [
            .accessoryCircular: WidgetNode(
                type: .zstack,
                children: [
                    WidgetNode(
                        type: .shape,
                        shapeKind: .circle,
                        modifiers: WidgetNodeModifiers(foregroundHex: "#FFFFFF", opacity: 0.18)
                    ),
                    WidgetNode(
                        type: .vstack,
                        spacing: 1,
                        children: [
                            WidgetNode(
                                type: .symbol,
                                systemName: "flame.fill",
                                modifiers: WidgetNodeModifiers(font: .size(14), accentable: true)
                            ),
                            WidgetNode(
                                type: .liveDate,
                                targetDate: "{{endsAt}}",
                                dateStyle: .timer,
                                modifiers: WidgetNodeModifiers(font: .size(10), weight: .bold, design: .rounded, lineLimit: 1)
                            )
                        ]
                    )
                ]
            ),
            .accessoryInline: WidgetNode(
                type: .hstack,
                spacing: 4,
                children: [
                    WidgetNode(type: .symbol, systemName: "timer"),
                    WidgetNode(type: .text, text: "{{session}}:"),
                    WidgetNode(type: .liveDate, targetDate: "{{endsAt}}", dateStyle: .timer)
                ]
            )
        ]
    )

    /// 8. Live Launch Countdown (Small) — Live ticking `Text(date, style: .relative)` + `widgetURL`
    public static let liveLaunchCountdown = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111108")!,
        name: "Live Launch Timer",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#A855F7",
        background: .gradient("#1E1B4B", "#3B0764", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "mission": "v2.0 Ship",
              "target": "2027-12-31T23:59:59Z"
            }
            """
        ),
        root: WidgetNode(
            type: .vstack,
            spacing: 6,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    spacing: 6,
                    children: [
                        WidgetNode(
                            type: .shape,
                            shapeKind: .circle,
                            modifiers: WidgetNodeModifiers(
                                foregroundHex: "#A855F7",
                                frame: WidgetFrame(width: 8, height: 8)
                            )
                        ),
                        WidgetNode(
                            type: .text,
                            text: "{{mission}}",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#E9D5FF", font: .size(13), weight: .semibold)
                        )
                    ]
                ),
                WidgetNode(type: .spacer),
                WidgetNode(
                    type: .liveDate,
                    targetDate: "{{target}}",
                    dateStyle: .relative,
                    modifiers: WidgetNodeModifiers(
                        foregroundHex: "#FFFFFF",
                        font: .size(22),
                        weight: .bold,
                        design: .rounded,
                        lineLimit: 2,
                        monospacedDigit: true
                    )
                ),
                WidgetNode(
                    type: .text,
                    text: "Live WidgetKit timer",
                    modifiers: WidgetNodeModifiers(foregroundHex: "#C084FC", font: .size(11), weight: .medium)
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 14)
        ),
        familyLayouts: [
            .medium: hstackNode(
                [
                    vstackNode(
                        [
                            badgeNode("LIVE TIMER", systemName: "bolt.fill", color: "#E9D5FF", background: "#581C87", size: 10, weight: .bold, padding: 5, cornerRadius: 6),
                            textNode("{{mission}}", size: 18, weight: .bold, color: "#FFFFFF", lineLimit: 1),
                            liveDateNode(target: "{{target}}", style: .relative, size: 24, weight: .heavy, color: "#E9D5FF", design: .rounded, lineLimit: 1, monospacedDigit: true)
                        ],
                        spacing: 6,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    gaugeNode(label: "Year", valueTemplate: "{{date.yearProgress}}", minValue: 0, maxValue: 1, style: .circularCapacity, color: "#A855F7")
                ],
                spacing: 12,
                padding: 16
            ),
            .accessoryRectangular: vstackNode(
                [
                    textNode("{{mission}}", size: 12, weight: .bold, lineLimit: 1, accentable: true),
                    liveDateNode(target: "{{target}}", style: .relative, size: 15, weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 2,
                alignment: .leading
            ),
            .accessoryInline: hstackNode(
                [
                    symbolNode("timer", size: 11, accentable: true),
                    textNode("{{mission}} ·", size: 12, weight: .semibold, accentable: true),
                    liveDateNode(target: "{{target}}", style: .relative, size: 12, weight: .bold, monospacedDigit: true)
                ],
                spacing: 4
            )
        ],
        widgetURL: "ficha://widget/launch-timer",
        relevance: WidgetRelevance(score: 75, durationMinutes: 120)
    )

    /// 9. Weekly Metrics Chart & Grid (Large + ExtraLarge) — Charts, Grid, Multi-entry & Relevance
    public static let weeklyMetricsChart = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111109")!,
        name: "Weekly Metrics & Grid",
        family: .large,
        refreshMinutes: 30,
        accentHex: "#34D399",
        background: .solid("#09090B"),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "title": "Weekly Throughput",
              "total": "18.4k",
              "p95": "42ms",
              "errors": "0.02%",
              "days": ["M", "T", "W", "T", "F", "S", "S"],
              "counts": [2100, 2450, 2300, 2900, 3150, 2600, 2900]
            }
            """
        ),
        root: WidgetNode(
            type: .vstack,
            spacing: 12,
            alignment: .leading,
            children: [
                WidgetNode(
                    type: .hstack,
                    children: [
                        WidgetNode(
                            type: .text,
                            text: "{{title}}",
                            modifiers: WidgetNodeModifiers(foregroundHex: "#FAFAFA", font: .size(16), weight: .bold)
                        ),
                        WidgetNode(type: .spacer),
                        WidgetNode(
                            type: .badge,
                            text: "Live",
                            systemName: "waveform.path.ecg",
                            modifiers: WidgetNodeModifiers(
                                padding: 5,
                                background: "#064E3B",
                                foregroundHex: "#34D399",
                                cornerRadius: 8,
                                font: .size(11),
                                weight: .semibold
                            )
                        )
                    ]
                ),
                WidgetNode(
                    type: .chart,
                    valuesKey: "counts",
                    chartType: .bar,
                    labelsKey: "days",
                    showAxes: true,
                    modifiers: WidgetNodeModifiers(
                        foregroundHex: "#34D399",
                        frame: WidgetFrame(height: 150, maxWidth: "infinity")
                    )
                ),
                WidgetNode(
                    type: .grid,
                    spacing: 8,
                    children: [
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(
                                    type: .text,
                                    text: "TOTAL",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#71717A", font: .size(10), weight: .bold)
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{total}}",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#FAFAFA", font: .size(18), weight: .bold, design: .rounded, monospacedDigit: true)
                                )
                            ],
                            modifiers: WidgetNodeModifiers(
                                padding: 10,
                                background: "#18181B",
                                cornerRadius: 10,
                                frame: WidgetFrame(maxWidth: "infinity")
                            )
                        ),
                        WidgetNode(
                            type: .vstack,
                            spacing: 2,
                            alignment: .leading,
                            children: [
                                WidgetNode(
                                    type: .text,
                                    text: "P95 LATENCY",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#71717A", font: .size(10), weight: .bold)
                                ),
                                WidgetNode(
                                    type: .text,
                                    text: "{{p95}}",
                                    modifiers: WidgetNodeModifiers(foregroundHex: "#34D399", font: .size(18), weight: .bold, design: .rounded, monospacedDigit: true)
                                )
                            ],
                            modifiers: WidgetNodeModifiers(
                                padding: 10,
                                background: "#18181B",
                                cornerRadius: 10,
                                frame: WidgetFrame(maxWidth: "infinity")
                            )
                        )
                    ],
                    columns: 2
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    textNode("{{title}}", size: 13, weight: .bold, color: "#FAFAFA", lineLimit: 1),
                    chartNode(valuesKey: "counts", chartType: .bar, labelsKey: "days", showAxes: false, color: "#34D399", height: 64, frameMaxWidth: "infinity"),
                    textNode("Total {{total}}", size: 12, weight: .bold, color: "#FAFAFA", lineLimit: 1, monospacedDigit: true),
                    textNode("P95 {{p95}}", size: 11, weight: .semibold, color: "#34D399", lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 5,
                alignment: .leading,
                padding: 12
            ),
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("{{title}}", size: 14, weight: .bold, color: "#FAFAFA"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{total}}", systemName: "waveform.path.ecg", color: "#34D399", background: "#064E3B", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 6
                    ),
                    chartNode(
                        valuesKey: "counts",
                        chartType: .bar,
                        labelsKey: "days",
                        showAxes: true,
                        color: "#34D399",
                        height: 82,
                        frameMaxWidth: "infinity"
                    ),
                    hstackNode(
                        [
                            textNode("P95 {{p95}}", size: 11, weight: .semibold, color: "#34D399", monospacedDigit: true),
                            WidgetNode(type: .spacer),
                            textNode("Errors {{errors}}", size: 11, weight: .medium, color: "#94A3B8", monospacedDigit: true)
                        ],
                        spacing: 6
                    )
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            ),
            .extraLarge: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("{{title}}", size: 20, weight: .bold, color: "#FAFAFA"),
                            WidgetNode(type: .spacer),
                            badgeNode("Live", systemName: "waveform.path.ecg", color: "#34D399", background: "#064E3B", size: 12, padding: 6, cornerRadius: 8)
                        ],
                        spacing: 8
                    ),
                    hstackNode(
                        [
                            chartNode(
                                valuesKey: "counts",
                                chartType: .bar,
                                labelsKey: "days",
                                showAxes: true,
                                color: "#34D399",
                                height: 260,
                                frameMaxWidth: "infinity"
                            ),
                            vstackNode(
                                [
                                    allocationTile(label: "TOTAL", value: "{{total}}", color: "#71717A", background: "#18181B"),
                                    allocationTile(label: "P95 LATENCY", value: "{{p95}}", color: "#34D399", background: "#18181B"),
                                    allocationTile(label: "ERROR RATE", value: "{{errors}}", color: "#38BDF8", background: "#18181B")
                                ],
                                spacing: 10,
                                alignment: .leading,
                                frame: WidgetFrame(width: 190)
                            )
                        ],
                        spacing: 16,
                        alignment: .top
                    )
                ],
                spacing: 14,
                alignment: .leading,
                padding: 20
            )
        ],
        relevance: WidgetRelevance(score: 85, durationMinutes: 60)
    )
}
