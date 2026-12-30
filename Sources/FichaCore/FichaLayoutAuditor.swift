import Foundation
import CoreGraphics

/// Audits `WidgetDocument` trees across every targeted `WidgetFamilyKind` for sizing overflow,
/// Lock Screen padding mistakes, cramped grids, broken badge/button contracts, unpadded Liquid Glass
/// surfaces, and unresolved offline `sampleJSON` tokens.
public struct FichaLayoutAuditor: Sendable {
    private static let missingSentinel = "__FICHA_AUDIT_MISSING_TOKEN__"
    private static let templateEngine = FichaTemplateEngine()
    private static let reportEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    public init() {}

    /// Audits a single `WidgetDocument` across its primary family and every declared `familyLayouts` entry.
    public func audit(_ document: WidgetDocument) -> [FichaLayoutFinding] {
        var findings: [FichaLayoutFinding] = []
        let families = targetFamilies(for: document)
        let sampleData = sampleDataForAudit(of: document)
        let hasSampleSource = document.dataSource?.sampleJSON != nil
        var pathStack: [Int] = []
        pathStack.reserveCapacity(8)

        for family in families {
            let root = document.resolvedRoot(for: family)
            let policy = FichaFamilySizingPolicy.policy(for: family)
            auditRootPadding(root, document: document, family: family, policy: policy, findings: &findings)
            pathStack.removeAll(keepingCapacity: true)
            inspectNode(
                root,
                document: document,
                family: family,
                policy: policy,
                rootPadding: root.modifiers?.padding ?? 0,
                ancestorPadding: 0,
                path: &pathStack,
                sampleData: sampleData,
                hasSampleSource: hasSampleSource,
                findings: &findings
            )
        }
        return findings
    }

    /// Audits a collection of documents and returns all findings grouped by document ID (omitting clean documents).
    public func auditCatalog(_ entries: [PresetCatalogEntry] = FichaPresets.catalog) -> [UUID: [FichaLayoutFinding]] {
        var grouped: [UUID: [FichaLayoutFinding]] = [:]
        for entry in entries {
            let findings = audit(entry.document)
            if !findings.isEmpty {
                grouped[entry.id] = findings
            }
        }
        return grouped
    }

    /// Convenience helper returning all findings flattened across `documents`.
    public func auditAll(_ documents: [WidgetDocument]) -> [FichaLayoutFinding] {
        documents.flatMap { audit($0) }
    }

    /// Produces a structured, serializable `FichaLayoutAuditReport` across `documents`.
    public func auditReport(_ documents: [WidgetDocument]) -> FichaLayoutAuditReport {
        var allFindings: [FichaLayoutFinding] = []
        var cleanCount = 0
        for doc in documents {
            let docFindings = audit(doc)
            if docFindings.isEmpty {
                cleanCount += 1
            } else {
                allFindings.append(contentsOf: docFindings)
            }
        }
        var byRule: [String: Int] = [:]
        var errors = 0
        var warnings = 0
        for finding in allFindings {
            byRule[finding.rule.rawValue, default: 0] += 1
            switch finding.severity {
            case .error: errors += 1
            case .warning: warnings += 1
            }
        }
        return FichaLayoutAuditReport(
            totalDocuments: documents.count,
            cleanDocuments: cleanCount,
            errorCount: errors,
            warningCount: warnings,
            findingsByRule: byRule,
            findings: allFindings
        )
    }

    /// Encodes `auditReport(documents)` as pretty-printed JSON.
    public func jsonReport(_ documents: [WidgetDocument]) throws -> String {
        let data = try Self.reportEncoder.encode(auditReport(documents))
        return String(decoding: data, as: UTF8.self)
    }

    private func targetFamilies(for document: WidgetDocument) -> [WidgetFamilyKind] {
        var result: [WidgetFamilyKind] = [document.family]
        if let layouts = document.familyLayouts {
            result.reserveCapacity(1 + layouts.count)
            for candidate in WidgetFamilyKind.allCases where candidate != document.family && layouts[candidate] != nil {
                result.append(candidate)
            }
        }
        return result
    }

    private func auditRootPadding(
        _ root: WidgetNode,
        document: WidgetDocument,
        family: WidgetFamilyKind,
        policy: FichaFamilySizingPolicy,
        findings: inout [FichaLayoutFinding]
    ) {
        let rootPadding = root.modifiers?.padding ?? 0
        if family.isAccessory {
            if rootPadding > policy.maxRootPadding {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .edgePadding,
                    severity: .error,
                    nodePath: [],
                    message: "Lock Screen family \(family.rawValue) root padding (\(rootPadding)pt) exceeds \(policy.maxRootPadding)pt."
                ))
            }
        } else {
            let hasInnerPadding = root.type == .zstack && (root.children ?? []).contains { ($0.modifiers?.padding ?? 0) >= policy.minRootPadding }
            if rootPadding < policy.minRootPadding && !hasInnerPadding {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .edgePadding,
                    severity: .error,
                    nodePath: [],
                    message: "Home Screen family \(family.rawValue) root padding (\(rootPadding)pt) is below \(policy.minRootPadding)pt."
                ))
            } else if rootPadding > policy.maxRootPadding {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .edgePadding,
                    severity: .warning,
                    nodePath: [],
                    message: "Home Screen family \(family.rawValue) root padding (\(rootPadding)pt) exceeds recommended \(policy.maxRootPadding)pt."
                ))
            }
        }
    }

    private func inspectNode(
        _ node: WidgetNode,
        document: WidgetDocument,
        family: WidgetFamilyKind,
        policy: FichaFamilySizingPolicy,
        rootPadding: Double,
        ancestorPadding: Double,
        path: inout [Int],
        sampleData: [String: Any],
        hasSampleSource: Bool,
        findings: inout [FichaLayoutFinding]
    ) {
        let mods = node.modifiers
        let nodePadding = mods?.padding ?? 0

        // 1. Frame overflow vs family previewSize
        if let frame = mods?.frame {
            if let width = frame.width, width + ancestorPadding * 2 > Double(policy.previewSize.width) + 0.5 {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .frameOverflow,
                    severity: .error,
                    nodePath: path,
                    message: "Node width \(width)pt + ancestor padding \(ancestorPadding * 2)pt exceeds \(family.rawValue) width \(policy.previewSize.width)pt."
                ))
            }
            if let height = frame.height, height + ancestorPadding * 2 > Double(policy.previewSize.height) + 0.5 {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .frameOverflow,
                    severity: .error,
                    nodePath: path,
                    message: "Node height \(height)pt + ancestor padding \(ancestorPadding * 2)pt exceeds \(family.rawValue) height \(policy.previewSize.height)pt."
                ))
            }
        }

        // 2. Font size ceiling per family
        if case .size(let fontSize)? = mods?.font, fontSize > policy.maxFontSize {
            findings.append(FichaLayoutFinding(
                documentID: document.id,
                documentName: document.name,
                family: family,
                rule: .fontTooLarge,
                severity: .error,
                nodePath: path,
                message: "Font size \(fontSize)pt exceeds \(family.rawValue) maximum \(policy.maxFontSize)pt."
            ))
        }

        // 3. Grid density per family
        if node.type == .grid, let columns = node.columns, columns > policy.maxGridColumns {
            findings.append(FichaLayoutFinding(
                documentID: document.id,
                documentName: document.name,
                family: family,
                rule: .gridTooDense,
                severity: .error,
                nodePath: path,
                message: "Grid column count (\(columns)) exceeds \(family.rawValue) maximum \(policy.maxGridColumns)."
            ))
        }

        // 4. Double root padding (unstyled direct child stack repeating >= 12pt padding inside >= 12pt root)
        if path.count == 1,
           rootPadding >= 12,
           nodePadding >= 12,
           isStackContainer(node.type),
           mods?.surface == nil,
           mods?.background == nil,
           mods?.border == nil {
            findings.append(FichaLayoutFinding(
                documentID: document.id,
                documentName: document.name,
                family: family,
                rule: .doubleRootPadding,
                severity: .warning,
                nodePath: path,
                message: "Unstyled direct child stack applies \(nodePadding)pt padding inside an already \(rootPadding)pt-padded root."
            ))
        }

        // 5. Badge text contract (renderer renders `node.text`, NOT `node.label`)
        if node.type == .badge, Self.isBlank(node.text) {
            let hasOrphanLabel = !Self.isBlank(node.label)
            let detail = hasOrphanLabel
                ? "Badge sets `label` without `text`; FichaNodeRenderer renders `node.text` so the badge text will appear blank."
                : "Badge has empty `text`."
            findings.append(FichaLayoutFinding(
                documentID: document.id,
                documentName: document.name,
                family: family,
                rule: .badgeMissingText,
                severity: .warning,
                nodePath: path,
                message: detail
            ))
        }

        // 6. Gauge contract
        if node.type == .gauge {
            if node.gaugeStyle == nil {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .gaugeInvalid,
                    severity: .error,
                    nodePath: path,
                    message: "Gauge must declare an explicit `gaugeStyle`."
                ))
            }
            let minVal = node.minValue ?? 0
            let maxVal = node.maxValue ?? 1
            if maxVal <= minVal {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .gaugeInvalid,
                    severity: .error,
                    nodePath: path,
                    message: "Gauge maxValue (\(maxVal)) must be greater than minValue (\(minVal))."
                ))
            } else if node.valueTemplate == nil, let value = node.value, (value < minVal || value > maxVal) {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .gaugeInvalid,
                    severity: .warning,
                    nodePath: path,
                    message: "Static gauge value (\(value)) falls outside [\(minVal), \(maxVal)]."
                ))
            }
        }

        // 7. Icon-only button accidental "Action" label fallback
        if node.type == .button,
           (node.children ?? []).isEmpty,
           !(node.systemName ?? "").isEmpty,
           node.label == nil,
           node.text == nil {
            findings.append(FichaLayoutFinding(
                documentID: document.id,
                documentName: document.name,
                family: family,
                rule: .buttonAccidentalActionLabel,
                severity: .warning,
                nodePath: path,
                message: "Button specifies `systemName` with nil `label`/`text`; FichaNodeRenderer defaults to literal \"Action\". Pass `label: \"\"` for icon-only buttons."
            ))
        }

        // 8. Liquid Glass container surface should include padding and cornerRadius
        if mods?.surface == .liquidGlass {
            let missingPadding = (mods?.padding ?? 0) <= 0
            let missingRadius = (mods?.cornerRadius ?? 0) <= 0
            if missingPadding || missingRadius {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .liquidGlassUnpaddedSurface,
                    severity: .warning,
                    nodePath: path,
                    message: "Liquid Glass surface should define both `padding > 0` and `cornerRadius > 0` to prevent clipped or cramped glass pills."
                ))
            }
        }

        // 9. Chart & sparkline series contract
        if node.type == .chart || node.type == .sparkline {
            let hasKey = !Self.isBlank(node.valuesKey)
            let values = node.values ?? []
            if !hasKey && values.isEmpty {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .chartInvalid,
                    severity: .error,
                    nodePath: path,
                    message: "\(node.type.rawValue.capitalized) must specify either `valuesKey` or non-empty `values`."
                ))
            } else if values.count > FichaValidator.maxSeriesValues {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .chartInvalid,
                    severity: .error,
                    nodePath: path,
                    message: "\(node.type.rawValue.capitalized) static values (\(values.count)) exceed maximum \(FichaValidator.maxSeriesValues)."
                ))
            } else if values.contains(where: { !$0.isFinite }) {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .chartInvalid,
                    severity: .error,
                    nodePath: path,
                    message: "\(node.type.rawValue.capitalized) static values contain non-finite numbers."
                ))
            }
        }

        // 10. Image node URL contract
        if node.type == .image, Self.isBlank(node.imageURL) {
            findings.append(FichaLayoutFinding(
                documentID: document.id,
                documentName: document.name,
                family: family,
                rule: .imageMissingURL,
                severity: .warning,
                nodePath: path,
                message: "Image node is missing `imageURL`."
            ))
        }

        // 11. Webhook button action contract
        if node.type == .button,
           node.action?.type == .webhook,
           Self.isBlank(node.action?.webhookURL) {
            findings.append(FichaLayoutFinding(
                documentID: document.id,
                documentName: document.name,
                family: family,
                rule: .actionMissingURL,
                severity: .warning,
                nodePath: path,
                message: "Button with `webhook` action has an empty `webhookURL`."
            ))
        }

        // 12. Template tokens in data-backed widgets should resolve against offline `sampleJSON`
        if hasSampleSource {
            auditTemplateTokens(
                in: node,
                document: document,
                family: family,
                path: path,
                sampleData: sampleData,
                findings: &findings
            )
        }

        if let children = node.children, !children.isEmpty {
            let nextAncestorPadding = ancestorPadding + nodePadding
            for index in children.indices {
                path.append(index)
                inspectNode(
                    children[index],
                    document: document,
                    family: family,
                    policy: policy,
                    rootPadding: rootPadding,
                    ancestorPadding: nextAncestorPadding,
                    path: &path,
                    sampleData: sampleData,
                    hasSampleSource: hasSampleSource,
                    findings: &findings
                )
                path.removeLast()
            }
        }
    }

    private func auditTemplateTokens(
        in node: WidgetNode,
        document: WidgetDocument,
        family: WidgetFamilyKind,
        path: [Int],
        sampleData: [String: Any],
        findings: inout [FichaLayoutFinding]
    ) {
        if let text = node.text {
            auditTemplateField(text, document: document, family: family, path: path, sampleData: sampleData, findings: &findings)
        }
        if let label = node.label {
            auditTemplateField(label, document: document, family: family, path: path, sampleData: sampleData, findings: &findings)
        }
        if let valueTemplate = node.valueTemplate {
            auditTemplateField(valueTemplate, document: document, family: family, path: path, sampleData: sampleData, findings: &findings)
        }
        if let targetDate = node.targetDate {
            auditTemplateField(targetDate, document: document, family: family, path: path, sampleData: sampleData, findings: &findings)
        }
        if let imageURL = node.imageURL {
            auditTemplateField(imageURL, document: document, family: family, path: path, sampleData: sampleData, findings: &findings)
        }
    }

    private func auditTemplateField(
        _ field: String,
        document: WidgetDocument,
        family: WidgetFamilyKind,
        path: [Int],
        sampleData: [String: Any],
        findings: inout [FichaLayoutFinding]
    ) {
        guard let firstOpen = field.range(of: "{{") else { return }
        var nextOpen: Range<String.Index>? = firstOpen

        while let open = nextOpen,
              let close = field.range(of: "}}", range: open.upperBound..<field.endIndex) {
            let rawToken = field[open.upperBound..<close.lowerBound]
            nextOpen = field.range(of: "{{", range: close.upperBound..<field.endIndex)

            if rawToken.contains("|") { continue }
            let trimmed = Self.trimWhitespace(rawToken)
            if trimmed.isEmpty
                || trimmed.hasPrefix("date.")
                || trimmed.hasPrefix("countdown.")
                || trimmed.hasPrefix("state.") {
                continue
            }
            let probed = Self.templateEngine.render("{{\(trimmed)|\(Self.missingSentinel)}}", data: sampleData)
            if probed == Self.missingSentinel {
                findings.append(FichaLayoutFinding(
                    documentID: document.id,
                    documentName: document.name,
                    family: family,
                    rule: .unresolvedSampleToken,
                    severity: .warning,
                    nodePath: path,
                    message: "Token '{{\(trimmed)}}' does not resolve in offline sampleJSON."
                ))
            }
        }
    }

    private func sampleDataForAudit(of document: WidgetDocument) -> [String: Any] {
        guard let raw = document.dataSource?.sampleJSON,
              let data = raw.data(using: .utf8),
              var dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return [:]
        }
        if let entriesPath = document.entriesPath?.trimmingCharacters(in: .whitespacesAndNewlines),
           !entriesPath.isEmpty,
           let entries = dict[entriesPath] as? [[String: Any]],
           let first = entries.first {
            for (key, value) in first {
                dict[key] = value
            }
        }
        return dict
    }

    private func isStackContainer(_ type: WidgetNodeType) -> Bool {
        switch type {
        case .vstack, .hstack, .zstack:
            return true
        default:
            return false
        }
    }

    private static func isBlank(_ string: String?) -> Bool {
        guard let string else { return true }
        return string.allSatisfy { $0.isWhitespace || $0.isNewline }
    }

    private static func trimWhitespace(_ slice: Substring) -> Substring {
        var start = slice.startIndex
        while start < slice.endIndex, slice[start].isWhitespace || slice[start].isNewline {
            start = slice.index(after: start)
        }
        var end = slice.endIndex
        while end > start {
            let prev = slice.index(before: end)
            if !slice[prev].isWhitespace && !slice[prev].isNewline { break }
            end = prev
        }
        return slice[start..<end]
    }
}
