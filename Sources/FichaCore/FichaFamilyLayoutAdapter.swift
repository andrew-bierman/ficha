import Foundation
import CoreGraphics

/// Synthesizes sizing-audit-clean `WidgetNode` layouts for any target `WidgetFamilyKind`
/// from an existing `WidgetDocument`, enabling one-tap multi-family adaptation across Home Screen,
/// Lock Screen, iPadOS Extra Large, and StandBy sizes.
public enum FichaFamilyLayoutAdapter {
    private struct ExtractedContent {
        var symbolName: String?
        var gauge: WidgetNode?
        var liveDate: WidgetNode?
        var texts: [String] = []
    }

    /// Produces a sizing-audit-compliant layout tree for `targetFamily` derived from `document`.
    /// Existing layouts for `targetFamily` are reused and sanitized; missing families are adapted
    /// from the nearest available layout in `document`.
    public static func adapt(_ document: WidgetDocument, to targetFamily: WidgetFamilyKind) -> WidgetNode {
        if targetFamily == document.family {
            return sanitizeTree(document.root, for: targetFamily)
        }
        if let existing = document.familyLayouts?[targetFamily] {
            return sanitizeTree(existing, for: targetFamily)
        }

        let source = nearestSourceRoot(in: document, for: targetFamily)
        let adapted: WidgetNode
        switch targetFamily {
        case .accessoryInline:
            adapted = makeAccessoryInline(from: source, documentName: document.name)
        case .accessoryCircular:
            adapted = makeAccessoryCircular(from: source, documentName: document.name)
        case .accessoryRectangular:
            adapted = makeAccessoryRectangular(from: source, documentName: document.name)
        case .small, .medium, .large, .extraLarge:
            adapted = source
        }
        return sanitizeTree(adapted, for: targetFamily)
    }

    /// Returns a copy of `document` expanded with adapted `familyLayouts` for every family in `families`.
    /// Hand-crafted existing layouts are preserved unless `overwriteExisting` is `true`.
    public static func expanding(
        _ document: WidgetDocument,
        to families: [WidgetFamilyKind] = WidgetFamilyKind.allCases,
        overwriteExisting: Bool = false
    ) -> WidgetDocument {
        var updated = document
        var layouts = updated.familyLayouts ?? [:]

        for family in families {
            if family == updated.family {
                if overwriteExisting {
                    updated.root = sanitizeTree(updated.root, for: family)
                }
                continue
            }
            if !overwriteExisting && layouts[family] != nil {
                continue
            }
            layouts[family] = adapt(updated, to: family)
        }

        updated.familyLayouts = layouts.isEmpty ? nil : layouts
        return updated
    }

    // MARK: - Source Selection

    private static func nearestSourceRoot(in document: WidgetDocument, for target: WidgetFamilyKind) -> WidgetNode {
        let preferenceOrder: [WidgetFamilyKind]
        switch target {
        case .extraLarge:
            preferenceOrder = [.large, .medium, .small, .accessoryRectangular, .accessoryCircular, .accessoryInline]
        case .large:
            preferenceOrder = [.medium, .extraLarge, .small, .accessoryRectangular, .accessoryCircular, .accessoryInline]
        case .medium:
            preferenceOrder = [.small, .large, .extraLarge, .accessoryRectangular, .accessoryCircular, .accessoryInline]
        case .small:
            preferenceOrder = [.medium, .large, .extraLarge, .accessoryRectangular, .accessoryCircular, .accessoryInline]
        case .accessoryRectangular:
            preferenceOrder = [.small, .medium, .accessoryCircular, .large, .extraLarge, .accessoryInline]
        case .accessoryCircular:
            preferenceOrder = [.small, .accessoryRectangular, .medium, .large, .extraLarge, .accessoryInline]
        case .accessoryInline:
            preferenceOrder = [.accessoryRectangular, .small, .medium, .accessoryCircular, .large, .extraLarge]
        }

        for candidate in preferenceOrder {
            if candidate == document.family {
                return document.root
            }
            if let layout = document.familyLayouts?[candidate] {
                return layout
            }
        }
        return document.root
    }

    // MARK: - Lock Screen Synthesis

    private static func extractContent(from root: WidgetNode) -> ExtractedContent {
        var content = ExtractedContent()

        func visit(_ node: WidgetNode) {
            switch node.type {
            case .symbol:
                if content.symbolName == nil, let name = trimmedNonEmpty(node.systemName) {
                    content.symbolName = name
                }
            case .gauge:
                if content.gauge == nil {
                    content.gauge = node
                }
            case .liveDate:
                if content.liveDate == nil {
                    content.liveDate = node
                }
            case .text:
                if let text = trimmedNonEmpty(node.text), !content.texts.contains(text) {
                    content.texts.append(text)
                }
            case .badge:
                if content.symbolName == nil, let name = trimmedNonEmpty(node.systemName) {
                    content.symbolName = name
                }
                if let text = trimmedNonEmpty(node.text), !content.texts.contains(text) {
                    content.texts.append(text)
                }
            default:
                break
            }
            for child in node.children ?? [] {
                visit(child)
            }
        }

        visit(root)
        return content
    }

    private static func makeAccessoryInline(from source: WidgetNode, documentName: String) -> WidgetNode {
        let content = extractContent(from: source)
        var children: [WidgetNode] = []

        if let symbol = content.symbolName {
            children.append(WidgetNode(
                type: .symbol,
                systemName: symbol,
                modifiers: WidgetNodeModifiers(font: .size(12), weight: .semibold)
            ))
        }

        if let liveDate = content.liveDate {
            children.append(WidgetNode(
                type: .liveDate,
                targetDate: liveDate.targetDate,
                dateStyle: liveDate.dateStyle ?? .time,
                modifiers: WidgetNodeModifiers(font: .size(13), weight: .semibold, lineLimit: 1, monospacedDigit: true)
            ))
        } else {
            let primary = primaryMetricText(from: content.texts, fallback: documentName)
            children.append(WidgetNode(
                type: .text,
                text: primary,
                modifiers: WidgetNodeModifiers(font: .size(13), weight: .semibold, lineLimit: 1, monospacedDigit: true)
            ))
        }

        return WidgetNode(
            type: .hstack,
            spacing: 4,
            alignment: .center,
            children: children,
            modifiers: WidgetNodeModifiers(padding: 0)
        )
    }

    private static func makeAccessoryCircular(from source: WidgetNode, documentName: String) -> WidgetNode {
        let content = extractContent(from: source)

        if let gauge = content.gauge {
            let minVal = gauge.minValue ?? 0
            let maxVal = (gauge.maxValue ?? 1) > minVal ? (gauge.maxValue ?? 1) : (minVal + 1)
            let clampedValue = gauge.value.map { min(max($0, minVal), maxVal) }
            let circularGauge = WidgetNode(
                type: .gauge,
                label: gauge.label,
                value: clampedValue,
                valueTemplate: gauge.valueTemplate,
                minValue: minVal,
                maxValue: maxVal,
                gaugeStyle: .circular,
                modifiers: WidgetNodeModifiers(
                    frame: WidgetFrame(width: 56, height: 56),
                    accentable: true
                )
            )
            return WidgetNode(
                type: .vstack,
                spacing: 2,
                alignment: .center,
                children: [circularGauge],
                modifiers: WidgetNodeModifiers(padding: 2)
            )
        }

        var children: [WidgetNode] = []
        if let symbol = content.symbolName {
            children.append(WidgetNode(
                type: .symbol,
                systemName: symbol,
                modifiers: WidgetNodeModifiers(font: .size(14), weight: .semibold, accentable: true)
            ))
        }

        if let liveDate = content.liveDate {
            children.append(WidgetNode(
                type: .liveDate,
                targetDate: liveDate.targetDate,
                dateStyle: liveDate.dateStyle ?? .time,
                modifiers: WidgetNodeModifiers(font: .size(15), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
            ))
        } else {
            let primary = primaryMetricText(from: content.texts, fallback: documentName)
            children.append(WidgetNode(
                type: .text,
                text: primary,
                modifiers: WidgetNodeModifiers(font: .size(15), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
            ))
        }

        return WidgetNode(
            type: .vstack,
            spacing: 2,
            alignment: .center,
            children: children,
            modifiers: WidgetNodeModifiers(padding: 2)
        )
    }

    private static func makeAccessoryRectangular(from source: WidgetNode, documentName: String) -> WidgetNode {
        let content = extractContent(from: source)

        var headerChildren: [WidgetNode] = []
        if let symbol = content.symbolName {
            headerChildren.append(WidgetNode(
                type: .symbol,
                systemName: symbol,
                modifiers: WidgetNodeModifiers(font: .size(11), weight: .semibold, accentable: true)
            ))
        }
        let headerTitle = content.texts.first ?? documentName
        headerChildren.append(WidgetNode(
            type: .text,
            text: headerTitle,
            modifiers: WidgetNodeModifiers(font: .size(11), weight: .semibold, lineLimit: 1)
        ))

        var rows: [WidgetNode] = [
            WidgetNode(
                type: .hstack,
                spacing: 4,
                alignment: .center,
                children: headerChildren
            )
        ]

        if let liveDate = content.liveDate {
            rows.append(WidgetNode(
                type: .liveDate,
                targetDate: liveDate.targetDate,
                dateStyle: liveDate.dateStyle ?? .time,
                modifiers: WidgetNodeModifiers(font: .size(16), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
            ))
        } else if content.texts.count >= 2 {
            rows.append(WidgetNode(
                type: .text,
                text: content.texts[1],
                modifiers: WidgetNodeModifiers(font: .size(16), weight: .bold, design: .rounded, lineLimit: 1, monospacedDigit: true)
            ))
            if content.texts.count >= 3 {
                rows.append(WidgetNode(
                    type: .text,
                    text: content.texts[2],
                    modifiers: WidgetNodeModifiers(font: .size(10), weight: .medium, lineLimit: 1, opacity: 0.8)
                ))
            }
        } else {
            rows.append(WidgetNode(
                type: .text,
                text: documentName,
                modifiers: WidgetNodeModifiers(font: .size(14), weight: .bold, design: .rounded, lineLimit: 1)
            ))
        }

        return WidgetNode(
            type: .vstack,
            spacing: 2,
            alignment: .leading,
            children: rows,
            modifiers: WidgetNodeModifiers(padding: 2)
        )
    }

    // MARK: - Sizing Policy Sanitization

    private static func sanitizeTree(_ root: WidgetNode, for family: WidgetFamilyKind) -> WidgetNode {
        let policy = FichaFamilySizingPolicy.policy(for: family)
        var sanitizedRoot = root
        let hasInnerPadding = sanitizedRoot.type == .zstack
            && (sanitizedRoot.children ?? []).contains { ($0.modifiers?.padding ?? 0) >= policy.minRootPadding }

        var rootMods = sanitizedRoot.modifiers ?? WidgetNodeModifiers()
        let currentRootPadding = rootMods.padding ?? 0
        if family.isAccessory {
            if currentRootPadding > policy.maxRootPadding {
                rootMods.padding = policy.maxRootPadding
            }
        } else if !hasInnerPadding {
            if currentRootPadding < policy.minRootPadding {
                rootMods.padding = defaultHomePadding(for: family)
            } else if currentRootPadding > policy.maxRootPadding {
                rootMods.padding = policy.maxRootPadding
            }
        }
        sanitizedRoot.modifiers = rootMods

        let effectiveRootPadding = sanitizedRoot.modifiers?.padding ?? 0
        return sanitizeNode(
            sanitizedRoot,
            policy: policy,
            rootPadding: effectiveRootPadding,
            ancestorPadding: 0,
            depth: 0
        )
    }

    private static func sanitizeNode(
        _ node: WidgetNode,
        policy: FichaFamilySizingPolicy,
        rootPadding: Double,
        ancestorPadding: Double,
        depth: Int
    ) -> WidgetNode {
        var copy = node
        var mods = copy.modifiers
        let hadMods = mods != nil

        // 1. Prevent double root padding on unstyled direct child stacks.
        if depth == 1,
           rootPadding >= 12,
           let nodePadding = mods?.padding,
           nodePadding >= 12,
           isStackContainer(copy.type),
           mods?.surface == nil,
           mods?.background == nil,
           mods?.border == nil {
            mods?.padding = nil
        }

        // 2. Clamp explicit frames within remaining preview bounds.
        if var frame = mods?.frame {
            let maxW = Double(policy.previewSize.width) - ancestorPadding * 2
            let maxH = Double(policy.previewSize.height) - ancestorPadding * 2
            if let width = frame.width, width > maxW {
                frame.width = maxW >= 12 ? floor(maxW) : nil
            }
            if let height = frame.height, height > maxH {
                frame.height = maxH >= 12 ? floor(maxH) : nil
            }
            if frame.width == nil && frame.height == nil && frame.maxWidth == nil && frame.maxHeight == nil {
                mods?.frame = nil
            } else {
                mods?.frame = frame
            }
        }

        // 3. Clamp explicit numeric font size to family ceiling.
        if case .size(let fontSize)? = mods?.font, fontSize > policy.maxFontSize {
            mods?.font = .size(policy.maxFontSize)
        }

        // 4. Clamp grid column density.
        if copy.type == .grid, let columns = copy.columns, columns > policy.maxGridColumns {
            copy.columns = policy.maxGridColumns
        }

        // 5. Ensure Liquid Glass container surfaces define padding & cornerRadius.
        if mods?.surface == .liquidGlass {
            if (mods?.padding ?? 0) <= 0 {
                mods?.padding = 8
            }
            if (mods?.cornerRadius ?? 0) <= 0 {
                mods?.cornerRadius = 12
            }
        }

        // 6. Badge text contract.
        if copy.type == .badge, trimmedNonEmpty(copy.text) == nil {
            copy.text = trimmedNonEmpty(copy.label) ?? "Badge"
        }

        // 7. Gauge style & bounds contract.
        if copy.type == .gauge {
            if copy.gaugeStyle == nil {
                copy.gaugeStyle = .linear
            }
            let minVal = copy.minValue ?? 0
            var maxVal = copy.maxValue ?? 1
            if maxVal <= minVal {
                maxVal = minVal + 1
                copy.maxValue = maxVal
            }
            if copy.valueTemplate == nil, let value = copy.value {
                copy.value = min(max(value, minVal), maxVal)
            }
        }

        // 8. Icon-only button accidental "Action" fallback guard.
        if copy.type == .button,
           (copy.children ?? []).isEmpty,
           !(copy.systemName ?? "").isEmpty,
           copy.label == nil,
           copy.text == nil {
            copy.label = ""
        }

        if hadMods || mods != nil {
            copy.modifiers = mods
        }

        let nextAncestorPadding = ancestorPadding + (copy.modifiers?.padding ?? 0)
        if let children = copy.children {
            copy.children = children.map {
                sanitizeNode(
                    $0,
                    policy: policy,
                    rootPadding: rootPadding,
                    ancestorPadding: nextAncestorPadding,
                    depth: depth + 1
                )
            }
        }
        return copy
    }

    private static func defaultHomePadding(for family: WidgetFamilyKind) -> Double {
        switch family {
        case .small: 14
        case .medium: 16
        case .large: 18
        case .extraLarge: 22
        case .accessoryCircular, .accessoryRectangular, .accessoryInline: 2
        }
    }

    private static func primaryMetricText(from texts: [String], fallback: String) -> String {
        if let tokenBearing = texts.first(where: { $0.contains("{{") }) {
            return tokenBearing
        }
        return texts.first ?? fallback
    }

    private static func trimmedNonEmpty(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func isStackContainer(_ type: WidgetNodeType) -> Bool {
        switch type {
        case .vstack, .hstack, .zstack: true
        default: false
        }
    }
}
