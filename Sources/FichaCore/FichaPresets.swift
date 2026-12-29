import Foundation

/// Curated categories used by the built-in preset gallery.
public enum PresetCategory: String, CaseIterable, Codable, Sendable, Hashable, Identifiable {
    case clocksTime
    case countdownsProgress
    case interactiveHabits
    case quickLaunchers
    case developerDashboards
    case weatherEnvironment
    case financeMarkets
    case quotesNotesPhotos
    case lockScreenStandBy

    public var id: String { rawValue }

    /// Category title used in gallery UI and filters.
    public var title: String {
        switch self {
        case .clocksTime: return "Clocks & Time"
        case .countdownsProgress: return "Countdowns & Progress"
        case .interactiveHabits: return "Interactive Habits & Checklists"
        case .quickLaunchers: return "Quick Launchers & Smart Home"
        case .developerDashboards: return "Developer & API Dashboards"
        case .weatherEnvironment: return "Weather & Environment"
        case .financeMarkets: return "Finance & Markets"
        case .quotesNotesPhotos: return "Quotes, Notes & Photo Frames"
        case .lockScreenStandBy: return "Lock Screen & StandBy"
        }
    }

    public var displayName: String { title }

    public var systemImage: String {
        switch self {
        case .clocksTime: return "clock.fill"
        case .countdownsProgress: return "timer"
        case .interactiveHabits: return "checklist"
        case .quickLaunchers: return "square.grid.2x2.fill"
        case .developerDashboards: return "chevron.left.forwardslash.chevron.right"
        case .weatherEnvironment: return "cloud.sun.fill"
        case .financeMarkets: return "chart.line.uptrend.xyaxis"
        case .quotesNotesPhotos: return "text.quote"
        case .lockScreenStandBy: return "lock.fill"
        }
    }
}

/// Gallery metadata wrapper around a `WidgetDocument`. The metadata is intentionally
/// kept outside `WidgetDocument` so the persisted JSON wire format remains unchanged.
public struct PresetCatalogEntry: Identifiable, Sendable, Hashable {
    public let id: UUID
    public let document: WidgetDocument
    public let category: PresetCategory
    public let subtitle: String
    public let tags: [String]

    public init(
        document: WidgetDocument,
        category: PresetCategory,
        subtitle: String,
        tags: [String] = []
    ) {
        self.id = document.id
        self.document = document
        self.category = category
        self.subtitle = subtitle
        self.tags = tags
    }

    /// Convenience passthroughs used by gallery search and filtering.
    public var name: String { document.name }
    public var family: WidgetFamilyKind { document.family }

    public var searchableText: String {
        ([document.name, subtitle, category.title] + tags)
            .joined(separator: " ")
            .lowercased()
    }
}

public enum FichaPresets {
    /// All 50 built-in presets with gallery metadata, grouped by category order.
    public static let catalog: [PresetCatalogEntry] = [
        // MARK: Clocks & Time (6)
        PresetCatalogEntry(
            document: minimalClock,
            category: .clocksTime,
            subtitle: "Clean small clock with weekday and monospaced digits",
            tags: ["clock", "minimal", "time", "small"]
        ),
        PresetCatalogEntry(
            document: retroSplitFlapClock,
            category: .clocksTime,
            subtitle: "Dual split-flap tiles with monospaced digits and weekday badge",
            tags: ["clock", "split-flap", "retro", "time", "medium"]
        ),
        PresetCatalogEntry(
            document: editorialSerifDate,
            category: .clocksTime,
            subtitle: "Editorial serif day numerals with month and time",
            tags: ["date", "serif", "editorial", "small"]
        ),
        PresetCatalogEntry(
            document: worldClockTrio,
            category: .clocksTime,
            subtitle: "Three-city world clock with day/night symbols",
            tags: ["world clock", "time zones", "cities", "medium"]
        ),
        PresetCatalogEntry(
            document: calendarAgendaToday,
            category: .clocksTime,
            subtitle: "Today's date column paired with upcoming agenda events in medium and large",
            tags: ["calendar", "agenda", "schedule", "events", "family layouts"]
        ),
        PresetCatalogEntry(
            document: minimalistSwissClock,
            category: .clocksTime,
            subtitle: "High-contrast Swiss typographic clock in small and desktop extra large",
            tags: ["clock", "swiss", "minimal", "extraLarge", "macos"]
        ),

        // MARK: Countdowns & Progress (6)
        PresetCatalogEntry(
            document: countdown,
            category: .countdownsProgress,
            subtitle: "Launch countdown with today's progress and date tokens",
            tags: ["countdown", "launch", "progress", "date"]
        ),
        PresetCatalogEntry(
            document: liveLaunchCountdown,
            category: .countdownsProgress,
            subtitle: "Live timer countdown with date progress ring",
            tags: ["countdown", "timer", "live", "progress"]
        ),
        PresetCatalogEntry(
            document: yearQuarterMonthProgress,
            category: .countdownsProgress,
            subtitle: "Year, quarter and month progress bars using date progress tokens",
            tags: ["progress", "year", "quarter", "month", "date"]
        ),
        PresetCatalogEntry(
            document: tripCountdownHero,
            category: .countdownsProgress,
            subtitle: "Destination hero image with big countdown digits and relative target",
            tags: ["countdown", "travel", "hero", "image"]
        ),
        PresetCatalogEntry(
            document: daylightLifeProgress,
            category: .countdownsProgress,
            subtitle: "Circular progress rings for day, month and year using date progress tokens",
            tags: ["progress", "rings", "day", "month", "year", "circular"]
        ),
        PresetCatalogEntry(
            document: multiEventCountdowns,
            category: .countdownsProgress,
            subtitle: "Three milestone countdown cards with days left and readiness bars",
            tags: ["countdown", "milestones", "events", "large"]
        ),

        // MARK: Interactive Habits & Checklists (8)
        PresetCatalogEntry(
            document: interactiveHabitCounter,
            category: .interactiveHabits,
            subtitle: "Hydration counter with increment/decrement actions and reminder toggle",
            tags: ["habit", "hydration", "interactive", "state"]
        ),
        PresetCatalogEntry(
            document: interactiveDailyChecklist,
            category: .interactiveHabits,
            subtitle: "Daily checklist with interactive toggles in medium and large families",
            tags: ["checklist", "tasks", "interactive", "toggle", "family layouts"]
        ),
        PresetCatalogEntry(
            document: habitTallyGrid,
            category: .interactiveHabits,
            subtitle: "Four compact increment-state button tiles showing live tallies",
            tags: ["habits", "tally", "grid", "interactive", "increment"]
        ),
        PresetCatalogEntry(
            document: moodEnergyCheckIn,
            category: .interactiveHabits,
            subtitle: "Mood check-in with four set-state buttons and live badge",
            tags: ["mood", "energy", "check-in", "interactive", "set state"]
        ),
        PresetCatalogEntry(
            document: focusSessionCounter,
            category: .interactiveHabits,
            subtitle: "Focus session timer with completed-session counter and refresh",
            tags: ["focus", "sessions", "timer", "counter", "refresh"]
        ),
        PresetCatalogEntry(
            document: activityRingsSteps,
            category: .interactiveHabits,
            subtitle: "Move, exercise and stand circular rings with interactive step counter",
            tags: ["activity", "rings", "steps", "fitness", "circular"]
        ),
        PresetCatalogEntry(
            document: sevenDayStreakTracker,
            category: .interactiveHabits,
            subtitle: "7-day habit consistency bar chart with live streak check-in button",
            tags: ["habit", "streak", "chart", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: pomodoroFocusTimer,
            category: .interactiveHabits,
            subtitle: "Live Pomodoro timer with Focus, Short Break and Long Break mode buttons",
            tags: ["pomodoro", "focus", "timer", "interactive", "medium"]
        ),

        // MARK: Quick Launchers & Smart Home (5)
        PresetCatalogEntry(
            document: appShortcutDock,
            category: .quickLaunchers,
            subtitle: "App and shortcut deep-link dock in 2×2 small and 4×2 medium layouts",
            tags: ["launcher", "shortcuts", "dock", "deep links", "family layouts"]
        ),
        PresetCatalogEntry(
            document: vipSpeedDial,
            category: .quickLaunchers,
            subtitle: "Four contact cards with Call, Message, FaceTime and Mail deep links",
            tags: ["speed dial", "contacts", "launcher", "deep links"]
        ),
        PresetCatalogEntry(
            document: smartHomeScenePad,
            category: .quickLaunchers,
            subtitle: "Four webhook scene buttons for smart home routines",
            tags: ["smart home", "scenes", "webhook", "launcher"]
        ),
        PresetCatalogEntry(
            document: dailyFocus,
            category: .quickLaunchers,
            subtitle: "Daily focus board with progress gauge and quick launch targets",
            tags: ["focus", "daily", "progress", "launcher"]
        ),
        PresetCatalogEntry(
            document: quickNotesLinksBar,
            category: .quickLaunchers,
            subtitle: "Four-column workspace launcher for Notes, Reminders, Calendar and Shortcuts",
            tags: ["launcher", "workspace", "links", "shortcuts", "medium"]
        ),

        // MARK: Developer & API Dashboards (7)
        PresetCatalogEntry(
            document: apiMetricCard,
            category: .developerDashboards,
            subtitle: "API service health card with requests, delta and uptime gauge",
            tags: ["api", "metrics", "developer", "dashboard"]
        ),
        PresetCatalogEntry(
            document: sparklineMonitor,
            category: .developerDashboards,
            subtitle: "Live metric number with sparkline trend and delta badge",
            tags: ["sparkline", "monitor", "developer", "trend"]
        ),
        PresetCatalogEntry(
            document: weeklyMetricsChart,
            category: .developerDashboards,
            subtitle: "Weekly metrics chart with KPI grid and native Swift Charts",
            tags: ["metrics", "chart", "weekly", "developer"]
        ),
        PresetCatalogEntry(
            document: githubRepoPulse,
            category: .developerDashboards,
            subtitle: "GitHub repository stars, open issues, forks, language and trend sparkline",
            tags: ["github", "repo", "stars", "developer", "api"]
        ),
        PresetCatalogEntry(
            document: serviceStatusDeployBoard,
            category: .developerDashboards,
            subtitle: "Four-service status board with uptime sparkline and interactive refresh",
            tags: ["status", "deploy", "uptime", "developer", "refresh"]
        ),
        PresetCatalogEntry(
            document: systemStorageBattery,
            category: .developerDashboards,
            subtitle: "CPU, memory, battery and storage circular gauges with load sparkline",
            tags: ["system", "battery", "storage", "cpu", "gauges"]
        ),
        PresetCatalogEntry(
            document: macStudioControlCenter,
            category: .developerDashboards,
            subtitle: "Desktop extra-large control center with gauges, area chart and webhooks",
            tags: ["macos", "extraLarge", "system", "chart", "control center"]
        ),

        // MARK: Weather & Environment (5)
        PresetCatalogEntry(
            document: liveWeatherCard,
            category: .weatherEnvironment,
            subtitle: "Current weather card with condition, high/low, feels-like, wind and humidity",
            tags: ["weather", "temperature", "forecast", "family layouts"]
        ),
        PresetCatalogEntry(
            document: hourlyTemperatureCurve,
            category: .weatherEnvironment,
            subtitle: "Hourly temperature area chart with current temperature and condition",
            tags: ["weather", "hourly", "chart", "temperature"]
        ),
        PresetCatalogEntry(
            document: aqiUVMonitor,
            category: .weatherEnvironment,
            subtitle: "Color-coded AQI status badge and Air Quality / UV Index gauge bars",
            tags: ["air quality", "aqi", "uv", "environment", "gauges"]
        ),
        PresetCatalogEntry(
            document: sunlightGoldenHour,
            category: .weatherEnvironment,
            subtitle: "Sunrise, sunset, daylight progress bar and golden hour window",
            tags: ["sunlight", "sunrise", "sunset", "golden hour", "weather"]
        ),
        PresetCatalogEntry(
            document: moonPhaseAstronomy,
            category: .weatherEnvironment,
            subtitle: "Lunar phase illumination ring, moonrise/moonset and full moon countdown",
            tags: ["moon", "astronomy", "lunar", "illumination", "circular"]
        ),

        // MARK: Finance & Markets (4)
        PresetCatalogEntry(
            document: marketTickerSparkline,
            category: .financeMarkets,
            subtitle: "Ticker price, 24h change badge and trend sparkline in small and medium",
            tags: ["markets", "ticker", "sparkline", "finance", "family layouts"]
        ),
        PresetCatalogEntry(
            document: fourAssetWatchlistGrid,
            category: .financeMarkets,
            subtitle: "2×2 watchlist grid for BTC, ETH, S&P 500 and Gold with color-coded deltas",
            tags: ["watchlist", "markets", "grid", "finance"]
        ),
        PresetCatalogEntry(
            document: portfolioBreakdownChart,
            category: .financeMarkets,
            subtitle: "Portfolio balance header, allocation bar chart and three-tile asset grid",
            tags: ["portfolio", "allocation", "chart", "finance"]
        ),
        PresetCatalogEntry(
            document: savingsGoalTracker,
            category: .financeMarkets,
            subtitle: "Savings target ring with monthly contribution area chart in medium",
            tags: ["savings", "goal", "finance", "chart", "circular"]
        ),

        // MARK: Quotes, Notes & Photo Frames (5)
        PresetCatalogEntry(
            document: editorialQuoteCard,
            category: .quotesNotesPhotos,
            subtitle: "Serif quote card with accent bar, author attribution and daily entriesPath",
            tags: ["quote", "serif", "editorial", "rotation", "family layouts"]
        ),
        PresetCatalogEntry(
            document: pinnedStickyNote,
            category: .quotesNotesPhotos,
            subtitle: "Warm amber sticky note with bold header, lines and date footer",
            tags: ["note", "sticky", "amber", "family layouts"]
        ),
        PresetCatalogEntry(
            document: framedPhotoCaption,
            category: .quotesNotesPhotos,
            subtitle: "Framed photo with prefetched image, caption pill and location",
            tags: ["photo", "frame", "caption", "image", "family layouts"]
        ),
        PresetCatalogEntry(
            document: dailyAffirmationGradient,
            category: .quotesNotesPhotos,
            subtitle: "Centered serif affirmation with rotating daily entries in small and medium",
            tags: ["affirmation", "quote", "mindfulness", "rotation", "family layouts"]
        ),
        PresetCatalogEntry(
            document: polaroidPhotoMemory,
            category: .quotesNotesPhotos,
            subtitle: "Classic Polaroid photo frame with handwritten-style caption and date stamp",
            tags: ["photo", "polaroid", "frame", "memories", "family layouts"]
        ),

        // MARK: Lock Screen & StandBy (4)
        PresetCatalogEntry(
            document: lockScreenFocus,
            category: .lockScreenStandBy,
            subtitle: "Focus timer for Lock Screen rectangular, circular and inline",
            tags: ["lock screen", "focus", "timer", "accentable", "accessory"]
        ),
        PresetCatalogEntry(
            document: lockScreenDailyGoal,
            category: .lockScreenStandBy,
            subtitle: "Lock Screen daily hydration goal and trip countdown with accentable gauges",
            tags: ["lock screen", "standby", "goal", "countdown", "accentable", "accessory"]
        ),
        PresetCatalogEntry(
            document: lockScreenWeatherTemp,
            category: .lockScreenStandBy,
            subtitle: "Lock Screen temperature gauge, condition and UV summary across all accessory sizes",
            tags: ["lock screen", "weather", "temperature", "accentable", "accessory"]
        ),
        PresetCatalogEntry(
            document: lockScreenStreakRing,
            category: .lockScreenStandBy,
            subtitle: "Lock Screen habit streak ring and focus summary across all accessory sizes",
            tags: ["lock screen", "streak", "habit", "accentable", "accessory"]
        ),

        // MARK: Liquid Glass Multi-Family Showcase (3)
        PresetCatalogEntry(
            document: glassSystemPulse,
            category: .developerDashboards,
            subtitle: "Liquid Glass system telemetry with live CPU, memory, and latency sparklines across small, medium, and large",
            tags: ["liquid glass", "system", "telemetry", "sparkline", "gauge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassFocusDashboard,
            category: .interactiveHabits,
            subtitle: "Liquid Glass focus timer and interactive habit tallies across Home Screen and Lock Screen",
            tags: ["liquid glass", "focus", "habits", "interactive", "timer", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassWeatherBriefing,
            category: .weatherEnvironment,
            subtitle: "Liquid Glass weather briefing with hourly curve and UV gauge in small and medium",
            tags: ["liquid glass", "weather", "temperature", "chart", "uv", "family layouts"]
        )
    ]

    /// Flat list of all 53 preset documents (preserves `FichaPresets.all` API and storage seeding).
    public static let all: [WidgetDocument] = catalog.map(\.document)

    public static func entries(for category: PresetCategory) -> [PresetCatalogEntry] {
        catalog.filter { $0.category == category }
    }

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
        )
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
              "daysLeft": "14",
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
        )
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
        )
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
        )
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
        )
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
              "endsAt": "2026-12-26T22:00:00Z"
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
        )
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
        )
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
              "time1": "08:42",
              "day1": "Mon",
              "city2": "New York",
              "time2": "11:42",
              "day2": "Mon",
              "city3": "Tokyo",
              "time3": "01:42",
              "day3": "Tue"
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
        )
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
              "quarter": "Q4",
              "quarterProgress": 0.92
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
        )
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
        )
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
        )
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
              "sessionEnd": "2026-12-28T15:30:00Z",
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
        )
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
                    spacing: 7,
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
        )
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
        )
    )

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
                sparklineNode(valuesKey: "starsTrend", color: "#A78BFA", height: 48),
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
        )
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
        )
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
        )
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
        )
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
            url: "https://query1.finance.yahoo.com/v8/finance/chart/AAPL?range=1d&interval=15m",
            sampleJSON: """
            {
              "ticker": "AAPL",
              "company": "Apple Inc.",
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
        )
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
        )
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
                        spacing: 8,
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
                spacing: 11,
                alignment: .leading,
                padding: 18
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
            spacing: 6,
            alignment: .leading,
            padding: 13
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
        )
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
        )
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
        )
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

    // MARK: - Shared Helpers

    private static func agendaRow(time: String, title: String, color: String) -> WidgetNode {
        hstackNode(
            [
                shapeNode(kind: .capsule, color: color, width: 3, height: 18, cornerRadius: 2),
                textNode(time, size: 11, weight: .bold, color: "#94A3B8", lineLimit: 1, monospacedDigit: true),
                textNode(title, size: 12, weight: .semibold, color: "#F8FAFC", lineLimit: 1),
                WidgetNode(type: .spacer)
            ],
            spacing: 7
        )
    }

    private static func countdownMilestoneRow(
        title: String,
        days: String,
        subtitle: String,
        progressTemplate: String,
        color: String
    ) -> WidgetNode {
        vstackNode(
            [
                hstackNode(
                    [
                        vstackNode(
                            [
                                textNode(title, size: 14, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                                textNode(subtitle, size: 11, weight: .medium, color: "#94A3B8", lineLimit: 1)
                            ],
                            spacing: 1,
                            alignment: .leading
                        ),
                        WidgetNode(type: .spacer),
                        textNode("\(days)d", size: 24, weight: .black, color: color, design: .rounded, lineLimit: 1, monospacedDigit: true)
                    ],
                    spacing: 8
                ),
                gaugeNode(label: "Progress", valueTemplate: progressTemplate, style: .linear, color: color, frame: WidgetFrame(maxWidth: "infinity"))
            ],
            spacing: 6,
            alignment: .leading,
            padding: 12,
            background: "#FFFFFF0A",
            cornerRadius: 12
        )
    }

    private static func noteLine(_ value: String, checked: Bool) -> WidgetNode {
        hstackNode(
            [
                symbolNode(checked ? "checkmark.circle.fill" : "circle", size: 14, color: checked ? "#FACC15" : "#71717A"),
                textNode(value, size: 14, weight: checked ? .medium : .regular, color: checked ? "#FEFCE8" : "#D4D4D8", lineLimit: 1),
                WidgetNode(type: .spacer)
            ],
            spacing: 8
        )
    }

    private static func metricColumn(label: String, value: String, color: String) -> WidgetNode {
        vstackNode(
            [
                textNode(label, size: 9, weight: .bold, color: color),
                textNode(value, size: 14, weight: .semibold, color: "#F0F9FF", monospacedDigit: true)
            ],
            spacing: 2,
            alignment: .leading
        )
    }

    private static func actionTile(symbol: String, title: String, color: String, url: String, compact: Bool = false) -> WidgetNode {
        vstackNode(
            [
                symbolNode(symbol, size: compact ? 15 : 18, weight: .semibold, color: color),
                textNode(title, size: compact ? 11 : 12, weight: .semibold, color: "#F8FAFC", lineLimit: 1)
            ],
            spacing: compact ? 3 : 5,
            alignment: .center,
            padding: compact ? 7 : 10,
            background: "#1E293B",
            cornerRadius: 12,
            frame: WidgetFrame(maxWidth: "infinity"),
            url: url
        )
    }

    private static func worldCityColumn(city: String, time: String, day: String, symbol: String, accent: String) -> WidgetNode {
        vstackNode(
            [
                hstackNode(
                    [
                        symbolNode(symbol, size: 10, color: accent),
                        textNode(city, size: 10, weight: .semibold, color: "#94A3B8", lineLimit: 1)
                    ],
                    spacing: 3
                ),
                textNode(time, size: 20, weight: .bold, color: "#F8FAFC", design: .rounded, lineLimit: 1, monospacedDigit: true),
                textNode(day, size: 10, weight: .medium, color: accent)
            ],
            spacing: 2,
            alignment: .leading
        )
    }

    private static func tallyTile(
        symbol: String,
        title: String,
        countTemplate: String,
        stateKey: String,
        symbolColor: String,
        background: String
    ) -> WidgetNode {
        WidgetNode(
            type: .button,
            spacing: 4,
            alignment: .center,
            children: [
                vstackNode(
                    [
                        hstackNode(
                            [
                                symbolNode(symbol, size: 13, weight: .semibold, color: symbolColor),
                                WidgetNode(type: .spacer),
                                symbolNode("plus", size: 10, weight: .bold, color: "#FFFFFF")
                            ],
                            spacing: 4
                        ),
                        textNode(countTemplate, size: 18, weight: .bold, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                        textNode(title, size: 11, weight: .semibold, color: symbolColor, lineLimit: 1)
                    ],
                    spacing: 1,
                    alignment: .leading
                )
            ],
            action: WidgetNodeAction(type: .incrementState, stateKey: stateKey, delta: 1),
            modifiers: makeModifiers(
                padding: 7,
                background: background,
                cornerRadius: 12,
                frame: WidgetFrame(maxWidth: "infinity")
            )
        )
    }

    private static func moodButton(
        symbol: String,
        label: String,
        color: String,
        background: String,
        size: Double
    ) -> WidgetNode {
        buttonNode(
            symbol: symbol,
            label: label,
            action: WidgetNodeAction(type: .setState, stateKey: "mood", value: label),
            color: color,
            background: background,
            padding: size <= 10 ? 6 : 8,
            cornerRadius: 10,
            size: size
        )
    }

    private static func buttonTile(
        symbol: String,
        title: String,
        action: WidgetNodeAction,
        symbolColor: String,
        background: String,
        height: Double? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .button,
            spacing: 4,
            alignment: .center,
            children: [
                vstackNode(
                    [
                        symbolNode(symbol, size: 18, weight: .semibold, color: symbolColor),
                        textNode(title, size: 12, weight: .semibold, color: "#F8FAFC")
                    ],
                    spacing: 3,
                    alignment: .center
                )
            ],
            action: action,
            modifiers: makeModifiers(
                padding: 10,
                background: background,
                cornerRadius: 12,
                frame: WidgetFrame(height: height, maxWidth: "infinity")
            )
        )
    }

    private static func linkSymbolNode(_ symbol: String, url: String, color: String) -> WidgetNode {
        WidgetNode(
            type: .symbol,
            systemName: symbol,
            url: url,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(11),
                weight: .semibold
            )
        )
    }

    private static func contactCard(name: String, phone: String, email: String, symbol: String, color: String) -> WidgetNode {
        hstackNode(
            [
                symbolNode(symbol, size: 18, weight: .semibold, color: color),
                vstackNode(
                    [
                        textNode(name, size: 12, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                        hstackNode(
                            [
                                linkSymbolNode("phone.fill", url: "tel://\(phone)", color: "#34D399"),
                                linkSymbolNode("message.fill", url: "sms://\(phone)", color: "#38BDF8"),
                                linkSymbolNode("video.fill", url: "facetime://\(email)", color: "#A78BFA"),
                                linkSymbolNode("envelope.fill", url: "mailto:\(email)", color: "#FBBF24")
                            ],
                            spacing: 8
                        )
                    ],
                    spacing: 4,
                    alignment: .leading
                ),
                WidgetNode(type: .spacer)
            ],
            spacing: 8,
            alignment: .center,
            padding: 8,
            background: "#1E293B",
            cornerRadius: 12,
            frame: WidgetFrame(maxWidth: "infinity")
        )
    }

    private static func statusRow(
        name: String,
        stateTemplate: String,
        badgeColor: String,
        badgeBackground: String
    ) -> WidgetNode {
        hstackNode(
            [
                shapeNode(kind: .circle, color: badgeBackground, width: 8, height: 8),
                textNode(name, size: 13, weight: .semibold, color: "#F8FAFC"),
                WidgetNode(type: .spacer),
                badgeNode(stateTemplate, color: badgeColor, background: badgeBackground, size: 10, padding: 4, cornerRadius: 6)
            ],
            spacing: 8,
            padding: 8,
            background: "#FFFFFF08",
            cornerRadius: 10
        )
    }

    private static func watchlistTile(asset: String, price: String, change: String, color: String) -> WidgetNode {
        vstackNode(
            [
                hstackNode(
                    [
                        textNode(asset, size: 11, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        textNode(change, size: 10, weight: .bold, color: color, lineLimit: 1, monospacedDigit: true)
                    ],
                    spacing: 4
                ),
                textNode(price, size: 16, weight: .bold, color: "#F8FAFC", design: .rounded, lineLimit: 1, monospacedDigit: true)
            ],
            spacing: 2,
            alignment: .leading,
            padding: 8,
            background: "#1E293B",
            cornerRadius: 12,
            frame: WidgetFrame(maxWidth: "infinity")
        )
    }

    private static func allocationTile(label: String, value: String, color: String, background: String) -> WidgetNode {
        vstackNode(
            [
                textNode(label, size: 10, weight: .bold, color: color),
                textNode(value, size: 18, weight: .bold, color: "#F8FAFC", monospacedDigit: true)
            ],
            spacing: 2,
            alignment: .leading,
            padding: 8,
            background: background,
            cornerRadius: 10,
            frame: WidgetFrame(maxWidth: "infinity")
        )
    }

    private static func makeModifiers(
        padding: Double? = nil,
        background: String? = nil,
        foregroundHex: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        font: WidgetFont? = nil,
        weight: WidgetFontWeight? = nil,
        design: WidgetFontDesign? = nil,
        lineLimit: Int? = nil,
        opacity: Double? = nil,
        border: WidgetBorder? = nil,
        accentable: Bool? = nil,
        monospacedDigit: Bool? = nil
    ) -> WidgetNodeModifiers? {
        let hasValue = padding != nil || background != nil || foregroundHex != nil || cornerRadius != nil || frame != nil || font != nil || weight != nil || design != nil || lineLimit != nil || opacity != nil || border != nil || accentable != nil || monospacedDigit != nil
        guard hasValue else { return nil }
        return WidgetNodeModifiers(
            padding: padding,
            background: background,
            foregroundHex: foregroundHex,
            cornerRadius: cornerRadius,
            frame: frame,
            font: font,
            weight: weight,
            design: design,
            lineLimit: lineLimit,
            opacity: opacity,
            border: border,
            accentable: accentable,
            monospacedDigit: monospacedDigit
        )
    }

    private static func textNode(
        _ value: String,
        size: Double = 14,
        weight: WidgetFontWeight = .regular,
        color: String? = nil,
        design: WidgetFontDesign = .default,
        lineLimit: Int? = nil,
        monospacedDigit: Bool? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .text,
            text: value,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(size),
                weight: weight,
                design: design,
                lineLimit: lineLimit,
                accentable: accentable,
                monospacedDigit: monospacedDigit
            )
        )
    }

    private static func symbolNode(
        _ name: String,
        size: Double = 14,
        weight: WidgetFontWeight = .regular,
        color: String? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .symbol,
            systemName: name,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(size),
                weight: weight,
                accentable: accentable
            )
        )
    }

    private static func badgeNode(
        _ value: String,
        systemName: String? = nil,
        color: String,
        background: String,
        size: Double = 11,
        weight: WidgetFontWeight = .semibold,
        padding: Double = 5,
        cornerRadius: Double = 7
    ) -> WidgetNode {
        WidgetNode(
            type: .badge,
            text: value,
            systemName: systemName,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                foregroundHex: color,
                cornerRadius: cornerRadius,
                font: .size(size),
                weight: weight
            )
        )
    }

    private static func vstackNode(
        _ children: [WidgetNode],
        spacing: Double = 8,
        alignment: WidgetAlignment = .leading,
        padding: Double? = nil,
        background: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        border: WidgetBorder? = nil,
        accentable: Bool? = nil,
        url: String? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: spacing,
            alignment: alignment,
            children: children,
            url: url,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                cornerRadius: cornerRadius,
                frame: frame,
                border: border,
                accentable: accentable
            )
        )
    }

    private static func hstackNode(
        _ children: [WidgetNode],
        spacing: Double = 8,
        alignment: WidgetAlignment = .center,
        padding: Double? = nil,
        background: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        border: WidgetBorder? = nil,
        accentable: Bool? = nil,
        url: String? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: spacing,
            alignment: alignment,
            children: children,
            url: url,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                cornerRadius: cornerRadius,
                frame: frame,
                border: border,
                accentable: accentable
            )
        )
    }

    private static func gridNode(
        _ children: [WidgetNode],
        columns: Int,
        spacing: Double = 8,
        alignment: WidgetAlignment = .leading,
        padding: Double? = nil,
        background: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .grid,
            spacing: spacing,
            alignment: alignment,
            children: children,
            columns: columns,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                cornerRadius: cornerRadius,
                frame: frame,
                accentable: accentable
            )
        )
    }

    private static func zstackNode(
        _ children: [WidgetNode],
        alignment: WidgetAlignment = .center,
        padding: Double? = nil,
        background: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .zstack,
            alignment: alignment,
            children: children,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                cornerRadius: cornerRadius,
                frame: frame,
                accentable: accentable
            )
        )
    }

    private static func gaugeNode(
        label: String,
        value: Double? = nil,
        valueTemplate: String? = nil,
        minValue: Double = 0,
        maxValue: Double = 1,
        style: WidgetGaugeStyle = .linear,
        color: String? = nil,
        frame: WidgetFrame? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .gauge,
            label: label,
            value: value,
            valueTemplate: valueTemplate,
            minValue: minValue,
            maxValue: maxValue,
            gaugeStyle: style,
            modifiers: makeModifiers(
                foregroundHex: color,
                frame: frame,
                accentable: accentable
            )
        )
    }

    private static func sparklineNode(
        valuesKey: String,
        color: String,
        height: Double = 60,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .sparkline,
            valuesKey: valuesKey,
            modifiers: makeModifiers(
                foregroundHex: color,
                frame: WidgetFrame(height: height, maxWidth: "infinity"),
                accentable: accentable
            )
        )
    }

    private static func chartNode(
        valuesKey: String,
        chartType: WidgetChartType = .bar,
        labelsKey: String? = nil,
        showAxes: Bool = false,
        color: String,
        height: Double = 120,
        frameMaxWidth: String? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .chart,
            valuesKey: valuesKey,
            chartType: chartType,
            labelsKey: labelsKey,
            showAxes: showAxes,
            modifiers: makeModifiers(
                foregroundHex: color,
                frame: WidgetFrame(height: height, maxWidth: frameMaxWidth),
                accentable: accentable
            )
        )
    }

    private static func liveDateNode(
        target: String? = nil,
        style: WidgetLiveDateStyle,
        size: Double,
        weight: WidgetFontWeight = .bold,
        color: String? = nil,
        design: WidgetFontDesign = .rounded,
        lineLimit: Int? = nil,
        monospacedDigit: Bool? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .liveDate,
            targetDate: target,
            dateStyle: style,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(size),
                weight: weight,
                design: design,
                lineLimit: lineLimit,
                accentable: accentable,
                monospacedDigit: monospacedDigit
            )
        )
    }

    private static func buttonNode(
        symbol: String,
        label: String,
        action: WidgetNodeAction,
        color: String? = nil,
        background: String? = nil,
        padding: Double = 8,
        cornerRadius: Double = 10,
        size: Double = 13,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .button,
            systemName: symbol,
            label: label,
            action: action,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                foregroundHex: color,
                cornerRadius: cornerRadius,
                font: .size(size),
                weight: .semibold,
                lineLimit: 1,
                accentable: accentable
            )
        )
    }

    private static func toggleNode(
        symbol: String,
        label: String,
        stateKey: String,
        defaultValue: Bool = false,
        color: String? = nil,
        size: Double = 12,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .toggle,
            systemName: symbol,
            label: label,
            value: defaultValue ? 1 : 0,
            stateKey: stateKey,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(size),
                accentable: accentable
            )
        )
    }

    private static func shapeNode(
        kind: WidgetShapeKind,
        color: String,
        width: Double? = nil,
        height: Double? = nil,
        maxWidth: String? = nil,
        cornerRadius: Double? = nil,
        opacity: Double? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        let frame: WidgetFrame? = (width != nil || height != nil || maxWidth != nil)
            ? WidgetFrame(width: width, height: height, maxWidth: maxWidth)
            : nil
        return WidgetNode(
            type: .shape,
            shapeKind: kind,
            cornerRadius: cornerRadius,
            modifiers: makeModifiers(
                foregroundHex: color,
                frame: frame,
                opacity: opacity,
                accentable: accentable
            )
        )
    }

    private static func imageNode(
        url: String,
        systemName: String,
        label: String? = nil,
        contentMode: WidgetImageContentMode = .fill,
        height: Double? = nil,
        maxWidth: String? = nil,
        cornerRadius: Double? = nil,
        color: String? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        let frame: WidgetFrame? = (height != nil || maxWidth != nil) ? WidgetFrame(height: height, maxWidth: maxWidth) : nil
        return WidgetNode(
            type: .image,
            systemName: systemName,
            label: label,
            imageURL: url,
            contentMode: contentMode,
            modifiers: makeModifiers(
                foregroundHex: color,
                cornerRadius: cornerRadius,
                frame: frame,
                accentable: accentable
            )
        )
    }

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
