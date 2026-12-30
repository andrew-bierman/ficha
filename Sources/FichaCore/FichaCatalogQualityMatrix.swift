import Foundation

/// Structural and HIG quality metrics for a single family layout inside a `WidgetDocument`.
public struct FichaFamilyLayoutMetrics: Codable, Equatable, Sendable {
    public let family: WidgetFamilyKind
    public let nodeCount: Int
    public let maxDepth: Int
    public let hasAccentableNode: Bool
    public let usesLiquidGlassSurface: Bool
    public let usesMonospacedDigits: Bool
    public let interactiveNodeCount: Int

    public init(
        family: WidgetFamilyKind,
        nodeCount: Int,
        maxDepth: Int,
        hasAccentableNode: Bool,
        usesLiquidGlassSurface: Bool,
        usesMonospacedDigits: Bool,
        interactiveNodeCount: Int
    ) {
        self.family = family
        self.nodeCount = nodeCount
        self.maxDepth = maxDepth
        self.hasAccentableNode = hasAccentableNode
        self.usesLiquidGlassSurface = usesLiquidGlassSurface
        self.usesMonospacedDigits = usesMonospacedDigits
        self.interactiveNodeCount = interactiveNodeCount
    }
}

/// Combined validation, sizing audit, and multi-family capability report for one `WidgetDocument`.
public struct FichaDocumentQualityScore: Codable, Equatable, Sendable {
    public let documentID: UUID
    public let documentName: String
    public let supportedFamilies: [WidgetFamilyKind]
    public let isLiquidGlass: Bool
    public let isInteractive: Bool
    public let isMultiFamily: Bool
    public let familyMetrics: [FichaFamilyLayoutMetrics]
    public let validationErrorCount: Int
    public let auditErrorCount: Int
    public let auditWarningCount: Int

    public var isProductionReady: Bool {
        validationErrorCount == 0 && auditErrorCount == 0 && auditWarningCount == 0
    }

    public init(
        documentID: UUID,
        documentName: String,
        supportedFamilies: [WidgetFamilyKind],
        isLiquidGlass: Bool,
        isInteractive: Bool,
        isMultiFamily: Bool,
        familyMetrics: [FichaFamilyLayoutMetrics],
        validationErrorCount: Int,
        auditErrorCount: Int,
        auditWarningCount: Int
    ) {
        self.documentID = documentID
        self.documentName = documentName
        self.supportedFamilies = supportedFamilies
        self.isLiquidGlass = isLiquidGlass
        self.isInteractive = isInteractive
        self.isMultiFamily = isMultiFamily
        self.familyMetrics = familyMetrics
        self.validationErrorCount = validationErrorCount
        self.auditErrorCount = auditErrorCount
        self.auditWarningCount = auditWarningCount
    }
}

/// Catalog-wide WidgetKit coverage and structural quality summary across all inspected documents.
public struct FichaCatalogQualitySummary: Codable, Equatable, Sendable {
    public let totalPresets: Int
    public let productionReadyPresets: Int
    public let liquidGlassPresets: Int
    public let multiFamilyPresets: Int
    public let interactivePresets: Int
    public let presetsPerFamily: [String: Int]
    public let maxTreeDepthObserved: Int
    public let maxNodeCountObserved: Int
    public let documents: [FichaDocumentQualityScore]

    public init(
        totalPresets: Int,
        productionReadyPresets: Int,
        liquidGlassPresets: Int,
        multiFamilyPresets: Int,
        interactivePresets: Int,
        presetsPerFamily: [String: Int],
        maxTreeDepthObserved: Int,
        maxNodeCountObserved: Int,
        documents: [FichaDocumentQualityScore]
    ) {
        self.totalPresets = totalPresets
        self.productionReadyPresets = productionReadyPresets
        self.liquidGlassPresets = liquidGlassPresets
        self.multiFamilyPresets = multiFamilyPresets
        self.interactivePresets = interactivePresets
        self.presetsPerFamily = presetsPerFamily
        self.maxTreeDepthObserved = maxTreeDepthObserved
        self.maxNodeCountObserved = maxNodeCountObserved
        self.documents = documents
    }
}

/// Analyzes single `WidgetDocument` trees and entire catalogs for WidgetKit family coverage,
/// Liquid Glass adoption, tree complexity headroom, and production-readiness gates.
public enum FichaCatalogQualityAnalyzer {
    /// Computes node count, tree depth, accentability, glass surface, typography, and interactivity metrics.
    public static func metrics(for root: WidgetNode, family: WidgetFamilyKind) -> FichaFamilyLayoutMetrics {
        var nodeCount = 0
        var maxDepth = 0
        var hasAccentable = false
        var usesGlassSurface = false
        var usesMonospaced = false
        var interactiveCount = 0

        func visit(_ node: WidgetNode, depth: Int) {
            nodeCount += 1
            if depth > maxDepth { maxDepth = depth }
            if node.modifiers?.accentable == true { hasAccentable = true }
            if node.modifiers?.surface == .liquidGlass { usesGlassSurface = true }
            if node.modifiers?.monospacedDigit == true { usesMonospaced = true }
            if node.type == .button || node.type == .toggle { interactiveCount += 1 }
            for child in node.children ?? [] {
                visit(child, depth: depth + 1)
            }
        }

        visit(root, depth: 1)

        return FichaFamilyLayoutMetrics(
            family: family,
            nodeCount: nodeCount,
            maxDepth: maxDepth,
            hasAccentableNode: hasAccentable,
            usesLiquidGlassSurface: usesGlassSurface,
            usesMonospacedDigits: usesMonospaced,
            interactiveNodeCount: interactiveCount
        )
    }

    /// Evaluates one `WidgetDocument` against `FichaValidator`, `FichaLayoutAuditor`, and per-family tree metrics.
    public static func analyze(_ document: WidgetDocument) -> FichaDocumentQualityScore {
        let families = FichaTimelinePlanner.supportedFamilies(for: document)
        let familyMetrics = families.map { family in
            metrics(for: document.resolvedRoot(for: family), family: family)
        }
        let validationErrors = FichaValidator().validate(document)
        let auditFindings = FichaLayoutAuditor().audit(document)
        let auditErrors = auditFindings.filter { $0.severity == .error }.count
        let auditWarnings = auditFindings.filter { $0.severity == .warning }.count

        let isLiquidGlass = document.resolvedBackground.type == .liquidGlass
            || familyMetrics.contains { $0.usesLiquidGlassSurface }
        let isInteractive = familyMetrics.contains { $0.interactiveNodeCount > 0 }
        let isMultiFamily = families.count > 1

        return FichaDocumentQualityScore(
            documentID: document.id,
            documentName: document.name,
            supportedFamilies: families,
            isLiquidGlass: isLiquidGlass,
            isInteractive: isInteractive,
            isMultiFamily: isMultiFamily,
            familyMetrics: familyMetrics,
            validationErrorCount: validationErrors.count,
            auditErrorCount: auditErrors,
            auditWarningCount: auditWarnings
        )
    }

    /// Produces a serializable quality and WidgetKit coverage report across `documents`.
    public static func summarize(_ documents: [WidgetDocument] = FichaPresets.all) -> FichaCatalogQualitySummary {
        let scores = documents.map(analyze)
        var presetsPerFamily: [String: Int] = Dictionary(
            uniqueKeysWithValues: WidgetFamilyKind.allCases.map { ($0.rawValue, 0) }
        )

        var maxDepth = 0
        var maxNodes = 0
        for score in scores {
            for family in score.supportedFamilies {
                presetsPerFamily[family.rawValue, default: 0] += 1
            }
            for metric in score.familyMetrics {
                if metric.maxDepth > maxDepth { maxDepth = metric.maxDepth }
                if metric.nodeCount > maxNodes { maxNodes = metric.nodeCount }
            }
        }

        return FichaCatalogQualitySummary(
            totalPresets: scores.count,
            productionReadyPresets: scores.filter(\.isProductionReady).count,
            liquidGlassPresets: scores.filter(\.isLiquidGlass).count,
            multiFamilyPresets: scores.filter(\.isMultiFamily).count,
            interactivePresets: scores.filter(\.isInteractive).count,
            presetsPerFamily: presetsPerFamily,
            maxTreeDepthObserved: maxDepth,
            maxNodeCountObserved: maxNodes,
            documents: scores
        )
    }
}
