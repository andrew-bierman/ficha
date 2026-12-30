import Foundation
import CoreGraphics

/// Severity of a finding produced by `FichaLayoutAuditor`.
public enum FichaLayoutSeverity: String, Codable, CaseIterable, Sendable, Hashable {
    case error
    case warning
}

/// Rules enforced by `FichaLayoutAuditor` to keep Home Screen, Lock Screen, and Liquid Glass
/// widgets cleanly sized, readable, and visually crisp across every `WidgetFamilyKind`.
public enum FichaLayoutRule: String, Codable, CaseIterable, Sendable, Hashable {
    case edgePadding
    case doubleRootPadding
    case frameOverflow
    case fontTooLarge
    case gridTooDense
    case badgeMissingText
    case gaugeInvalid
    case buttonAccidentalActionLabel
    case liquidGlassUnpaddedSurface
    case unresolvedSampleToken
    case chartInvalid
    case imageMissingURL
    case actionMissingURL
}

/// Geometry and typographic bounds for one `WidgetFamilyKind`.
public struct FichaFamilySizingPolicy: Equatable, Sendable {
    public let family: WidgetFamilyKind
    public let previewSize: CGSize
    public let minRootPadding: Double
    public let maxRootPadding: Double
    public let maxFontSize: Double
    public let maxGridColumns: Int

    public init(
        family: WidgetFamilyKind,
        previewSize: CGSize,
        minRootPadding: Double,
        maxRootPadding: Double,
        maxFontSize: Double,
        maxGridColumns: Int
    ) {
        self.family = family
        self.previewSize = previewSize
        self.minRootPadding = minRootPadding
        self.maxRootPadding = maxRootPadding
        self.maxFontSize = maxFontSize
        self.maxGridColumns = maxGridColumns
    }

    private static let accessoryInlinePolicy = FichaFamilySizingPolicy(
        family: .accessoryInline,
        previewSize: WidgetFamilyKind.accessoryInline.previewSize,
        minRootPadding: 0,
        maxRootPadding: 4,
        maxFontSize: 16,
        maxGridColumns: 2
    )
    private static let accessoryCircularPolicy = FichaFamilySizingPolicy(
        family: .accessoryCircular,
        previewSize: WidgetFamilyKind.accessoryCircular.previewSize,
        minRootPadding: 0,
        maxRootPadding: 4,
        maxFontSize: 24,
        maxGridColumns: 2
    )
    private static let accessoryRectangularPolicy = FichaFamilySizingPolicy(
        family: .accessoryRectangular,
        previewSize: WidgetFamilyKind.accessoryRectangular.previewSize,
        minRootPadding: 0,
        maxRootPadding: 4,
        maxFontSize: 26,
        maxGridColumns: 2
    )
    private static let smallPolicy = FichaFamilySizingPolicy(
        family: .small,
        previewSize: WidgetFamilyKind.small.previewSize,
        minRootPadding: 8,
        maxRootPadding: 24,
        maxFontSize: 64,
        maxGridColumns: 2
    )
    private static let mediumPolicy = FichaFamilySizingPolicy(
        family: .medium,
        previewSize: WidgetFamilyKind.medium.previewSize,
        minRootPadding: 8,
        maxRootPadding: 24,
        maxFontSize: 56,
        maxGridColumns: 4
    )
    private static let largePolicy = FichaFamilySizingPolicy(
        family: .large,
        previewSize: WidgetFamilyKind.large.previewSize,
        minRootPadding: 8,
        maxRootPadding: 28,
        maxFontSize: 72,
        maxGridColumns: 4
    )
    private static let extraLargePolicy = FichaFamilySizingPolicy(
        family: .extraLarge,
        previewSize: WidgetFamilyKind.extraLarge.previewSize,
        minRootPadding: 8,
        maxRootPadding: 32,
        maxFontSize: 128,
        maxGridColumns: 6
    )

    public static func policy(for family: WidgetFamilyKind) -> FichaFamilySizingPolicy {
        switch family {
        case .accessoryInline: accessoryInlinePolicy
        case .accessoryCircular: accessoryCircularPolicy
        case .accessoryRectangular: accessoryRectangularPolicy
        case .small: smallPolicy
        case .medium: mediumPolicy
        case .large: largePolicy
        case .extraLarge: extraLargePolicy
        }
    }
}

/// One actionable layout, sizing, or surface-quality finding produced by `FichaLayoutAuditor`.
public struct FichaLayoutFinding: Codable, Equatable, Sendable {
    public let documentID: UUID
    public let documentName: String
    public let family: WidgetFamilyKind
    public let rule: FichaLayoutRule
    public let severity: FichaLayoutSeverity
    public let nodePath: [Int]
    public let message: String

    public init(
        documentID: UUID,
        documentName: String,
        family: WidgetFamilyKind,
        rule: FichaLayoutRule,
        severity: FichaLayoutSeverity,
        nodePath: [Int],
        message: String
    ) {
        self.documentID = documentID
        self.documentName = documentName
        self.family = family
        self.rule = rule
        self.severity = severity
        self.nodePath = nodePath
        self.message = message
    }
}

/// Aggregated, serializable summary of a `FichaLayoutAuditor` run across one or more documents.
public struct FichaLayoutAuditReport: Codable, Equatable, Sendable {
    public let totalDocuments: Int
    public let cleanDocuments: Int
    public let errorCount: Int
    public let warningCount: Int
    public let findingsByRule: [String: Int]
    public let findings: [FichaLayoutFinding]

    public init(
        totalDocuments: Int,
        cleanDocuments: Int,
        errorCount: Int,
        warningCount: Int,
        findingsByRule: [String: Int],
        findings: [FichaLayoutFinding]
    ) {
        self.totalDocuments = totalDocuments
        self.cleanDocuments = cleanDocuments
        self.errorCount = errorCount
        self.warningCount = warningCount
        self.findingsByRule = findingsByRule
        self.findings = findings
    }
}
