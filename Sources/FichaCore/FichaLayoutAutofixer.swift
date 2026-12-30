import Foundation

/// One deterministic remediation applied by `FichaLayoutAutofixer`.
public struct FichaLayoutAutofixAction: Codable, Equatable, Sendable {
    public let family: WidgetFamilyKind
    public let rule: FichaLayoutRule
    public let nodePath: [Int]
    public let description: String

    public init(
        family: WidgetFamilyKind,
        rule: FichaLayoutRule,
        nodePath: [Int],
        description: String
    ) {
        self.family = family
        self.rule = rule
        self.nodePath = nodePath
        self.description = description
    }
}

/// Result of running `FichaLayoutAutofixer.fix(_:)` on a `WidgetDocument`.
public struct FichaLayoutAutofixResult: Equatable, Sendable {
    public let document: WidgetDocument
    public let appliedFixes: [FichaLayoutAutofixAction]
    public let remainingFindings: [FichaLayoutFinding]

    public var isClean: Bool {
        remainingFindings.isEmpty
    }

    public init(
        document: WidgetDocument,
        appliedFixes: [FichaLayoutAutofixAction],
        remainingFindings: [FichaLayoutFinding]
    ) {
        self.document = document
        self.appliedFixes = appliedFixes
        self.remainingFindings = remainingFindings
    }
}

/// Deterministic, idempotent auto-remediation engine for `FichaLayoutAuditor` sizing and
/// surface-contract findings across Home Screen, Desktop Extra Large, and Lock Screen families.
public enum FichaLayoutAutofixer {
    /// Applies safe, deterministic fixes for auto-remediable layout rules (`edgePadding`,
    /// `doubleRootPadding`, `frameOverflow`, `fontTooLarge`, `gridTooDense`, `badgeMissingText`,
    /// `gaugeInvalid`, `buttonAccidentalActionLabel`, `liquidGlassUnpaddedSurface`) and returns
    /// the repaired document, applied fix ledger, and any remaining non-auto-fixable findings.
    public static func fix(_ document: WidgetDocument) -> FichaLayoutAutofixResult {
        var repaired = document
        var actions: [FichaLayoutAutofixAction] = []

        if let primaryOverride = repaired.familyLayouts?[repaired.family] {
            repaired.familyLayouts?[repaired.family] = fixLayout(
                primaryOverride,
                family: repaired.family,
                actions: &actions
            )
        } else {
            repaired.root = fixLayout(
                repaired.root,
                family: repaired.family,
                actions: &actions
            )
        }

        if var layouts = repaired.familyLayouts {
            for family in WidgetFamilyKind.allCases where family != repaired.family {
                if let layoutRoot = layouts[family] {
                    layouts[family] = fixLayout(layoutRoot, family: family, actions: &actions)
                }
            }
            repaired.familyLayouts = layouts
        }

        let remaining = FichaLayoutAuditor().audit(repaired)
        return FichaLayoutAutofixResult(
            document: repaired,
            appliedFixes: actions,
            remainingFindings: remaining
        )
    }

    private static func fixLayout(
        _ root: WidgetNode,
        family: WidgetFamilyKind,
        actions: inout [FichaLayoutAutofixAction]
    ) -> WidgetNode {
        let policy = FichaFamilySizingPolicy.policy(for: family)
        var fixedRoot = fixRootPadding(root, family: family, policy: policy, actions: &actions)
        let effectiveRootPadding = fixedRoot.modifiers?.padding ?? 0
        fixedRoot = fixNode(
            fixedRoot,
            family: family,
            policy: policy,
            rootPadding: effectiveRootPadding,
            ancestorPadding: 0,
            path: [],
            actions: &actions
        )
        return fixedRoot
    }

    private static func fixRootPadding(
        _ root: WidgetNode,
        family: WidgetFamilyKind,
        policy: FichaFamilySizingPolicy,
        actions: inout [FichaLayoutAutofixAction]
    ) -> WidgetNode {
        var node = root
        let currentPadding = node.modifiers?.padding ?? 0

        if family.isAccessory {
            if currentPadding > policy.maxRootPadding {
                var mods = node.modifiers ?? WidgetNodeModifiers()
                mods.padding = 0
                node.modifiers = mods
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .edgePadding,
                    nodePath: [],
                    description: "Reset Lock Screen root padding from \(currentPadding)pt to 0pt."
                ))
            }
        } else {
            let hasInnerPadding = node.type == .zstack
                && (node.children ?? []).contains { ($0.modifiers?.padding ?? 0) >= policy.minRootPadding }
            if currentPadding < policy.minRootPadding && !hasInnerPadding {
                var mods = node.modifiers ?? WidgetNodeModifiers()
                mods.padding = policy.minRootPadding
                node.modifiers = mods
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .edgePadding,
                    nodePath: [],
                    description: "Raised Home Screen root padding from \(currentPadding)pt to \(policy.minRootPadding)pt."
                ))
            } else if currentPadding > policy.maxRootPadding {
                var mods = node.modifiers ?? WidgetNodeModifiers()
                mods.padding = policy.maxRootPadding
                node.modifiers = mods
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .edgePadding,
                    nodePath: [],
                    description: "Clamped Home Screen root padding from \(currentPadding)pt to \(policy.maxRootPadding)pt."
                ))
            }
        }
        return node
    }

    private static func fixNode(
        _ input: WidgetNode,
        family: WidgetFamilyKind,
        policy: FichaFamilySizingPolicy,
        rootPadding: Double,
        ancestorPadding: Double,
        path: [Int],
        actions: inout [FichaLayoutAutofixAction]
    ) -> WidgetNode {
        var node = input
        var mods = node.modifiers
        var touchedMods = false

        // 1. Remove duplicate root padding on unstyled direct child stacks.
        if path.count == 1,
           rootPadding >= 12,
           let nodePadding = mods?.padding,
           nodePadding >= 12,
           isStackContainer(node.type),
           mods?.surface == nil,
           mods?.background == nil,
           mods?.border == nil {
            mods?.padding = nil
            touchedMods = true
            actions.append(FichaLayoutAutofixAction(
                family: family,
                rule: .doubleRootPadding,
                nodePath: path,
                description: "Removed redundant \(nodePadding)pt padding on unstyled direct child stack."
            ))
        }

        // 2. Ensure Liquid Glass surfaces declare padding > 0 and cornerRadius > 0.
        if mods?.surface == .liquidGlass {
            let missingPadding = (mods?.padding ?? 0) <= 0
            let missingRadius = (mods?.cornerRadius ?? 0) <= 0
            if missingPadding || missingRadius {
                var updated = mods ?? WidgetNodeModifiers()
                if missingPadding { updated.padding = 8 }
                if missingRadius { updated.cornerRadius = 12 }
                mods = updated
                touchedMods = true
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .liquidGlassUnpaddedSurface,
                    nodePath: path,
                    description: "Applied default padding/cornerRadius to Liquid Glass surface."
                ))
            }
        }

        // 3. Clamp fixed frame dimensions within family preview bounds minus ancestor padding.
        if var frame = mods?.frame {
            let maxWidth = max(1, Double(policy.previewSize.width) - ancestorPadding * 2)
            let maxHeight = max(1, Double(policy.previewSize.height) - ancestorPadding * 2)
            var frameChanged = false
            if let width = frame.width, width > maxWidth + 0.5 {
                frame.width = maxWidth
                frameChanged = true
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .frameOverflow,
                    nodePath: path,
                    description: "Clamped node width from \(width)pt to \(maxWidth)pt."
                ))
            }
            if let height = frame.height, height > maxHeight + 0.5 {
                frame.height = maxHeight
                frameChanged = true
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .frameOverflow,
                    nodePath: path,
                    description: "Clamped node height from \(height)pt to \(maxHeight)pt."
                ))
            }
            if frameChanged {
                mods?.frame = frame
                touchedMods = true
            }
        }

        // 4. Clamp font point sizes to the family ceiling.
        if case .size(let fontSize)? = mods?.font, fontSize > policy.maxFontSize {
            mods?.font = .size(policy.maxFontSize)
            touchedMods = true
            actions.append(FichaLayoutAutofixAction(
                family: family,
                rule: .fontTooLarge,
                nodePath: path,
                description: "Clamped font size from \(fontSize)pt to \(policy.maxFontSize)pt."
            ))
        }

        // 5. Clamp grid columns to family density limit.
        if node.type == .grid, let cols = node.columns, cols > policy.maxGridColumns {
            node.columns = policy.maxGridColumns
            actions.append(FichaLayoutAutofixAction(
                family: family,
                rule: .gridTooDense,
                nodePath: path,
                description: "Reduced grid columns from \(cols) to \(policy.maxGridColumns)."
            ))
        }

        // 6. Repair badge text contract (migrate orphan `label` -> `text`).
        if node.type == .badge {
            let trimmedText = (node.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedText.isEmpty {
                let trimmedLabel = (node.label ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmedLabel.isEmpty {
                    node.text = trimmedLabel
                    node.label = nil
                    actions.append(FichaLayoutAutofixAction(
                        family: family,
                        rule: .badgeMissingText,
                        nodePath: path,
                        description: "Moved badge `label` (\"\(trimmedLabel)\") to `text`."
                    ))
                } else {
                    node.text = "Badge"
                    actions.append(FichaLayoutAutofixAction(
                        family: family,
                        rule: .badgeMissingText,
                        nodePath: path,
                        description: "Assigned default non-empty `text` to badge."
                    ))
                }
            }
        }

        // 7. Repair gauge style, bounds, and static value clamping.
        if node.type == .gauge {
            if node.gaugeStyle == nil {
                node.gaugeStyle = .linear
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .gaugeInvalid,
                    nodePath: path,
                    description: "Set missing gaugeStyle to .linear."
                ))
            }
            let minVal = node.minValue ?? 0
            let maxVal = node.maxValue ?? 1
            if maxVal <= minVal {
                node.minValue = minVal
                node.maxValue = minVal + 1
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .gaugeInvalid,
                    nodePath: path,
                    description: "Adjusted gauge maxValue to \(minVal + 1) so maxValue > minValue."
                ))
            }
            let effectiveMax = node.maxValue ?? 1
            if node.valueTemplate == nil, let val = node.value, (val < minVal || val > effectiveMax) {
                let clamped = min(max(val, minVal), effectiveMax)
                node.value = clamped
                actions.append(FichaLayoutAutofixAction(
                    family: family,
                    rule: .gaugeInvalid,
                    nodePath: path,
                    description: "Clamped static gauge value from \(val) into [\(minVal), \(effectiveMax)]."
                ))
            }
        }

        // 8. Prevent accidental literal "Action" label on icon-only buttons.
        if node.type == .button,
           (node.children ?? []).isEmpty,
           !(node.systemName ?? "").isEmpty,
           node.label == nil,
           node.text == nil {
            node.label = ""
            actions.append(FichaLayoutAutofixAction(
                family: family,
                rule: .buttonAccidentalActionLabel,
                nodePath: path,
                description: "Set explicit empty `label: \"\"` on icon-only button."
            ))
        }

        if touchedMods {
            node.modifiers = mods
        }

        let nextAncestorPadding = ancestorPadding + (node.modifiers?.padding ?? 0)
        if let children = node.children, !children.isEmpty {
            node.children = children.enumerated().map { index, child in
                fixNode(
                    child,
                    family: family,
                    policy: policy,
                    rootPadding: rootPadding,
                    ancestorPadding: nextAncestorPadding,
                    path: path + [index],
                    actions: &actions
                )
            }
        }

        return node
    }

    private static func isStackContainer(_ type: WidgetNodeType) -> Bool {
        switch type {
        case .vstack, .hstack, .zstack:
            return true
        default:
            return false
        }
    }
}
