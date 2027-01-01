import Foundation

/// Developer, weather, finance, quotes/notes/photos, and Lock Screen presets (22–33).
extension FichaPresets {
    // MARK: - Developer & API Dashboards

    /// 22. GitHub Repo Pulse (Medium)
    public static let githubRepoPulse = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111122")!,
        name: "GitHub Repo Pulse",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#A78BFA",
        background: .gradient("#111827", "#1F2937", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            url: "https://api.github.com/repos/andrew-bierman/ficha",
            sampleJSON: """
            {
              "repo": "andrew-bierman/ficha",
              "stars": 128,
              "issues": 7,
              "forks": 18,
              "language": "Swift",
              "starsTrend": [104, 108, 111, 115, 118, 122, 125, 128]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("chevron.left.forwardslash.chevron.right", size: 13, color: "#C4B5FD"),
                        textNode("{{repo}}", size: 12, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        badgeNode("{{language}}", systemName: "swift", color: "#EDE9FE", background: "#4C1D95", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 6
                ),
                gridNode(
                    [
                        metricColumn(label: "STARS", value: "{{stars}}", color: "#FACC15"),
                        metricColumn(label: "OPEN ISSUES", value: "{{issues}}", color: "#FB7185"),
                        metricColumn(label: "FORKS", value: "{{forks}}", color: "#38BDF8")
                    ],
                    columns: 3,
                    spacing: 8,
                    alignment: .leading,
                    padding: 8,
                    background: "#FFFFFF08",
                    cornerRadius: 10
                ),
                sparklineNode(valuesKey: "starsTrend", color: "#A78BFA", height: 32),
                hstackNode(
                    [
                        symbolNode("star.fill", size: 10, color: "#FACC15"),
                        textNode("Star history · last 8 weeks", size: 10, weight: .medium, color: "#94A3B8"),
                        WidgetNode(type: .spacer),
                        liveDateNode(style: .time, size: 10, weight: .semibold, color: "#C4B5FD", monospacedDigit: true)
                    ],
                    spacing: 4
                )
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
                            symbolNode("chevron.left.forwardslash.chevron.right", size: 12, color: "#C4B5FD"),
                            badgeNode("{{language}}", color: "#EDE9FE", background: "#4C1D95", size: 9, padding: 3, cornerRadius: 5),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 5
                    ),
                    textNode("{{stars}} ★", size: 28, weight: .bold, color: "#FACC15", design: .rounded, lineLimit: 1, monospacedDigit: true),
                    sparklineNode(valuesKey: "starsTrend", color: "#A78BFA", height: 36),
                    textNode("{{issues}} issues · {{forks}} forks", size: 10, weight: .medium, color: "#94A3B8", lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("chevron.left.forwardslash.chevron.right", size: 15, color: "#C4B5FD"),
                            textNode("{{repo}}", size: 16, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                            WidgetNode(type: .spacer),
                            badgeNode("{{language}}", systemName: "swift", color: "#EDE9FE", background: "#4C1D95", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 8
                    ),
                    gridNode(
                        [
                            metricColumn(label: "STARS", value: "{{stars}}", color: "#FACC15"),
                            metricColumn(label: "OPEN ISSUES", value: "{{issues}}", color: "#FB7185"),
                            metricColumn(label: "FORKS", value: "{{forks}}", color: "#38BDF8")
                        ],
                        columns: 3,
                        spacing: 10,
                        alignment: .leading,
                        padding: 12,
                        background: "#FFFFFF08",
                        cornerRadius: 12
                    ),
                    chartNode(valuesKey: "starsTrend", chartType: .area, showAxes: true, color: "#A78BFA", height: 155, frameMaxWidth: "infinity"),
                    hstackNode(
                        [
                            symbolNode("star.fill", size: 11, color: "#FACC15"),
                            textNode("Star trajectory · last 8 weeks", size: 11, weight: .medium, color: "#94A3B8"),
                            WidgetNode(type: .spacer),
                            liveDateNode(style: .time, size: 11, weight: .semibold, color: "#C4B5FD", monospacedDigit: true)
                        ],
                        spacing: 5
                    )
                ],
                spacing: 12,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    /// 23. Service Status & Deploy Board (Large)
    public static let serviceStatusDeployBoard = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111123")!,
        name: "Service Status & Deploy Board",
        family: .large,
        refreshMinutes: 15,
        accentHex: "#34D399",
        background: .gradient("#022C22", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            url: "https://status.example.com/api/services",
            sampleJSON: """
            {
              "statusSummary": "All Systems Operational",
              "statusColor": "#34D399",
              "service1": "API Gateway",
              "service2": "Web App",
              "service3": "Database",
              "service4": "Deploy Pipeline",
              "state1": "Operational",
              "state2": "Operational",
              "state3": "Degraded",
              "state4": "Operational",
              "deployStatus": "v1.4.0 · healthy",
              "uptimeTrend": [99.7, 99.8, 99.6, 99.9, 99.95, 99.9, 100]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("waveform.path.ecg", size: 16, color: "#34D399"),
                        vstackNode(
                            [
                                textNode("{{statusSummary}}", size: 15, weight: .bold, color: "#ECFDF5", lineLimit: 1),
                                textNode("Live service health", size: 10, weight: .medium, color: "#6EE7B7")
                            ],
                            spacing: 0,
                            alignment: .leading
                        ),
                        WidgetNode(type: .spacer),
                        buttonNode(
                            symbol: "arrow.clockwise",
                            label: "Refresh",
                            action: WidgetNodeAction(type: .refresh),
                            color: "#F0FDF4",
                            background: "#065F46",
                            padding: 7,
                            cornerRadius: 9,
                            size: 11
                        )
                    ],
                    spacing: 9
                ),
                statusRow(name: "{{service1}}", stateTemplate: "{{state1}}", badgeColor: "#052E16", badgeBackground: "#34D399"),
                statusRow(name: "{{service2}}", stateTemplate: "{{state2}}", badgeColor: "#052E16", badgeBackground: "#34D399"),
                statusRow(name: "{{service3}}", stateTemplate: "{{state3}}", badgeColor: "#451A03", badgeBackground: "#FBBF24"),
                statusRow(name: "{{service4}}", stateTemplate: "{{state4}}", badgeColor: "#052E16", badgeBackground: "#34D399"),
                vstackNode(
                    [
                        hstackNode(
                            [
                                textNode("7-DAY UPTIME", size: 10, weight: .black, color: "#A7F3D0"),
                                WidgetNode(type: .spacer),
                                textNode("{{deployStatus}}", size: 10, weight: .semibold, color: "#D1FAE5")
                            ],
                            spacing: 6
                        ),
                        sparklineNode(valuesKey: "uptimeTrend", color: "#34D399", height: 56)
                    ],
                    spacing: 5,
                    alignment: .leading,
                    padding: 9,
                    background: "#FFFFFF08",
                    cornerRadius: 10
                )
            ],
            spacing: 8,
            alignment: .leading,
            padding: 16
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("waveform.path.ecg", size: 13, color: "#34D399"),
                            textNode("STATUS", size: 10, weight: .black, color: "#6EE7B7"),
                            WidgetNode(type: .spacer),
                            buttonNode(symbol: "arrow.clockwise", label: "", action: WidgetNodeAction(type: .refresh), color: "#F0FDF4", background: "#065F46", padding: 5, cornerRadius: 7, size: 10)
                        ],
                        spacing: 5
                    ),
                    textNode("{{statusSummary}}", size: 14, weight: .bold, color: "#ECFDF5", lineLimit: 2),
                    sparklineNode(valuesKey: "uptimeTrend", color: "#34D399", height: 34),
                    textNode("{{deployStatus}}", size: 10, weight: .semibold, color: "#A7F3D0", lineLimit: 1)
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            ),
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("waveform.path.ecg", size: 14, color: "#34D399"),
                            textNode("{{statusSummary}}", size: 13, weight: .bold, color: "#ECFDF5", lineLimit: 1),
                            WidgetNode(type: .spacer),
                            badgeNode("{{deployStatus}}", color: "#052E16", background: "#34D399", size: 10, padding: 4, cornerRadius: 6)
                        ],
                        spacing: 6
                    ),
                    gridNode(
                        [
                            statusRow(name: "{{service1}}", stateTemplate: "{{state1}}", badgeColor: "#052E16", badgeBackground: "#34D399"),
                            statusRow(name: "{{service2}}", stateTemplate: "{{state2}}", badgeColor: "#052E16", badgeBackground: "#34D399"),
                            statusRow(name: "{{service3}}", stateTemplate: "{{state3}}", badgeColor: "#451A03", badgeBackground: "#FBBF24"),
                            statusRow(name: "{{service4}}", stateTemplate: "{{state4}}", badgeColor: "#052E16", badgeBackground: "#34D399")
                        ],
                        columns: 2,
                        spacing: 6
                    )
                ],
                spacing: 8,
                alignment: .leading,
                padding: 14
            ),
            .extraLarge: hstackNode(
                [
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("waveform.path.ecg", size: 18, color: "#34D399"),
                                    textNode("{{statusSummary}}", size: 18, weight: .bold, color: "#ECFDF5"),
                                    WidgetNode(type: .spacer)
                                ],
                                spacing: 8
                            ),
                            statusRow(name: "{{service1}}", stateTemplate: "{{state1}}", badgeColor: "#052E16", badgeBackground: "#34D399"),
                            statusRow(name: "{{service2}}", stateTemplate: "{{state2}}", badgeColor: "#052E16", badgeBackground: "#34D399"),
                            statusRow(name: "{{service3}}", stateTemplate: "{{state3}}", badgeColor: "#451A03", badgeBackground: "#FBBF24"),
                            statusRow(name: "{{service4}}", stateTemplate: "{{state4}}", badgeColor: "#052E16", badgeBackground: "#34D399")
                        ],
                        spacing: 10,
                        alignment: .leading,
                        frame: WidgetFrame(maxWidth: "infinity")
                    ),
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    textNode("7-DAY UPTIME", size: 12, weight: .black, color: "#A7F3D0"),
                                    WidgetNode(type: .spacer),
                                    badgeNode("{{deployStatus}}", color: "#052E16", background: "#34D399", size: 11, padding: 5, cornerRadius: 7)
                                ],
                                spacing: 8
                            ),
                            chartNode(valuesKey: "uptimeTrend", chartType: .area, showAxes: true, color: "#34D399", height: 220, frameMaxWidth: "infinity")
                        ],
                        spacing: 10,
                        alignment: .leading,
                        padding: 14,
                        background: "#FFFFFF08",
                        cornerRadius: 14,
                        frame: WidgetFrame(maxWidth: "infinity")
                    )
                ],
                spacing: 16,
                padding: 18
            )
        ]
    )

    // MARK: - Weather & Environment

    /// 24. Live Weather Card (Small + Medium familyLayouts)
    public static let liveWeatherCard = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111124")!,
        name: "Live Weather Card",
        family: .small,
        refreshMinutes: 30,
        accentHex: "#38BDF8",
        background: .gradient("#0C4A6E", "#075985", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            url: "https://api.open-meteo.com/v1/forecast?latitude=37.7749&longitude=-122.4194&current=temperature_2m,weather_code,apparent_temperature,relative_humidity_2m,wind_speed_10m&daily=temperature_2m_max,temperature_2m_min&timezone=auto",
            sampleJSON: """
            {
              "city": "San Francisco",
              "temp": "64°",
              "condition": "Partly Cloudy",
              "high": "68°",
              "low": "54°",
              "feels": "63°",
              "humidity": "72%",
              "wind": "9 mph"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("cloud.sun.fill", size: 13, color: "#FDE68A"),
                        textNode("{{city}}", size: 12, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                        WidgetNode(type: .spacer)
                    ],
                    spacing: 5
                ),
                WidgetNode(type: .spacer),
                textNode(
                    "{{temp}}",
                    size: 36,
                    weight: .black,
                    color: "#FFFFFF",
                    design: .rounded,
                    lineLimit: 1,
                    monospacedDigit: true
                ),
                textNode("{{condition}}", size: 11, weight: .semibold, color: "#BAE6FD", lineLimit: 1),
                hstackNode(
                    [
                        textNode("H {{high}}", size: 11, weight: .bold, color: "#E0F2FE", monospacedDigit: true),
                        textNode("L {{low}}", size: 11, weight: .bold, color: "#BAE6FD", monospacedDigit: true),
                        WidgetNode(type: .spacer),
                        symbolNode("wind", size: 10, color: "#7DD3FC"),
                        textNode("{{wind}}", size: 10, weight: .medium, color: "#E0F2FE", lineLimit: 1)
                    ],
                    spacing: 6
                )
            ],
            spacing: 4,
            alignment: .leading,
            padding: 13
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("cloud.sun.fill", size: 17, color: "#FDE68A"),
                            vstackNode(
                                [
                                    textNode("{{city}}", size: 15, weight: .bold, color: "#F8FAFC"),
                                    textNode("{{condition}}", size: 11, weight: .medium, color: "#BAE6FD")
                                ],
                                spacing: 0,
                                alignment: .leading
                            ),
                            WidgetNode(type: .spacer),
                            textNode(
                                "{{temp}}",
                                size: 42,
                                weight: .black,
                                color: "#FFFFFF",
                                design: .rounded,
                                lineLimit: 1,
                                monospacedDigit: true
                            )
                        ],
                        spacing: 9
                    ),
                    hstackNode(
                        [
                            metricColumn(label: "HIGH / LOW", value: "{{high}} / {{low}}", color: "#7DD3FC"),
                            metricColumn(label: "FEELS LIKE", value: "{{feels}}", color: "#7DD3FC"),
                            metricColumn(label: "WIND", value: "{{wind}}", color: "#7DD3FC"),
                            metricColumn(label: "HUMIDITY", value: "{{humidity}}", color: "#7DD3FC")
                        ],
                        spacing: 10
                    ),
                    hstackNode(
                        [
                            symbolNode("location.fill", size: 10, color: "#7DD3FC"),
                            textNode("Updated {{date.time}}", size: 10, weight: .medium, color: "#BAE6FD", monospacedDigit: true)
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

    /// 25. Hourly Temperature Curve (Medium)
    public static let hourlyTemperatureCurve = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111125")!,
        name: "Hourly Temperature Curve",
        family: .medium,
        refreshMinutes: 30,
        accentHex: "#38BDF8",
        background: .gradient("#0F172A", "#164E63", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            url: "https://api.open-meteo.com/v1/forecast?latitude=37.7749&longitude=-122.4194&hourly=temperature_2m&timezone=auto",
            sampleJSON: """
            {
              "city": "San Francisco",
              "condition": "Partly Cloudy",
              "currentTemp": "64°",
              "high": "68°",
              "low": "54°",
              "hours": ["9A", "10A", "11A", "12P", "1P", "2P", "3P", "4P"],
              "temps": [58, 61, 63, 65, 66, 67, 66, 64]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("chart.xyaxis.line", size: 14, color: "#38BDF8"),
                        textNode("{{city}}", size: 14, weight: .bold, color: "#F8FAFC"),
                        WidgetNode(type: .spacer),
                        badgeNode("{{condition}}", systemName: "cloud.sun.fill", color: "#E0F2FE", background: "#075985", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 6
                ),
                hstackNode(
                    [
                        textNode(
                            "{{currentTemp}}",
                            size: 26,
                            weight: .black,
                            color: "#FFFFFF",
                            design: .rounded,
                            lineLimit: 1,
                            monospacedDigit: true
                        ),
                        textNode("H {{high}} · L {{low}}", size: 11, weight: .bold, color: "#BAE6FD", lineLimit: 1, monospacedDigit: true),
                        WidgetNode(type: .spacer),
                        textNode("Next 8h", size: 10, weight: .semibold, color: "#7DD3FC")
                    ],
                    spacing: 8
                ),
                chartNode(
                    valuesKey: "temps",
                    chartType: .area,
                    labelsKey: "hours",
                    showAxes: true,
                    color: "#38BDF8",
                    height: 58,
                    frameMaxWidth: "infinity"
                ),
                hstackNode(
                    [
                        textNode("{{hours.0}}", size: 9, weight: .medium, color: "#94A3B8"),
                        WidgetNode(type: .spacer),
                        textNode("Temperature °F", size: 9, weight: .medium, color: "#94A3B8"),
                        WidgetNode(type: .spacer),
                        textNode("{{hours.7}}", size: 9, weight: .medium, color: "#94A3B8")
                    ],
                    spacing: 4
                )
            ],
            spacing: 5,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("cloud.sun.fill", size: 12, color: "#38BDF8"),
                            textNode("{{city}}", size: 12, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 5
                    ),
                    textNode("{{currentTemp}}", size: 32, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                    sparklineNode(valuesKey: "temps", color: "#38BDF8", height: 38),
                    textNode("H {{high}} · L {{low}}", size: 10, weight: .bold, color: "#BAE6FD", monospacedDigit: true)
                ],
                spacing: 5,
                alignment: .leading,
                padding: 13
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("chart.xyaxis.line", size: 16, color: "#38BDF8"),
                            textNode("{{city}} · Hourly", size: 16, weight: .bold, color: "#F8FAFC"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{condition}}", systemName: "cloud.sun.fill", color: "#E0F2FE", background: "#075985", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 8
                    ),
                    hstackNode(
                        [
                            textNode("{{currentTemp}}", size: 42, weight: .black, color: "#FFFFFF", design: .rounded, monospacedDigit: true),
                            vstackNode(
                                [
                                    textNode("High {{high}}", size: 13, weight: .bold, color: "#E0F2FE", monospacedDigit: true),
                                    textNode("Low {{low}}", size: 13, weight: .semibold, color: "#7DD3FC", monospacedDigit: true)
                                ],
                                spacing: 2,
                                alignment: .leading
                            ),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 14
                    ),
                    chartNode(valuesKey: "temps", chartType: .area, labelsKey: "hours", showAxes: true, color: "#38BDF8", height: 175, frameMaxWidth: "infinity"),
                    hstackNode(
                        [
                            textNode("{{hours.0}} – {{hours.7}}", size: 11, weight: .medium, color: "#94A3B8"),
                            WidgetNode(type: .spacer),
                            textNode("Temperature °F", size: 11, weight: .semibold, color: "#7DD3FC")
                        ],
                        spacing: 6
                    )
                ],
                spacing: 10,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    /// 26. AQI & UV Index Monitor (Small)
    public static let aqiUVMonitor = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111126")!,
        name: "AQI & UV Index Monitor",
        family: .small,
        refreshMinutes: 30,
        accentHex: "#34D399",
        background: .gradient("#052E16", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            url: "https://air-quality-api.open-meteo.com/v1/air-quality?latitude=37.7749&longitude=-122.4194&current=us_aqi,uv_index",
            sampleJSON: """
            {
              "city": "San Francisco",
              "aqi": 42,
              "aqiLabel": "Good",
              "aqiProgress": 0.42,
              "uv": 6,
              "uvLabel": "High",
              "uvProgress": 0.6
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("wind", size: 13, color: "#34D399"),
                        textNode("{{city}}", size: 12, weight: .bold, color: "#ECFDF5", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        badgeNode("{{aqiLabel}}", color: "#052E16", background: "#34D399", size: 10, padding: 4, cornerRadius: 6)
                    ],
                    spacing: 5
                ),
                vstackNode(
                    [
                        hstackNode(
                            [
                                textNode("{{aqi}}", size: 20, weight: .black, color: "#FFFFFF", design: .rounded, monospacedDigit: true),
                                textNode("AQI", size: 10, weight: .bold, color: "#6EE7B7"),
                                WidgetNode(type: .spacer)
                            ],
                            spacing: 5
                        ),
                        gaugeNode(
                            label: "Air Quality",
                            valueTemplate: "{{aqiProgress}}",
                            style: .linear,
                            color: "#34D399",
                            frame: WidgetFrame(maxWidth: "infinity")
                        )
                    ],
                    spacing: 2,
                    alignment: .leading
                ),
                vstackNode(
                    [
                        hstackNode(
                            [
                                textNode("{{uv}}", size: 20, weight: .black, color: "#FFFFFF", design: .rounded, monospacedDigit: true),
                                textNode("UV", size: 10, weight: .bold, color: "#FDE68A"),
                                WidgetNode(type: .spacer),
                                badgeNode("{{uvLabel}}", systemName: "sun.max.fill", color: "#451A03", background: "#FBBF24", size: 9, padding: 3, cornerRadius: 5)
                            ],
                            spacing: 5
                        ),
                        gaugeNode(
                            label: "UV Index",
                            valueTemplate: "{{uvProgress}}",
                            style: .linear,
                            color: "#F59E0B",
                            frame: WidgetFrame(maxWidth: "infinity")
                        )
                    ],
                    spacing: 2,
                    alignment: .leading
                ),
                hstackNode(
                    [
                        symbolNode("leaf.fill", size: 9, color: "#34D399"),
                        textNode("Air & UV", size: 9, weight: .medium, color: "#A7F3D0"),
                        WidgetNode(type: .spacer),
                        textNode("{{date.short}}", size: 9, weight: .semibold, color: "#6EE7B7")
                    ],
                    spacing: 3
                )
            ],
            spacing: 5,
            alignment: .leading,
            padding: 12
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("{{city}}", size: 12, weight: .bold, color: "#ECFDF5", lineLimit: 1),
                            WidgetNode(type: .spacer),
                            badgeNode("{{aqiLabel}}", color: "#052E16", background: "#34D399", size: 10, padding: 3, cornerRadius: 6)
                        ],
                        spacing: 5
                    ),
                    textNode("{{aqi}} AQI", size: 20, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                    gaugeNode(label: "Air Quality", valueTemplate: "{{aqiProgress}}", style: .linear, color: "#34D399", frame: WidgetFrame(maxWidth: "infinity")),
                    textNode("UV {{uv}} · {{uvLabel}}", size: 13, weight: .bold, color: "#FDE68A", lineLimit: 1, monospacedDigit: true),
                    gaugeNode(label: "UV Index", valueTemplate: "{{uvProgress}}", style: .linear, color: "#F59E0B", frame: WidgetFrame(maxWidth: "infinity"))
                ],
                spacing: 4,
                alignment: .leading,
                padding: 12
            ),
            .medium: hstackNode(
                [
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("wind", size: 14, color: "#34D399"),
                                    textNode("{{city}}", size: 13, weight: .bold, color: "#ECFDF5", lineLimit: 1),
                                    WidgetNode(type: .spacer),
                                    badgeNode("{{aqiLabel}}", color: "#052E16", background: "#34D399", size: 10, padding: 4, cornerRadius: 6)
                                ],
                                spacing: 6
                            ),
                            hstackNode(
                                [
                                    gaugeNode(label: "AQI", valueTemplate: "{{aqiProgress}}", style: .circularCapacity, color: "#34D399"),
                                    vstackNode(
                                        [
                                            textNode("{{aqi}} AQI", size: 22, weight: .black, color: "#FFFFFF", design: .rounded, monospacedDigit: true),
                                            textNode("Air Quality", size: 11, color: "#A7F3D0")
                                        ],
                                        spacing: 2,
                                        alignment: .leading
                                    )
                                ],
                                spacing: 10
                            )
                        ],
                        spacing: 8,
                        alignment: .leading,
                        padding: 10,
                        background: "#FFFFFF0A",
                        cornerRadius: 14,
                        frame: WidgetFrame(maxWidth: "infinity")
                    ),
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("sun.max.fill", size: 14, color: "#FBBF24"),
                                    textNode("UV INDEX", size: 11, weight: .bold, color: "#FDE68A"),
                                    WidgetNode(type: .spacer),
                                    badgeNode("{{uvLabel}}", color: "#451A03", background: "#FBBF24", size: 10, padding: 4, cornerRadius: 6)
                                ],
                                spacing: 6
                            ),
                            textNode("{{uv}}", size: 28, weight: .black, color: "#FFFFFF", design: .rounded, monospacedDigit: true),
                            gaugeNode(label: "UV Level", valueTemplate: "{{uvProgress}}", style: .linear, color: "#F59E0B")
                        ],
                        spacing: 6,
                        alignment: .leading,
                        padding: 10,
                        background: "#FFFFFF0A",
                        cornerRadius: 14,
                        frame: WidgetFrame(maxWidth: "infinity")
                    )
                ],
                spacing: 10,
                padding: 14
            ),
            .accessoryCircular: gaugeNode(
                label: "AQI",
                valueTemplate: "{{aqiProgress}}",
                style: .circularCapacity,
                accentable: true
            ),
            .accessoryRectangular: vstackNode(
                [
                    textNode("{{city}} · AQI {{aqi}}", size: 12, weight: .bold, lineLimit: 1, monospacedDigit: true, accentable: true),
                    textNode("{{aqiLabel}} · UV {{uv}} ({{uvLabel}})", size: 12, weight: .medium, lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 2,
                alignment: .leading
            )
        ]
    )

    // MARK: - Finance & Markets

    /// 27. Market Ticker Sparkline (Small + Medium familyLayouts)
    public static let marketTickerSparkline = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111127")!,
        name: "Market Ticker Sparkline",
        family: .small,
        refreshMinutes: 15,
        accentHex: "#34D399",
        background: .gradient("#111827", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            url: "",
            sampleJSON: """
            {
              "ticker": "ACME",
              "company": "Sample data",
              "price": "$243.18",
              "change": "+1.24%",
              "dayHigh": "$244.02",
              "dayLow": "$239.81",
              "volume": "48.2M",
              "trend": [238.1, 239.4, 240.0, 239.2, 241.5, 242.0, 241.8, 243.18]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        badgeNode("{{ticker}}", color: "#052E16", background: "#34D399", size: 10, padding: 4, cornerRadius: 6),
                        textNode("{{company}}", size: 11, weight: .semibold, color: "#CBD5E1", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        textNode("{{change}}", size: 11, weight: .bold, color: "#34D399", monospacedDigit: true)
                    ],
                    spacing: 5
                ),
                textNode(
                    "{{price}}",
                    size: 30,
                    weight: .black,
                    color: "#F8FAFC",
                    design: .rounded,
                    lineLimit: 1,
                    monospacedDigit: true
                ),
                sparklineNode(valuesKey: "trend", color: "#34D399", height: 44),
                hstackNode(
                    [
                        textNode("H {{dayHigh}}", size: 9, weight: .semibold, color: "#94A3B8", monospacedDigit: true),
                        WidgetNode(type: .spacer),
                        textNode("L {{dayLow}}", size: 9, weight: .semibold, color: "#94A3B8", monospacedDigit: true)
                    ],
                    spacing: 4
                )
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
                            badgeNode("{{ticker}}", color: "#052E16", background: "#34D399", size: 11, padding: 5, cornerRadius: 7),
                            vstackNode(
                                [
                                    textNode("{{company}}", size: 13, weight: .bold, color: "#F8FAFC"),
                                    textNode("Updated {{date.time}}", size: 10, weight: .medium, color: "#94A3B8", monospacedDigit: true)
                                ],
                                spacing: 0,
                                alignment: .leading
                            ),
                            WidgetNode(type: .spacer),
                            vstackNode(
                                [
                                    textNode(
                                        "{{price}}",
                                        size: 24,
                                        weight: .black,
                                        color: "#FFFFFF",
                                        design: .rounded,
                                        lineLimit: 1,
                                        monospacedDigit: true
                                    ),
                                    textNode("{{change}}", size: 11, weight: .bold, color: "#34D399", monospacedDigit: true)
                                ],
                                spacing: 0,
                                alignment: .trailing
                            )
                        ],
                        spacing: 8
                    ),
                    sparklineNode(valuesKey: "trend", color: "#34D399", height: 48),
                    gridNode(
                        [
                            metricColumn(label: "DAY HIGH", value: "{{dayHigh}}", color: "#6EE7B7"),
                            metricColumn(label: "DAY LOW", value: "{{dayLow}}", color: "#6EE7B7"),
                            metricColumn(label: "VOLUME", value: "{{volume}}", color: "#6EE7B7")
                        ],
                        columns: 3,
                        spacing: 8,
                        alignment: .leading
                    )
                ],
                spacing: 6,
                alignment: .leading,
                padding: 12
            )
        ]
    )

    /// 28. 4-Asset Watchlist Grid (Medium)
    public static let fourAssetWatchlistGrid = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111128")!,
        name: "4-Asset Watchlist Grid",
        family: .medium,
        refreshMinutes: 15,
        accentHex: "#34D399",
        background: .gradient("#0F172A", "#1E293B", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "asset1": "BTC",
              "price1": "$96,420",
              "change1": "+2.1%",
              "asset2": "ETH",
              "price2": "$3,410",
              "change2": "-0.8%",
              "asset3": "S&P 500",
              "price3": "6,102.4",
              "change3": "+0.4%",
              "asset4": "Gold",
              "price4": "$2,655",
              "change4": "+0.6%"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("chart.line.uptrend.xyaxis", size: 14, color: "#34D399"),
                        textNode("WATCHLIST", size: 11, weight: .black, color: "#E2E8F0"),
                        WidgetNode(type: .spacer),
                        liveDateNode(style: .time, size: 11, weight: .bold, color: "#6EE7B7", monospacedDigit: true)
                    ],
                    spacing: 6
                ),
                gridNode(
                    [
                        watchlistTile(asset: "{{asset1}}", price: "{{price1}}", change: "{{change1}}", color: "#34D399"),
                        watchlistTile(asset: "{{asset2}}", price: "{{price2}}", change: "{{change2}}", color: "#F87171"),
                        watchlistTile(asset: "{{asset3}}", price: "{{price3}}", change: "{{change3}}", color: "#34D399"),
                        watchlistTile(asset: "{{asset4}}", price: "{{price4}}", change: "{{change4}}", color: "#FBBF24")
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
                            symbolNode("chart.line.uptrend.xyaxis", size: 12, color: "#34D399"),
                            textNode("WATCHLIST", size: 10, weight: .black, color: "#E2E8F0"),
                            WidgetNode(type: .spacer)
                        ],
                        spacing: 4
                    ),
                    watchlistTile(asset: "{{asset1}}", price: "{{price1}}", change: "{{change1}}", color: "#34D399"),
                    watchlistTile(asset: "{{asset2}}", price: "{{price2}}", change: "{{change2}}", color: "#F87171")
                ],
                spacing: 6,
                alignment: .leading,
                padding: 12
            ),
            .large: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("chart.line.uptrend.xyaxis", size: 16, color: "#34D399"),
                            textNode("MARKET WATCHLIST", size: 13, weight: .black, color: "#E2E8F0"),
                            WidgetNode(type: .spacer),
                            liveDateNode(style: .time, size: 12, weight: .bold, color: "#6EE7B7", monospacedDigit: true)
                        ],
                        spacing: 6
                    ),
                    watchlistTile(asset: "{{asset1}}", price: "{{price1}}", change: "{{change1}}", color: "#34D399"),
                    watchlistTile(asset: "{{asset2}}", price: "{{price2}}", change: "{{change2}}", color: "#F87171"),
                    watchlistTile(asset: "{{asset3}}", price: "{{price3}}", change: "{{change3}}", color: "#34D399"),
                    watchlistTile(asset: "{{asset4}}", price: "{{price4}}", change: "{{change4}}", color: "#FBBF24")
                ],
                spacing: 10,
                alignment: .leading,
                padding: 16
            )
        ]
    )

    /// 29. Portfolio Breakdown Chart (Large)
    public static let portfolioBreakdownChart = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111129")!,
        name: "Portfolio Breakdown Chart",
        family: .large,
        refreshMinutes: 30,
        accentHex: "#A78BFA",
        background: .gradient("#111827", "#1E1B4B", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "total": "$184,920",
              "change": "+1.8%",
              "labels": ["Stocks", "Bonds", "Crypto", "Cash"],
              "allocation": [52, 24, 14, 10],
              "stocks": "52%",
              "bonds": "24%",
              "crypto": "14%",
              "cash": "10%",
              "costBasis": "$168,400"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("chart.pie.fill", size: 16, color: "#C4B5FD"),
                        textNode("PORTFOLIO", size: 12, weight: .black, color: "#DDD6FE"),
                        WidgetNode(type: .spacer),
                        badgeNode("{{change}}", color: "#052E16", background: "#34D399", size: 11, padding: 5, cornerRadius: 7)
                    ],
                    spacing: 7
                ),
                hstackNode(
                    [
                        textNode(
                            "{{total}}",
                            size: 36,
                            weight: .black,
                            color: "#FFFFFF",
                            design: .rounded,
                            lineLimit: 1,
                            monospacedDigit: true
                        ),
                        WidgetNode(type: .spacer),
                        textNode("Total balance", size: 11, weight: .semibold, color: "#C7D2FE")
                    ],
                    spacing: 8,
                    alignment: .bottom
                ),
                chartNode(
                    valuesKey: "allocation",
                    chartType: .bar,
                    labelsKey: "labels",
                    showAxes: true,
                    color: "#A78BFA",
                    height: 140,
                    frameMaxWidth: "infinity"
                ),
                gridNode(
                    [
                        allocationTile(label: "Stocks", value: "{{stocks}}", color: "#A78BFA", background: "#4C1D95"),
                        allocationTile(label: "Bonds", value: "{{bonds}}", color: "#6EE7B7", background: "#064E3B"),
                        allocationTile(label: "Crypto", value: "{{crypto}}", color: "#FDE68A", background: "#78350F")
                    ],
                    columns: 3,
                    spacing: 8,
                    alignment: .leading
                ),
                hstackNode(
                    [
                        textNode("Cost basis {{costBasis}}", size: 10, weight: .medium, color: "#A5B4FC"),
                        WidgetNode(type: .spacer),
                        textNode("Cash {{cash}}", size: 10, weight: .semibold, color: "#C7D2FE")
                    ],
                    spacing: 6
                )
            ],
            spacing: 10,
            alignment: .leading,
            padding: 18
        ),
        familyLayouts: [
            .small: vstackNode(
                [
                    hstackNode(
                        [
                            textNode("PORTFOLIO", size: 10, weight: .black, color: "#DDD6FE", lineLimit: 1),
                            WidgetNode(type: .spacer),
                            badgeNode("{{change}}", color: "#052E16", background: "#34D399", size: 10, padding: 3, cornerRadius: 6)
                        ],
                        spacing: 4
                    ),
                    textNode("{{total}}", size: 24, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                    chartNode(valuesKey: "allocation", chartType: .bar, labelsKey: "labels", showAxes: false, color: "#A78BFA", height: 60, frameMaxWidth: "infinity"),
                    textNode("Basis {{costBasis}}", size: 10, weight: .medium, color: "#A5B4FC", lineLimit: 1, monospacedDigit: true)
                ],
                spacing: 5,
                alignment: .leading,
                padding: 12
            ),
            .medium: hstackNode(
                [
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("chart.pie.fill", size: 13, color: "#C4B5FD"),
                                    textNode("PORTFOLIO", size: 10, weight: .black, color: "#DDD6FE"),
                                    WidgetNode(type: .spacer)
                                ],
                                spacing: 5
                            ),
                            textNode("{{total}}", size: 24, weight: .black, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                            badgeNode("{{change}}", color: "#052E16", background: "#34D399", size: 10, padding: 4, cornerRadius: 6),
                            WidgetNode(type: .spacer),
                            textNode("Basis {{costBasis}}", size: 10, color: "#A5B4FC", monospacedDigit: true)
                        ],
                        spacing: 6,
                        alignment: .leading,
                        frame: WidgetFrame(width: 145)
                    ),
                    chartNode(
                        valuesKey: "allocation",
                        chartType: .bar,
                        labelsKey: "labels",
                        showAxes: true,
                        color: "#A78BFA",
                        height: 120,
                        frameMaxWidth: "infinity"
                    )
                ],
                spacing: 12,
                padding: 14
            ),
            .extraLarge: hstackNode(
                [
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("chart.pie.fill", size: 18, color: "#C4B5FD"),
                                    textNode("PORTFOLIO BREAKDOWN", size: 13, weight: .black, color: "#DDD6FE"),
                                    WidgetNode(type: .spacer),
                                    badgeNode("{{change}}", color: "#052E16", background: "#34D399", size: 12, padding: 6, cornerRadius: 8)
                                ],
                                spacing: 8
                            ),
                            textNode("{{total}}", size: 46, weight: .black, color: "#FFFFFF", design: .rounded, monospacedDigit: true),
                            textNode("Cost basis {{costBasis}} · Cash {{cash}}", size: 13, weight: .medium, color: "#C7D2FE"),
                            WidgetNode(type: .spacer),
                            gridNode(
                                [
                                    allocationTile(label: "Stocks", value: "{{stocks}}", color: "#A78BFA", background: "#4C1D95"),
                                    allocationTile(label: "Bonds", value: "{{bonds}}", color: "#6EE7B7", background: "#064E3B"),
                                    allocationTile(label: "Crypto", value: "{{crypto}}", color: "#FDE68A", background: "#78350F")
                                ],
                                columns: 3,
                                spacing: 10
                            )
                        ],
                        spacing: 10,
                        alignment: .leading,
                        frame: WidgetFrame(maxWidth: "infinity")
                    ),
                    chartNode(
                        valuesKey: "allocation",
                        chartType: .bar,
                        labelsKey: "labels",
                        showAxes: true,
                        color: "#A78BFA",
                        height: 270,
                        frameMaxWidth: "infinity"
                    )
                ],
                spacing: 18,
                padding: 20
            )
        ]
    )

    // MARK: - Quotes, Notes & Photo Frames

    /// 30. Editorial Quote Card (Small + Medium)
    public static let editorialQuoteCard = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111130")!,
        name: "Editorial Quote Card",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#C084FC",
        background: .gradient("#18181B", "#0F172A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "quote": "Simplicity is the ultimate sophistication.",
              "author": "Leonardo da Vinci",
              "source": "Notebooks",
              "entries": [
                {
                  "date": "2026-12-28T09:00:00Z",
                  "quote": "Simplicity is the ultimate sophistication.",
                  "author": "Leonardo da Vinci",
                  "source": "Notebooks"
                },
                {
                  "date": "2026-12-29T09:00:00Z",
                  "quote": "Make it work, make it right, make it fast.",
                  "author": "Kent Beck",
                  "source": "Extreme Programming"
                }
              ]
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        shapeNode(kind: .capsule, color: "#C084FC", width: 4, height: 68, cornerRadius: 2),
                        vstackNode(
                            [
                                textNode(
                                    "{{quote}}",
                                    size: 16,
                                    weight: .medium,
                                    color: "#F4F4F5",
                                    design: .serif,
                                    lineLimit: 4
                                ),
                                WidgetNode(type: .spacer),
                                textNode("— {{author}}", size: 11, weight: .semibold, color: "#C4B5FD")
                            ],
                            spacing: 4,
                            alignment: .leading
                        )
                    ],
                    spacing: 10,
                    alignment: .top
                ),
                WidgetNode(type: .spacer),
                hstackNode(
                    [
                        symbolNode("quote.opening", size: 10, color: "#A1A1AA"),
                        textNode("Daily rotation", size: 9, weight: .medium, color: "#A1A1AA"),
                        WidgetNode(type: .spacer),
                        textNode("{{date.short}}", size: 9, weight: .semibold, color: "#C4B5FD")
                    ],
                    spacing: 4
                )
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
                            shapeNode(kind: .capsule, color: "#C084FC", width: 5, height: 96, cornerRadius: 2),
                            vstackNode(
                                [
                                    textNode(
                                        "{{quote}}",
                                        size: 23,
                                        weight: .medium,
                                        color: "#F4F4F5",
                                        design: .serif,
                                        lineLimit: 4
                                    ),
                                    WidgetNode(type: .spacer),
                                    hstackNode(
                                        [
                                            textNode("— {{author}}", size: 13, weight: .bold, color: "#DDD6FE"),
                                            WidgetNode(type: .spacer),
                                            textNode("{{source}}", size: 11, weight: .medium, color: "#A1A1AA")
                                        ],
                                        spacing: 6
                                    )
                                ],
                                spacing: 5,
                                alignment: .leading
                            )
                        ],
                        spacing: 12,
                        alignment: .top
                    ),
                    WidgetNode(type: .spacer),
                    hstackNode(
                        [
                            symbolNode("quote.opening", size: 11, color: "#A1A1AA"),
                            textNode("Rotates daily from entries", size: 10, weight: .medium, color: "#A1A1AA"),
                            WidgetNode(type: .spacer),
                            textNode("{{date.short}}", size: 10, weight: .semibold, color: "#C4B5FD")
                        ],
                        spacing: 5
                    )
                ],
                spacing: 6,
                alignment: .leading,
                padding: 14
            )
        ],
        entriesPath: "entries"
    )

    /// 31. Pinned Sticky Note (Small + Medium)
    public static let pinnedStickyNote = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111131")!,
        name: "Pinned Sticky Note",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#F59E0B",
        background: .gradient("#FEF3C7", "#FDE68A", direction: .topLeadingToBottomTrailing),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "title": "Today's Focus",
              "line1": "Ship Ficha gallery v2",
              "line2": "Review PR #10",
              "line3": "Test on iPhone Duo",
              "pinLabel": "Pinned note"
            }
            """
        ),
        root: vstackNode(
            [
                hstackNode(
                    [
                        symbolNode("pin.fill", size: 13, color: "#B45309"),
                        textNode("{{title}}", size: 14, weight: .black, color: "#422006", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        textNode("{{date.short}}", size: 10, weight: .bold, color: "#92400E")
                    ],
                    spacing: 6
                ),
                WidgetNode(type: .divider),
                vstackNode(
                    [
                        textNode("• {{line1}}", size: 12, weight: .semibold, color: "#422006", lineLimit: 1),
                        textNode("• {{line2}}", size: 12, weight: .semibold, color: "#422006", lineLimit: 1),
                        textNode("• {{line3}}", size: 12, weight: .semibold, color: "#422006", lineLimit: 1)
                    ],
                    spacing: 5,
                    alignment: .leading
                ),
                WidgetNode(type: .spacer),
                hstackNode(
                    [
                        symbolNode("checkmark.seal.fill", size: 10, color: "#B45309"),
                        textNode("{{pinLabel}}", size: 10, weight: .bold, color: "#92400E")
                    ],
                    spacing: 4
                )
            ],
            spacing: 8,
            alignment: .leading,
            padding: 14
        ),
        familyLayouts: [
            .medium: vstackNode(
                [
                    hstackNode(
                        [
                            symbolNode("pin.fill", size: 16, color: "#B45309"),
                            textNode("{{title}}", size: 19, weight: .black, color: "#422006"),
                            WidgetNode(type: .spacer),
                            badgeNode("{{date.short}}", systemName: "calendar", color: "#FEF3C7", background: "#92400E", size: 11, padding: 5, cornerRadius: 7)
                        ],
                        spacing: 8
                    ),
                    WidgetNode(type: .divider),
                    vstackNode(
                        [
                            hstackNode([symbolNode("circle.fill", size: 7, color: "#B45309"), textNode("{{line1}}", size: 15, weight: .semibold, color: "#422006")], spacing: 7),
                            hstackNode([symbolNode("circle.fill", size: 7, color: "#B45309"), textNode("{{line2}}", size: 15, weight: .semibold, color: "#422006")], spacing: 7),
                            hstackNode([symbolNode("circle.fill", size: 7, color: "#B45309"), textNode("{{line3}}", size: 15, weight: .semibold, color: "#422006")], spacing: 7)
                        ],
                        spacing: 3,
                        alignment: .leading
                    ),
                    WidgetNode(type: .spacer),
                    hstackNode(
                        [
                            symbolNode("checkmark.seal.fill", size: 11, color: "#B45309"),
                            textNode("{{pinLabel}}", size: 11, weight: .bold, color: "#92400E"),
                            WidgetNode(type: .spacer),
                            textNode("Notes", size: 10, weight: .semibold, color: "#B45309")
                        ],
                        spacing: 5
                    )
                ],
                spacing: 6,
                alignment: .leading,
                padding: 12
            )
        ]
    )

    /// 32. Framed Photo & Caption (Small + Medium)
    public static let framedPhotoCaption = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111132")!,
        name: "Framed Photo & Caption",
        family: .small,
        refreshMinutes: 60,
        accentHex: "#FDE68A",
        background: .solid("#0F172A"),
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "photoURL": "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=900&q=80",
              "caption": "Golden hour in Big Sur",
              "location": "Big Sur, CA",
              "dateLabel": "Winter 2026"
            }
            """
        ),
        root: zstackNode(
            [
                imageNode(
                    url: "{{photoURL}}",
                    systemName: "photo.fill",
                    label: "Framed photo",
                    contentMode: .fill,
                    height: 154,
                    maxWidth: "infinity",
                    cornerRadius: 16
                ),
                shapeNode(
                    kind: .roundedRectangle,
                    color: "#020617",
                    height: 154,
                    maxWidth: "infinity",
                    cornerRadius: 16,
                    opacity: 0.26
                ),
                vstackNode(
                    [
                        textNode("{{caption}}", size: 12, weight: .bold, color: "#FFFFFF", lineLimit: 1),
                        hstackNode(
                            [
                                symbolNode("mappin.and.ellipse", size: 9, color: "#FDE68A"),
                                textNode("{{location}}", size: 9, weight: .medium, color: "#E2E8F0", lineLimit: 1),
                                WidgetNode(type: .spacer),
                                textNode("{{date.short}}", size: 9, weight: .bold, color: "#FDE68A", monospacedDigit: true)
                            ],
                            spacing: 3
                        )
                    ],
                    spacing: 2,
                    alignment: .leading,
                    padding: 8,
                    background: "#0F172A",
                    cornerRadius: 10,
                    frame: WidgetFrame(maxWidth: "infinity")
                )
            ],
            alignment: .bottom,
            padding: 8
        ),
        familyLayouts: [
            .medium: zstackNode(
                [
                    imageNode(
                        url: "{{photoURL}}",
                        systemName: "photo.fill",
                        label: "Framed photo",
                        contentMode: .fill,
                        height: 150,
                        maxWidth: "infinity",
                        cornerRadius: 16
                    ),
                    shapeNode(
                        kind: .roundedRectangle,
                        color: "#020617",
                        height: 150,
                        maxWidth: "infinity",
                        cornerRadius: 16,
                        opacity: 0.3
                    ),
                    vstackNode(
                        [
                            textNode("{{caption}}", size: 16, weight: .bold, color: "#FFFFFF", lineLimit: 1),
                            hstackNode(
                                [
                                    symbolNode("mappin.and.ellipse", size: 10, color: "#FDE68A"),
                                    textNode("{{location}}", size: 11, weight: .semibold, color: "#E2E8F0"),
                                    WidgetNode(type: .spacer),
                                    textNode("{{dateLabel}}", size: 10, weight: .bold, color: "#FDE68A"),
                                    textNode("· {{date.short}}", size: 10, weight: .semibold, color: "#CBD5E1")
                                ],
                                spacing: 4
                            )
                        ],
                        spacing: 3,
                        alignment: .leading,
                        padding: 10,
                        background: "#0F172A",
                        cornerRadius: 12,
                        frame: WidgetFrame(maxWidth: "infinity")
                    )
                ],
                alignment: .bottom,
                padding: 10
            )
        ]
    )

    // MARK: - Lock Screen & StandBy

    /// 33. Lock Screen Daily Goal & Countdown (Circular + Rectangular + Inline familyLayouts)
    public static let lockScreenDailyGoal = WidgetDocument(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111133")!,
        name: "Lock Screen Daily Goal & Countdown",
        family: .accessoryCircular,
        refreshMinutes: 15,
        accentHex: "#38BDF8",
        background: .system,
        dataSource: WidgetDataSource(
            sampleJSON: """
            {
              "goal": 8,
              "trip": "Kyoto",
              "tripDate": "2027-07-01T09:00:00Z"
            }
            """
        ),
        root: gaugeNode(
            label: "Water",
            valueTemplate: "{{state.water_cups | 0}}",
            minValue: 0,
            maxValue: 8,
            style: .circularCapacity,
            color: "#38BDF8",
            frame: WidgetFrame(maxWidth: "infinity", maxHeight: "infinity"),
            accentable: true
        ),
        familyLayouts: [
            .accessoryRectangular: hstackNode(
                [
                    gaugeNode(
                        label: "",
                        valueTemplate: "{{state.water_cups | 0}}",
                        minValue: 0,
                        maxValue: 8,
                        style: .circular,
                        color: "#38BDF8",
                        frame: WidgetFrame(width: 46, height: 46),
                        accentable: true
                    ),
                    vstackNode(
                        [
                            hstackNode(
                                [
                                    symbolNode("drop.fill", size: 11, accentable: true),
                                    textNode("{{state.water_cups | 0}} / {{goal}} cups", size: 12, weight: .bold, monospacedDigit: true, accentable: true)
                                ],
                                spacing: 4
                            ),
                            textNode("{{countdown.2027-07-01}} days until {{trip}}", size: 11, weight: .medium, monospacedDigit: true, accentable: true)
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
                    symbolNode("drop.fill", size: 11, accentable: true),
                    textNode("{{state.water_cups | 0}}/{{goal}}", size: 12, weight: .bold, monospacedDigit: true, accentable: true),
                    textNode("·", size: 12, accentable: true),
                    textNode("{{countdown.2027-07-01}}d {{trip}}", size: 12, weight: .semibold, monospacedDigit: true, accentable: true)
                ],
                spacing: 4
            )
        ],
        relevance: WidgetRelevance(score: 92, durationMinutes: 120)
    )
}
