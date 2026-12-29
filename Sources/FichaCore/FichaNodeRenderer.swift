import Charts
import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Renders a complete `WidgetDocument` including its background, accent, and recursive `root` node.
/// Shared by both `FichaApp` (live previews) and `FichaWidget` (WidgetKit extension) for 100% identical rendering.
public struct FichaDocumentView: View {
    public let document: WidgetDocument
    public let family: WidgetFamilyKind
    public let data: [String: Any]
    public let images: [String: Data]
    public let now: Date
    /// Child-index path of the node highlighted by the builder (root is `[]`); `nil` disables highlighting.
    public let selectedPath: [Int]?
    /// Whether to render the document background inside the view's `ZStack`.
    /// `FichaWidget` passes `false` and supplies `FichaDocumentBackgroundView` via `.containerBackground(for: .widget)`.
    public let showsBackground: Bool

    public init(
        document: WidgetDocument,
        family: WidgetFamilyKind? = nil,
        data: [String: Any] = [:],
        images: [String: Data] = [:],
        now: Date = Date(),
        selectedPath: [Int]? = nil,
        showsBackground: Bool = true
    ) {
        self.document = document
        self.family = family ?? document.family
        self.data = data
        self.images = images
        self.now = now
        self.selectedPath = selectedPath
        self.showsBackground = showsBackground
    }

    public var body: some View {
        let resolvedDocument = WidgetThemeResolver.resolve(document)
        let rootNode = resolvedDocument.resolvedRoot(for: family)
        let content = ZStack {
            if showsBackground {
                FichaDocumentBackgroundView(document: resolvedDocument, family: family)
            }
            FichaNodeRenderer(
                node: rootNode,
                accentHex: resolvedDocument.accentHex,
                data: data,
                images: images,
                now: now,
                selectedPath: selectedPath
            )
        }

        if let rawURL = document.widgetURL?.trimmingCharacters(in: .whitespacesAndNewlines),
           !rawURL.isEmpty,
           let url = URL(string: rawURL),
           FichaURLPolicy.isAllowedLinkURL(url) {
            content.widgetURL(url)
        } else {
            content
        }
    }
}

/// Renders a `WidgetDocument`'s background for both in-app previews and WidgetKit `.containerBackground(for: .widget)`.
public struct FichaDocumentBackgroundView: View {
    public let document: WidgetDocument
    public let family: WidgetFamilyKind

    public init(document: WidgetDocument, family: WidgetFamilyKind) {
        self.document = document
        self.family = family
    }

    public var body: some View {
        let background = document.resolvedBackground
        if family.isAccessory {
            Color.clear
        } else {
            switch background.type {
            case .solid:
                Color(hex: background.hex ?? "#0F172A") ?? Color(red: 0.06, green: 0.09, blue: 0.16)
            case .gradient:
                let start = Color(hex: background.startHex ?? "#0F172A") ?? .black
                let end = Color(hex: background.endHex ?? "#1E293B") ?? .gray
                let direction = background.direction ?? .topLeadingToBottomTrailing
                LinearGradient(
                    colors: [start, end],
                    startPoint: direction.startPoint,
                    endPoint: direction.endPoint
                )
            case .system:
                Color.clear
            case .liquidGlass:
                if #available(iOS 26.0, macOS 26.0, *) {
                    Color.clear
                        .glassEffect(
                            .regular,
                            in: RoundedRectangle(cornerRadius: family.previewCornerRadius, style: .continuous)
                        )
                } else {
                    Rectangle().fill(.ultraThinMaterial)
                }
            }
        }
    }
}

/// Recursively renders a `WidgetNode` and its SwiftUI modifiers.
public struct FichaNodeRenderer: View {
    public let node: WidgetNode
    public let accentHex: String
    public let data: [String: Any]
    public let images: [String: Data]
    public let now: Date
    /// Child-index path of the node highlighted by the builder; `nil` disables highlighting.
    public let selectedPath: [Int]?
    /// Stroke/fill tint used for the selection highlight; defaults to the document accent color.
    public let selectionTint: Color
    /// Child-index path of this node relative to the rendered root.
    private let path: [Int]

    private let engine = FichaTemplateEngine()

    public init(
        node: WidgetNode,
        accentHex: String = "#38BDF8",
        data: [String: Any] = [:],
        images: [String: Data] = [:],
        now: Date = Date(),
        selectedPath: [Int]? = nil,
        selectionTint: Color? = nil,
        path: [Int] = []
    ) {
        self.node = node
        self.accentHex = accentHex
        self.data = data
        self.images = images
        self.now = now
        self.selectedPath = selectedPath
        self.selectionTint = selectionTint ?? Color(hex: accentHex) ?? .accentColor
        self.path = path
    }

    public var body: some View {
        let modified = coreView
            .modifier(
                FichaNodeModifierApplier(
                    modifiers: node.modifiers,
                    defaultAccentable: Self.isHeroAccentableNode(node)
                )
            )

        Group {
            if let rawURL = node.url?.trimmingCharacters(in: .whitespacesAndNewlines),
               !rawURL.isEmpty,
               let destination = URL(string: rawURL),
               FichaURLPolicy.isAllowedLinkURL(destination) {
                Link(destination: destination) {
                    modified
                }
            } else {
                modified
            }
        }
        .modifier(
            FichaNodeSelectionOverlay(
                isSelected: selectedPath == path,
                tint: selectionTint
            )
        )
    }

    @ViewBuilder
    private var coreView: some View {
        switch node.type {
        case .vstack:
            VStack(
                alignment: node.alignment?.horizontalAlignment ?? .center,
                spacing: node.spacing.map { CGFloat(min(max($0, 0), 200)) }
            ) {
                ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { index, child in
                    FichaNodeRenderer(
                        node: child,
                        accentHex: accentHex,
                        data: data,
                        images: images,
                        now: now,
                        selectedPath: selectedPath,
                        selectionTint: selectionTint,
                        path: path + [index]
                    )
                }
            }

        case .hstack:
            HStack(
                alignment: node.alignment?.verticalAlignment ?? .center,
                spacing: node.spacing.map { CGFloat(min(max($0, 0), 200)) }
            ) {
                ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { index, child in
                    FichaNodeRenderer(
                        node: child,
                        accentHex: accentHex,
                        data: data,
                        images: images,
                        now: now,
                        selectedPath: selectedPath,
                        selectionTint: selectionTint,
                        path: path + [index]
                    )
                }
            }

        case .zstack:
            ZStack(alignment: node.alignment?.zAlignment ?? .center) {
                ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { index, child in
                    FichaNodeRenderer(
                        node: child,
                        accentHex: accentHex,
                        data: data,
                        images: images,
                        now: now,
                        selectedPath: selectedPath,
                        selectionTint: selectionTint,
                        path: path + [index]
                    )
                }
            }

        case .grid:
            let columnCount = min(max(1, node.columns ?? 2), FichaValidator.maxGridColumns)
            let spacing = CGFloat(min(max(node.spacing ?? 8, 0), 200))
            let gridColumns = Array(repeating: GridItem(.flexible(), spacing: spacing), count: columnCount)
            LazyVGrid(columns: gridColumns, alignment: node.alignment?.horizontalAlignment ?? .center, spacing: spacing) {
                ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { index, child in
                    FichaNodeRenderer(
                        node: child,
                        accentHex: accentHex,
                        data: data,
                        images: images,
                        now: now,
                        selectedPath: selectedPath,
                        selectionTint: selectionTint,
                        path: path + [index]
                    )
                }
            }

        case .spacer:
            Spacer(minLength: node.spacing.map { CGFloat(min(max($0, 0), 200)) })

        case .divider:
            Divider()
                .overlay(Color.white.opacity(0.14))

        case .text:
            let rendered = engine.render(node.text ?? "", data: data, now: now)
            Text(rendered)
                .multilineTextAlignment(node.alignment?.textAlignment ?? .leading)

        case .liveDate:
            let target = node.targetDate.flatMap { engine.resolveDate($0, data: data, now: now) } ?? now
            let style = (node.dateStyle ?? .timer).swiftUIStyle
            Text(target, style: style)
                .multilineTextAlignment(node.alignment?.textAlignment ?? .leading)

        case .symbol:
            Image(systemName: node.systemName ?? "sparkles")
                .accessibilityLabel(Text(engine.render(node.label ?? "", data: data, now: now)))
                .accessibilityHidden((node.label ?? "").isEmpty)

        case .image:
            let resolvedURL = engine.render(node.imageURL ?? "", data: data, now: now)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let mode = (node.contentMode ?? .fit).swiftUIMode
            let imageLabel = engine.render(node.label ?? "", data: data, now: now)
            Group {
                if let imageData = images[resolvedURL], let platformImage = makePlatformImage(from: imageData) {
                    platformImage
                        .resizable()
                        .aspectRatio(contentMode: mode)
                } else {
                    Image(systemName: node.systemName ?? "photo")
                        .aspectRatio(contentMode: mode)
                }
            }
            .accessibilityLabel(Text(imageLabel))
            .accessibilityHidden(imageLabel.isEmpty)

        case .gauge:
            let minVal = node.minValue ?? 0
            let maxVal = max(node.maxValue ?? 1, minVal + 0.0001)
            let resolvedValue: Double = {
                if let template = node.valueTemplate,
                   let parsed = engine.resolveDouble(template: template, data: data, now: now) {
                    return parsed
                }
                return node.value ?? 0
            }()
            let clamped = min(max(resolvedValue, minVal), maxVal)
            let tint = Color(hex: node.modifiers?.foregroundHex ?? accentHex) ?? .accentColor
            let labelText = engine.render(node.label ?? "", data: data, now: now)
            let percent = Int(round(((clamped - minVal) / (maxVal - minVal)) * 100))
            let gaugeStyle = node.gaugeStyle ?? .linear

            switch gaugeStyle {
            case .linear:
                // Preserve the classic linear ProgressView gauge as the default rendering.
                VStack(alignment: .leading, spacing: 4) {
                    if !labelText.isEmpty {
                        HStack {
                            Text(labelText)
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(percent)%")
                                .font(.caption2.monospacedDigit().weight(.semibold))
                                .foregroundStyle(tint)
                        }
                    }
                    ProgressView(value: clamped - minVal, total: maxVal - minVal)
                        .tint(tint)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(labelText.isEmpty ? "Gauge" : labelText))
                .accessibilityValue(Text("\(percent) percent"))

            case .circular, .circularCapacity:
                FichaCircularGaugeView(
                    style: gaugeStyle,
                    value: clamped,
                    bounds: minVal...maxVal,
                    label: labelText.isEmpty ? "Gauge" : labelText,
                    percent: percent,
                    tint: tint
                )
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(labelText.isEmpty ? "Gauge" : labelText))
                .accessibilityValue(Text("\(percent) percent"))
            }

        case .badge:
            let rendered = engine.render(node.text ?? "", data: data, now: now)
            HStack(spacing: 4) {
                if let systemName = node.systemName, !systemName.isEmpty {
                    Image(systemName: systemName)
                }
                Text(rendered)
            }

        case .sparkline:
            let series = resolvedSeries()
            let tint = Color(hex: node.modifiers?.foregroundHex ?? accentHex) ?? .accentColor
            FichaSparklineView(values: series, tint: tint)

        case .chart:
            let series = resolvedSeries()
            let labels = resolvedLabels(count: series.count)
            let tint = Color(hex: node.modifiers?.foregroundHex ?? accentHex) ?? .accentColor
            FichaChartView(
                values: series,
                labels: labels,
                chartType: node.chartType ?? .bar,
                tint: tint,
                showAxes: node.showAxes ?? false
            )

        case .shape:
            let fill = Color(hex: node.modifiers?.foregroundHex ?? accentHex) ?? .accentColor
            let radius = CGFloat(node.cornerRadius ?? node.modifiers?.cornerRadius ?? 8)
            switch node.shapeKind ?? .roundedRectangle {
            case .circle:
                Circle().fill(fill)
            case .capsule:
                Capsule().fill(fill)
            case .roundedRectangle:
                RoundedRectangle(cornerRadius: radius, style: .continuous).fill(fill)
            case .rectangle:
                Rectangle().fill(fill)
            }

        case .button:
            let action = node.action ?? WidgetNodeAction(type: .refresh, stateKey: node.stateKey)
            Button(intent: FichaActionIntent(action: action, fallbackStateKey: node.stateKey)) {
                if let children = node.children, !children.isEmpty {
                    HStack(spacing: CGFloat(min(max(node.spacing ?? 6, 0), 200))) {
                        ForEach(Array(children.enumerated()), id: \.offset) { index, child in
                            FichaNodeRenderer(
                                node: child,
                                accentHex: accentHex,
                                data: data,
                                images: images,
                                now: now,
                                selectedPath: selectedPath,
                                selectionTint: selectionTint,
                                path: path + [index]
                            )
                        }
                    }
                } else {
                    let title = engine.render(node.label ?? node.text ?? "Action", data: data, now: now)
                    HStack(spacing: 4) {
                        if let systemName = node.systemName, !systemName.isEmpty {
                            Image(systemName: systemName)
                        }
                        if !title.isEmpty {
                            Text(title)
                        }
                    }
                }
            }
            .buttonStyle(.plain)

        case .toggle:
            let key = node.stateKey ?? node.action?.stateKey ?? "default"
            let defaultOn = (node.value ?? 0) != 0
            let isOn = FichaStateStore.shared.bool(forKey: key, defaultValue: defaultOn)
            let title = engine.render(node.label ?? node.text ?? "", data: data, now: now)
            Toggle(isOn: isOn, intent: FichaToggleIntent(stateKey: key, webhookURL: node.action?.webhookURL, defaultOn: defaultOn)) {
                HStack(spacing: 4) {
                    if let systemName = node.systemName, !systemName.isEmpty {
                        Image(systemName: systemName)
                    }
                    if !title.isEmpty {
                        Text(title)
                    }
                }
            }
        }
    }

    private static func isHeroAccentableNode(_ node: WidgetNode) -> Bool {
        switch node.type {
        case .gauge, .sparkline, .chart, .symbol, .badge, .liveDate:
            return true
        case .text:
            if case .size(let size)? = node.modifiers?.font {
                return size >= 24
            }
            return false
        default:
            return false
        }
    }

    private func resolvedSeries() -> [Double] {
        if let key = node.valuesKey,
           let dynamic = engine.resolveDoubleArray(keyPath: key, data: data),
           !dynamic.isEmpty {
            return dynamic
        }
        return node.values ?? [0.2, 0.5, 0.4, 0.8, 0.6, 0.9]
    }

    private func resolvedLabels(count: Int) -> [String] {
        if let key = node.labelsKey,
           let dynamic = engine.resolveStringArray(keyPath: key, data: data),
           dynamic.count >= count {
            return Array(dynamic.prefix(count))
        }
        if let staticLabels = node.labels, staticLabels.count >= count {
            return Array(staticLabels.prefix(count))
        }
        return (0..<count).map { "\($0 + 1)" }
    }

    private func makePlatformImage(from data: Data) -> Image? {
        #if canImport(UIKit)
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
        #elseif canImport(AppKit)
        guard let nsImage = NSImage(data: data) else { return nil }
        return Image(nsImage: nsImage)
        #else
        return nil
        #endif
    }
}
