import Foundation

/// WidgetKit daily timeline-reload budget health classification.
/// iOS and macOS WidgetKit typically allow ~40-70 timeline reloads per widget per day.
public enum FichaReloadBudgetHealth: String, Codable, CaseIterable, Sendable, Hashable {
    /// <= 48 reloads/day (`refreshMinutes >= 30`): safely inside WidgetKit's daily budget.
    case optimal
    /// 49...96 reloads/day (`15 <= refreshMinutes < 30`): workable for active widgets, may throttle overnight.
    case moderate
    /// > 96 reloads/day (`refreshMinutes < 15`): likely to be throttled by WidgetKit.
    case aggressive
}

/// One actionable timeline or Smart Stack recommendation produced by `FichaSmartStackAdvisor`.
public struct FichaSmartStackRecommendation: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let detail: String

    public init(id: String, title: String, detail: String) {
        self.id = id
        self.title = title
        self.detail = detail
    }
}

/// WidgetKit timeline-budget and Smart Stack relevance assessment for a single `WidgetDocument`.
public struct FichaSmartStackAdvice: Codable, Equatable, Sendable {
    public let documentID: UUID
    public let documentName: String
    public let refreshMinutes: Int
    public let estimatedDailyReloads: Int
    public let budgetHealth: FichaReloadBudgetHealth
    public let recommendedRefreshMinutes: Int
    public let hasLiveDateNode: Bool
    public let hasMultiEntryTimeline: Bool
    public let hasSmartStackRelevance: Bool
    public let hasRemoteDataSource: Bool
    public let usesClockTokens: Bool
    public let supportedFamilyCount: Int
    public let recommendations: [FichaSmartStackRecommendation]

    public init(
        documentID: UUID,
        documentName: String,
        refreshMinutes: Int,
        estimatedDailyReloads: Int,
        budgetHealth: FichaReloadBudgetHealth,
        recommendedRefreshMinutes: Int,
        hasLiveDateNode: Bool,
        hasMultiEntryTimeline: Bool,
        hasSmartStackRelevance: Bool,
        hasRemoteDataSource: Bool,
        usesClockTokens: Bool,
        supportedFamilyCount: Int,
        recommendations: [FichaSmartStackRecommendation]
    ) {
        self.documentID = documentID
        self.documentName = documentName
        self.refreshMinutes = refreshMinutes
        self.estimatedDailyReloads = estimatedDailyReloads
        self.budgetHealth = budgetHealth
        self.recommendedRefreshMinutes = recommendedRefreshMinutes
        self.hasLiveDateNode = hasLiveDateNode
        self.hasMultiEntryTimeline = hasMultiEntryTimeline
        self.hasSmartStackRelevance = hasSmartStackRelevance
        self.hasRemoteDataSource = hasRemoteDataSource
        self.usesClockTokens = usesClockTokens
        self.supportedFamilyCount = supportedFamilyCount
        self.recommendations = recommendations
    }
}

/// Aggregated WidgetKit reload-budget and Smart Stack adoption summary across a catalog of widgets.
public struct FichaSmartStackCatalogSummary: Codable, Equatable, Sendable {
    public let totalDocuments: Int
    public let optimalBudgetCount: Int
    public let moderateBudgetCount: Int
    public let aggressiveBudgetCount: Int
    public let smartStackEnabledCount: Int
    public let multiEntryTimelineCount: Int
    public let liveDateWidgetCount: Int
    public let averageEstimatedDailyReloads: Double
    public let advices: [FichaSmartStackAdvice]

    public init(
        totalDocuments: Int,
        optimalBudgetCount: Int,
        moderateBudgetCount: Int,
        aggressiveBudgetCount: Int,
        smartStackEnabledCount: Int,
        multiEntryTimelineCount: Int,
        liveDateWidgetCount: Int,
        averageEstimatedDailyReloads: Double,
        advices: [FichaSmartStackAdvice]
    ) {
        self.totalDocuments = totalDocuments
        self.optimalBudgetCount = optimalBudgetCount
        self.moderateBudgetCount = moderateBudgetCount
        self.aggressiveBudgetCount = aggressiveBudgetCount
        self.smartStackEnabledCount = smartStackEnabledCount
        self.multiEntryTimelineCount = multiEntryTimelineCount
        self.liveDateWidgetCount = liveDateWidgetCount
        self.averageEstimatedDailyReloads = averageEstimatedDailyReloads
        self.advices = advices
    }
}

/// Analyzes `WidgetDocument` refresh cadence, live-date nodes, multi-entry timelines, and Smart Stack
/// relevance hints against WidgetKit's daily reload budget.
public enum FichaSmartStackAdvisor {
    /// Target reload ceiling (48 reloads/day = every 30 minutes) that stays safely inside WidgetKit's budget.
    public static let recommendedMaxDailyReloads = 48
    /// Moderate ceiling (96 reloads/day = every 15 minutes) above which WidgetKit throttling is likely.
    public static let warningMaxDailyReloads = 96

    private static let clockTokenMarkers: [String] = [
        "{{date.time}}",
        "{{date.hour}}",
        "{{date.minute}}",
        "{{date.greeting}}",
        "{{date.dayPercent}}"
    ]

    /// Evaluates one `WidgetDocument` for WidgetKit budget safety and Smart Stack readiness.
    public static func analyze(_ document: WidgetDocument) -> FichaSmartStackAdvice {
        let clampedMinutes = max(1, document.refreshMinutes)
        let dailyReloads = Int((1440.0 / Double(clampedMinutes)).rounded())
        let budgetHealth: FichaReloadBudgetHealth
        if dailyReloads <= recommendedMaxDailyReloads {
            budgetHealth = .optimal
        } else if dailyReloads <= warningMaxDailyReloads {
            budgetHealth = .moderate
        } else {
            budgetHealth = .aggressive
        }

        let supportedFamilyCount: Int
        if let layouts = document.familyLayouts, !layouts.isEmpty {
            supportedFamilyCount = layouts[document.family] == nil ? layouts.count + 1 : layouts.count
        } else {
            supportedFamilyCount = 1
        }
        var hasLiveDate = false
        var usesClockTokens = false

        func containsClockMarker(_ field: String?) -> Bool {
            guard let field, field.contains("{{") else { return false }
            return clockTokenMarkers.contains(where: { field.contains($0) })
        }

        func inspect(_ node: WidgetNode) {
            if hasLiveDate && usesClockTokens { return }
            if node.type == .liveDate {
                hasLiveDate = true
            }
            if !usesClockTokens {
                if containsClockMarker(node.text)
                    || containsClockMarker(node.label)
                    || containsClockMarker(node.valueTemplate) {
                    usesClockTokens = true
                }
            }
            if hasLiveDate && usesClockTokens { return }
            if let children = node.children {
                for child in children {
                    inspect(child)
                    if hasLiveDate && usesClockTokens { return }
                }
            }
        }

        inspect(document.root)
        if !(hasLiveDate && usesClockTokens), let layouts = document.familyLayouts {
            for layoutRoot in layouts.values {
                inspect(layoutRoot)
                if hasLiveDate && usesClockTokens { break }
            }
        }

        let hasMultiEntry = !(document.entriesPath?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        let hasSmartStack = document.relevance != nil
        let hasRemoteData = !(document.dataSource?.url?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)

        var recommendations: [FichaSmartStackRecommendation] = []
        var recommendedMinutes = document.refreshMinutes

        if budgetHealth == .aggressive {
            let suggested = (usesClockTokens || hasRemoteData) ? 15 : 30
            recommendedMinutes = max(recommendedMinutes, suggested)
            recommendations.append(FichaSmartStackRecommendation(
                id: "budget.aggressive-refresh",
                title: "Reduce Reload Frequency",
                detail: "Refreshing every \(document.refreshMinutes)m requires ~\(dailyReloads) reloads/day, which exceeds WidgetKit's typical daily budget. Raise refreshMinutes to at least \(suggested)m."
            ))
        }

        if hasLiveDate && !usesClockTokens && !hasRemoteData && !hasMultiEntry && document.refreshMinutes < 60 {
            recommendedMinutes = max(recommendedMinutes, 60)
            recommendations.append(FichaSmartStackRecommendation(
                id: "budget.live-date-self-updating",
                title: "Let Live Date Tick Automatically",
                detail: "Live Date nodes update natively on the system without timeline reloads. Increasing refreshMinutes to 60m+ preserves battery and reload budget."
            ))
        }

        if hasRemoteData && !hasMultiEntry && document.refreshMinutes < 30 {
            recommendations.append(FichaSmartStackRecommendation(
                id: "timeline.batch-entries",
                title: "Batch Upcoming Entries",
                detail: "Configure entriesPath to return multiple future timeline entries per fetch so WidgetKit advances smoothly without frequent network reloads."
            ))
        }

        if !hasSmartStack && (hasRemoteData || hasMultiEntry || hasLiveDate) {
            recommendations.append(FichaSmartStackRecommendation(
                id: "smartstack.enable-relevance",
                title: "Add Smart Stack Relevance",
                detail: "Set a Smart Stack relevance score and duration so iOS surfaces this widget proactively when timely updates occur."
            ))
        }

        return FichaSmartStackAdvice(
            documentID: document.id,
            documentName: document.name,
            refreshMinutes: document.refreshMinutes,
            estimatedDailyReloads: dailyReloads,
            budgetHealth: budgetHealth,
            recommendedRefreshMinutes: recommendedMinutes,
            hasLiveDateNode: hasLiveDate,
            hasMultiEntryTimeline: hasMultiEntry,
            hasSmartStackRelevance: hasSmartStack,
            hasRemoteDataSource: hasRemoteData,
            usesClockTokens: usesClockTokens,
            supportedFamilyCount: supportedFamilyCount,
            recommendations: recommendations
        )
    }

    /// Evaluates a full catalog of `WidgetDocument` specs and aggregates budget and Smart Stack stats in one pass.
    public static func analyzeCatalog(_ documents: [WidgetDocument] = FichaPresets.all) -> FichaSmartStackCatalogSummary {
        var advices: [FichaSmartStackAdvice] = []
        advices.reserveCapacity(documents.count)
        var optimal = 0
        var moderate = 0
        var aggressive = 0
        var smartStack = 0
        var multiEntry = 0
        var liveDate = 0
        var totalReloads = 0

        for document in documents {
            let advice = analyze(document)
            advices.append(advice)
            switch advice.budgetHealth {
            case .optimal: optimal += 1
            case .moderate: moderate += 1
            case .aggressive: aggressive += 1
            }
            if advice.hasSmartStackRelevance { smartStack += 1 }
            if advice.hasMultiEntryTimeline { multiEntry += 1 }
            if advice.hasLiveDateNode { liveDate += 1 }
            totalReloads += advice.estimatedDailyReloads
        }

        let avgReloads = advices.isEmpty ? 0 : Double(totalReloads) / Double(advices.count)

        return FichaSmartStackCatalogSummary(
            totalDocuments: advices.count,
            optimalBudgetCount: optimal,
            moderateBudgetCount: moderate,
            aggressiveBudgetCount: aggressive,
            smartStackEnabledCount: smartStack,
            multiEntryTimelineCount: multiEntry,
            liveDateWidgetCount: liveDate,
            averageEstimatedDailyReloads: avgReloads,
            advices: advices
        )
    }
}
