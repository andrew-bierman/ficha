import Charts
import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif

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

    private static let engine = FichaTemplateEngine()
    private static let defaultSeries: [Double] = [0.2, 0.5, 0.4, 0.8, 0.6, 0.9]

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

    /// Avoids allocating `path + [index]` for every child node when selection highlighting is disabled
    /// (WidgetKit Home Screen / Lock Screen renders and gallery previews).
    @inline(__always)
    private func childPath(at index: Int) -> [Int] {
        guard selectedPath != nil else { return [] }
        var next = path
        next.append(index)
        return next
    }

    public var body: some View {
        let modified = coreView
            .modifier(
                FichaNodeModifierApplier(
                    modifiers: node.modifiers,
                    defaultAccentable: Self.isHeroAccentableNode(node),
                    overdraws: node.type == .gauge
                )
            )

        Group {
            if let raw = node.url,
               !raw.isEmpty,
               let destination = Self.allowedDestinationURL(from: raw) {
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
        // Outermost, because the frame modifiers above would reset it: a price gets its width before the spacer
        // beside it does, so it is not shrunk next to empty space.
        .modifier(FichaPricePriority(isPrice: isPrice))
    }

    private var isPrice: Bool {
        guard node.type == .text else { return false }
        let text = Self.engine.render(node.text ?? "", data: data, now: now)
        return text.count <= 10 && text.hasPrefix("$")
    }

    @ViewBuilder
    private var coreView: some View {
        switch node.type {
        case .vstack:
            let children = node.children ?? []
            VStack(
                alignment: node.alignment?.horizontalAlignment ?? .center,
                spacing: node.spacing.map { CGFloat(min(max($0, 0), 200)) }
            ) {
                ForEach(children.indices, id: \.self) { index in
                    FichaNodeRenderer(
                        node: children[index],
                        accentHex: accentHex,
                        data: data,
                        images: images,
                        now: now,
                        selectedPath: selectedPath,
                        selectionTint: selectionTint,
                        path: childPath(at: index)
                    )
                }
            }

        case .hstack:
            let children = node.children ?? []
            HStack(
                alignment: node.alignment?.verticalAlignment ?? .center,
                spacing: node.spacing.map { CGFloat(min(max($0, 0), 200)) }
            ) {
                ForEach(children.indices, id: \.self) { index in
                    FichaNodeRenderer(
                        node: children[index],
                        accentHex: accentHex,
                        data: data,
                        images: images,
                        now: now,
                        selectedPath: selectedPath,
                        selectionTint: selectionTint,
                        path: childPath(at: index)
                    )
                }
            }

        case .zstack:
            let children = node.children ?? []
            ZStack(alignment: node.alignment?.zAlignment ?? .center) {
                ForEach(children.indices, id: \.self) { index in
                    FichaNodeRenderer(
                        node: children[index],
                        accentHex: accentHex,
                        data: data,
                        images: images,
                        now: now,
                        selectedPath: selectedPath,
                        selectionTint: selectionTint,
                        path: childPath(at: index)
                    )
                }
            }

        case .grid:
            let children = node.children ?? []
            let columnCount = min(max(1, node.columns ?? 2), FichaValidator.maxGridColumns)
            let spacing = CGFloat(min(max(node.spacing ?? 8, 0), 200))
            let gridColumns = Array(repeating: GridItem(.flexible(), spacing: spacing), count: columnCount)
            LazyVGrid(columns: gridColumns, alignment: node.alignment?.horizontalAlignment ?? .center, spacing: spacing) {
                ForEach(children.indices, id: \.self) { index in
                    FichaNodeRenderer(
                        node: children[index],
                        accentHex: accentHex,
                        data: data,
                        images: images,
                        now: now,
                        selectedPath: selectedPath,
                        selectionTint: selectionTint,
                        path: childPath(at: index)
                    )
                }
            }

        case .spacer:
            Spacer(minLength: node.spacing.map { CGFloat(min(max($0, 0), 200)) })

        case .divider:
            Divider()
                .overlay(Color.white.opacity(0.14))

        case .text:
            let rendered = Self.engine.render(node.text ?? "", data: data, now: now)
            if node.modifiers?.lineLimit == 1 || !rendered.contains(where: \.isWhitespace) {
                // A value ("$234.10", "7h 52m", "Local") shrinks to its column rather than wrapping or truncating.
                Text(rendered)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .multilineTextAlignment(node.alignment?.textAlignment ?? .leading)
            } else {
                Text(rendered)
                    .multilineTextAlignment(node.alignment?.textAlignment ?? .leading)
            }

        case .liveDate:
            let target = node.targetDate.flatMap { Self.engine.resolveDate($0, data: data, now: now) } ?? now
            let style = (node.dateStyle ?? .timer).swiftUIStyle
            Text(target, style: style)
                .multilineTextAlignment(node.alignment?.textAlignment ?? .leading)

        case .symbol:
            Image(systemName: node.systemName ?? "sparkles")
                .accessibilityLabel(Text(Self.engine.render(node.label ?? "", data: data, now: now)))
                .accessibilityHidden((node.label ?? "").isEmpty)

        case .image:
            let resolvedURL = Self.engine.render(node.imageURL ?? "", data: data, now: now)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let mode = (node.contentMode ?? .fit).swiftUIMode
            let imageLabel = Self.engine.render(node.label ?? "", data: data, now: now)
            Group {
                if let imageData = images[resolvedURL],
                   let platformImage = FichaImageDecodeCache.shared.image(for: imageData, key: resolvedURL) {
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
                   let parsed = Self.engine.resolveDouble(template: template, data: data, now: now) {
                    return parsed
                }
                return node.value ?? 0
            }()
            let clamped = min(max(resolvedValue, minVal), maxVal)
            let tint = Color(hex: node.modifiers?.foregroundHex ?? accentHex) ?? .accentColor
            let labelText = Self.engine.render(node.label ?? "", data: data, now: now)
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
                                // Not `.secondary`: under the gauge's tint that is a faint tint, unreadable on dark cards.
                                .foregroundStyle(Color.primary.opacity(0.75))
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
                    symbol: node.systemName,
                    percent: percent,
                    tint: tint
                )
                .equatable()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(labelText.isEmpty ? "Gauge" : labelText))
                .accessibilityValue(Text("\(percent) percent"))
            }

        case .badge:
            let rendered = Self.engine.render(node.text ?? "", data: data, now: now)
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
                .equatable()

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
            .equatable()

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
                        ForEach(children.indices, id: \.self) { index in
                            FichaNodeRenderer(
                                node: children[index],
                                accentHex: accentHex,
                                data: data,
                                images: images,
                                now: now,
                                selectedPath: selectedPath,
                                selectionTint: selectionTint,
                                path: childPath(at: index)
                            )
                        }
                    }
                } else {
                    let title = Self.engine.render(node.label ?? node.text ?? "Action", data: data, now: now)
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
            let title = Self.engine.render(node.label ?? node.text ?? "", data: data, now: now)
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
            // The system style is accent-blue text on the card, which cannot be read on the dark presets.
            .toggleStyle(FichaToggleStyle(accent: Color(hex: accentHex) ?? .accentColor))
        }
    }

    private static func allowedDestinationURL(from raw: String) -> URL? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let url = URL(string: trimmed),
              FichaURLPolicy.isAllowedLinkURL(url) else {
            return nil
        }
        return url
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
           let dynamic = Self.engine.resolveDoubleArray(keyPath: key, data: data),
           !dynamic.isEmpty {
            return dynamic
        }
        return node.values ?? Self.defaultSeries
    }

    private func resolvedLabels(count: Int) -> [String] {
        if let key = node.labelsKey,
           let dynamic = Self.engine.resolveStringArray(keyPath: key, data: data),
           dynamic.count >= count {
            return Array(dynamic.prefix(count))
        }
        if let staticLabels = node.labels, staticLabels.count >= count {
            return Array(staticLabels.prefix(count))
        }
        return (0..<count).map { "\($0 + 1)" }
    }
}

/// Label in the primary color with a checkmark and accent fill when on, so state and text both stay readable.
struct FichaToggleStyle: ToggleStyle {
    let accent: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            if configuration.isOn {
                Image(systemName: "checkmark")
            }
            configuration.label
        }
        .foregroundStyle(Color.primary)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(configuration.isOn ? accent.opacity(0.4) : Color.primary.opacity(0.1), in: Capsule())
    }
}

/// Only prices get a priority: setting one on every node, even zero, changes how spacers share a row.
private struct FichaPricePriority: ViewModifier {
    let isPrice: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if isPrice {
            content.layoutPriority(1)
        } else {
            content
        }
    }
}
