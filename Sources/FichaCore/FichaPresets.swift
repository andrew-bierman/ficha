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
    /// All 100 built-in presets with gallery metadata, grouped by category order.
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

        // MARK: Liquid Glass Multi-Family Showcase (15)
        PresetCatalogEntry(
            document: glassSystemPulse,
            category: .developerDashboards,
            subtitle: "Liquid Glass system telemetry with live CPU, memory, and latency sparklines across small, medium, large, and extra large",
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
            subtitle: "Liquid Glass weather briefing with hourly curve, conditions, and UV gauge across Home Screen and Lock Screen",
            tags: ["liquid glass", "weather", "temperature", "chart", "uv", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassRoHealthReadiness,
            category: .interactiveHabits,
            subtitle: "Clinical-precision Liquid Glass readiness ring, sleep, HRV trend, and daily check-in toggle",
            tags: ["liquid glass", "health", "readiness", "hrv", "sleep", "vitals", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassWidgetsmithClockCalendar,
            category: .clocksTime,
            subtitle: "Widgetsmith-style Liquid Glass clock paired with today's schedule across small, medium, large, desktop, and Lock Screen",
            tags: ["liquid glass", "clock", "calendar", "agenda", "schedule", "widgetsmith", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassStandByNightstand,
            category: .lockScreenStandBy,
            subtitle: "Accentable Liquid Glass StandBy and Lock Screen nightstand with alarm, weather, and day progress ring",
            tags: ["liquid glass", "standby", "lock screen", "nightstand", "clock", "alarm", "accentable", "accessory"]
        ),
        PresetCatalogEntry(
            document: glassFlightBoardingPass,
            category: .countdownsProgress,
            subtitle: "Liquid Glass boarding pass with live countdown timer, gate/seat pills, readiness bar, and pre-flight checklist",
            tags: ["liquid glass", "flight", "travel", "boarding", "countdown", "timer", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassHydrationMedication,
            category: .interactiveHabits,
            subtitle: "Interactive Liquid Glass hydration ring with +/- counters, AM/PM dose toggles, and 7-day adherence chart",
            tags: ["liquid glass", "hydration", "medication", "dose", "health", "interactive", "chart", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassMarketPortfolioPulse,
            category: .financeMarkets,
            subtitle: "Liquid Glass portfolio value, daily P&L sparkline, and multi-asset watchlist across Home Screen and Lock Screen",
            tags: ["liquid glass", "finance", "stocks", "portfolio", "markets", "sparkline", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassAirQualityUVIndex,
            category: .weatherEnvironment,
            subtitle: "Liquid Glass AQI dial, PM2.5, UV gauge, and hourly air quality bars across small, medium, large, and Lock Screen",
            tags: ["liquid glass", "aqi", "air quality", "uv", "weather", "environment", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassDeployPipelineOps,
            category: .developerDashboards,
            subtitle: "Liquid Glass production uptime, P95 latency sparkline, and 7-day deploy velocity across small through extra large",
            tags: ["liquid glass", "devops", "deploy", "ci", "uptime", "latency", "developer", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassCommandLauncher,
            category: .quickLaunchers,
            subtitle: "Liquid Glass deep-link launcher dock with quick-capture counter across small, medium, and large",
            tags: ["liquid glass", "launcher", "dock", "shortcuts", "links", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassEditorialQuotePhoto,
            category: .quotesNotesPhotos,
            subtitle: "Liquid Glass serif editorial quote with rotating timeline entries, reflection prompt, and save toggle",
            tags: ["liquid glass", "quote", "editorial", "serif", "reflection", "rotation", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassYearHorizonRings,
            category: .countdownsProgress,
            subtitle: "Liquid Glass circular capacity rings for live day, month, and year progress across small, medium, and large",
            tags: ["liquid glass", "progress", "rings", "year", "month", "day", "horizon", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassSmartHomeControl,
            category: .quickLaunchers,
            subtitle: "Liquid Glass climate readout, interactive room/scene toggles, and hourly energy chart across small, medium, and large",
            tags: ["liquid glass", "smart home", "climate", "scenes", "energy", "interactive", "family layouts"]
        ),

        // MARK: Liquid Glass Studio Expansion (10)
        PresetCatalogEntry(
            document: glassRoSleepRecovery,
            category: .interactiveHabits,
            subtitle: "Ro-class Liquid Glass sleep score ring, Deep/REM stages, 7-night bar chart, and rested check-in across Home & Lock Screen",
            tags: ["liquid glass", "sleep", "recovery", "health", "stages", "chart", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassWidgetsmithWorldClock,
            category: .clocksTime,
            subtitle: "Widgetsmith-style Liquid Glass multi-city world clock across small, medium, large, desktop extra large, and Lock Screen",
            tags: ["liquid glass", "world clock", "time zones", "cities", "widgetsmith", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassPomodoroDeepWork,
            category: .clocksTime,
            subtitle: "Liquid Glass live Pomodoro sprint timer with completion counter, weekly focus chart, and Lock Screen rings",
            tags: ["liquid glass", "pomodoro", "timer", "focus", "sprint", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassSavingsMilestone,
            category: .financeMarkets,
            subtitle: "Liquid Glass savings vault ring, monthly deposit pace, balance growth chart, and quick boost button",
            tags: ["liquid glass", "savings", "finance", "goal", "vault", "chart", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassGitHubPRVelocity,
            category: .developerDashboards,
            subtitle: "Liquid Glass GitHub PR merge velocity, CI pass rate trend, and open PRs across small through desktop extra large",
            tags: ["liquid glass", "github", "pr", "ci", "devops", "velocity", "developer", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassGoldenHourSolar,
            category: .weatherEnvironment,
            subtitle: "Liquid Glass sunrise, solar noon, golden hour countdown, and daylight arc across Home Screen and Lock Screen",
            tags: ["liquid glass", "golden hour", "sunrise", "sunset", "solar", "weather", "photography", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassFramedPhotoGlass,
            category: .quotesNotesPhotos,
            subtitle: "Widgetsmith-style Liquid Glass photo frame with floating glass caption, location badge, and camera metadata",
            tags: ["liquid glass", "photo", "frame", "caption", "camera", "widgetsmith", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassHabitStreakMatrix,
            category: .interactiveHabits,
            subtitle: "Liquid Glass habit streak flame counter, interactive daily habit toggles, and 7-day completion trend",
            tags: ["liquid glass", "streak", "habits", "interactive", "toggles", "chart", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassCountdownAtelier,
            category: .countdownsProgress,
            subtitle: "Liquid Glass event countdown atelier with live relative timers, readiness rings, and multi-milestone cards",
            tags: ["liquid glass", "countdown", "milestones", "events", "timer", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassLockScreenVitalStrip,
            category: .lockScreenStandBy,
            subtitle: "Accentable Liquid Glass executive StandBy and Lock Screen strip with next meeting, weather, and unread badge",
            tags: ["liquid glass", "lock screen", "standby", "executive", "agenda", "accentable", "accessory"]
        ),

        // MARK: Liquid Glass Atelier Expansion (10)
        PresetCatalogEntry(
            document: glassMorningBriefing,
            category: .clocksTime,
            subtitle: "Live greeting, clock, day-elapsed ring, weather pill, and top schedule across small through desktop extra large and Lock Screen",
            tags: ["liquid glass", "morning", "briefing", "greeting", "clock", "agenda", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassYearProgressEditorial,
            category: .countdownsProgress,
            subtitle: "Widgetsmith-style editorial Liquid Glass day, month, and year percentages with live progress rings across Home & Lock Screen",
            tags: ["liquid glass", "year", "month", "day", "percent", "editorial", "rings", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassRoBiometricsVitals,
            category: .interactiveHabits,
            subtitle: "Ro-class clinical Liquid Glass VO2 Max, resting heart rate, SpO2, 7-day HRV trend, and check-in toggle",
            tags: ["liquid glass", "biometrics", "vitals", "vo2", "spo2", "hrv", "health", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassInteractiveReadingLog,
            category: .interactiveHabits,
            subtitle: "Interactive Liquid Glass daily reading page tracker with +/- buttons, goal progress bar, and 7-day bar chart",
            tags: ["liquid glass", "reading", "books", "pages", "tracker", "interactive", "chart", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassPodcastNowPlaying,
            category: .quotesNotesPhotos,
            subtitle: "Liquid Glass podcast studio card with episode artwork, chapter progress bar, and interactive bookmark toggle",
            tags: ["liquid glass", "podcast", "audio", "media", "episode", "artwork", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassSolarMoonPhase,
            category: .weatherEnvironment,
            subtitle: "Liquid Glass lunar illumination ring, moon phase, sunrise/sunset arc, daylight duration, and blue hour times",
            tags: ["liquid glass", "moon", "lunar", "solar", "sunrise", "sunset", "astronomy", "weather", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassCryptoMultiChainPulse,
            category: .financeMarkets,
            subtitle: "Liquid Glass digital asset desk with BTC/ETH/SOL/LINK prices, dominance, gas readout, and 7-day trajectory",
            tags: ["liquid glass", "crypto", "bitcoin", "ethereum", "markets", "finance", "sparkline", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassServerClusterTelemetry,
            category: .developerDashboards,
            subtitle: "Liquid Glass cluster uptime, p50/p95/p99 latency badges, pod capacity gauge, and throughput area chart",
            tags: ["liquid glass", "cluster", "server", "devops", "latency", "uptime", "telemetry", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassFocusQuickDock,
            category: .quickLaunchers,
            subtitle: "Liquid Glass deep-link studio command dock with live greeting header and interactive focus-mode toggle",
            tags: ["liquid glass", "dock", "launcher", "shortcuts", "focus", "greeting", "interactive", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassStandByChronograph,
            category: .lockScreenStandBy,
            subtitle: "Accentable Liquid Glass StandBy chronograph with live greeting, day-elapsed ring, alarm, and desktop display",
            tags: ["liquid glass", "standby", "chronograph", "lock screen", "greeting", "alarm", "accentable", "accessory"]
        ),

        // MARK: Liquid Glass Centennial Expansion (15 -> 100 Total Presets, 50 Liquid Glass)
        PresetCatalogEntry(
            document: glassAnalogChronoDesk,
            category: .clocksTime,
            subtitle: "Executive Liquid Glass desktop & StandBy chronograph with 24h/12h clock, calendar week, and day progress ring",
            tags: ["liquid glass", "chrono", "clock", "desk", "week", "greeting", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassTimezoneOverlapBar,
            category: .clocksTime,
            subtitle: "Liquid Glass distributed team timezone grid across SF, NYC, London, and Tokyo with live overlap bar",
            tags: ["liquid glass", "timezones", "team", "remote", "world clock", "overlap", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassQuarterOKRTracker,
            category: .countdownsProgress,
            subtitle: "Liquid Glass quarterly OKR scorecard with weighted key-result gauges and live monthly pacing",
            tags: ["liquid glass", "okr", "goals", "quarter", "milestones", "progress", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassMarathonTrainingArc,
            category: .countdownsProgress,
            subtitle: "Liquid Glass marathon race-day countdown with weekly mileage gauge, pace readout, and 7-day run chart",
            tags: ["liquid glass", "marathon", "running", "race", "countdown", "training", "chart", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassRoMacroNutrition,
            category: .interactiveHabits,
            subtitle: "Ro-class Liquid Glass calorie ring, protein/carb/fat macro bars, interactive +25g/+250 kcal buttons, and meal check-in",
            tags: ["liquid glass", "macros", "nutrition", "protein", "calories", "health", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassMeditationBreathwork,
            category: .interactiveHabits,
            subtitle: "Liquid Glass breathwork & mindfulness tracker with interactive minute buttons, 7-day calm chart, and wind-down toggle",
            tags: ["liquid glass", "meditation", "breathwork", "mindfulness", "calm", "interactive", "chart", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassTravelCompanionDock,
            category: .quickLaunchers,
            subtitle: "Liquid Glass travel launcher dock with destination clock, currency rate, deep-link tiles, and packing toggle",
            tags: ["liquid glass", "travel", "dock", "launcher", "maps", "wallet", "interactive", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassAICreditsUsageDeck,
            category: .developerDashboards,
            subtitle: "Liquid Glass AI token budget, daily spend gauge, p95 TTFT latency, tok/s throughput, and 7-day volume chart",
            tags: ["liquid glass", "ai", "llm", "tokens", "spend", "latency", "developer", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassIncidentSLABoard,
            category: .developerDashboards,
            subtitle: "Liquid Glass SRE on-call board with 30-day SLA error budget ring, active incidents, MTTR, and weekly alert chart",
            tags: ["liquid glass", "sre", "on-call", "sla", "incidents", "mttr", "devops", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassAlpineSnowPowder,
            category: .weatherEnvironment,
            subtitle: "Liquid Glass mountain snow report with 24h fresh powder, base depth, summit temp, lift status, and 7-day snowfall chart",
            tags: ["liquid glass", "snow", "powder", "ski", "mountain", "weather", "chart", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassMarineTideSwell,
            category: .weatherEnvironment,
            subtitle: "Liquid Glass coastal surf & marine card with swell period, wind, water temp, high/low tides, and hourly tide curve",
            tags: ["liquid glass", "surf", "tide", "swell", "ocean", "marine", "weather", "chart", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassMonthlyBudgetEnvelope,
            category: .financeMarkets,
            subtitle: "Liquid Glass monthly spend envelopes with safe-to-spend daily balance, interactive -$15 log button, and category gauges",
            tags: ["liquid glass", "budget", "envelopes", "spending", "finance", "interactive", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassDividendYieldTracker,
            category: .financeMarkets,
            subtitle: "Liquid Glass annual dividend income, portfolio yield, next ex-dividend payout pill, and quarterly payout chart",
            tags: ["liquid glass", "dividends", "yield", "income", "finance", "investing", "chart", "extraLarge", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassDailyJournalPrompt,
            category: .quotesNotesPhotos,
            subtitle: "Rotating multi-entry Liquid Glass serif daily journal prompt with live greeting, gratitude toggle, and entry counter",
            tags: ["liquid glass", "journal", "prompt", "reflection", "gratitude", "serif", "rotation", "interactive", "family layouts"]
        ),
        PresetCatalogEntry(
            document: glassCentennialStandBySuite,
            category: .lockScreenStandBy,
            subtitle: "All-7-family Liquid Glass & StandBy command suite combining live clock, greeting, day/year rings, weather, and next event",
            tags: ["liquid glass", "standby", "lock screen", "suite", "clock", "greeting", "extraLarge", "accentable", "accessory"]
        )
    ]

    /// Flat list of all 100 preset documents (preserves `FichaPresets.all` API and storage seeding).
    public static let all: [WidgetDocument] = catalog.map(\.document)

    public static func entries(for category: PresetCategory) -> [PresetCatalogEntry] {
        catalog.filter { $0.category == category }
    }
}
