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

/// Native SwiftUI Charts view supporting bar, line, and area marks across iOS and macOS.
public struct FichaChartView: View {
    public let values: [Double]
    public let labels: [String]
    public let chartType: WidgetChartType
    public let tint: Color
    public let showAxes: Bool

    public init(
        values: [Double],
        labels: [String],
        chartType: WidgetChartType,
        tint: Color,
        showAxes: Bool = false
    ) {
        self.values = values
        self.labels = labels
        self.chartType = chartType
        self.tint = tint
        self.showAxes = showAxes
    }

    private struct DataPoint: Identifiable {
        let id: Int
        let label: String
        let value: Double
    }

    private var points: [DataPoint] {
        values.enumerated().map { index, val in
            let label = index < labels.count ? labels[index] : "\(index + 1)"
            return DataPoint(id: index, label: label, value: val)
        }
    }

    /// X positions are the (unique) point index so duplicate labels such as two "Mon" entries
    /// neither merge into one bar nor stack; the human-readable label is shown on the axis instead.
    private func xValue(_ point: DataPoint) -> String { "\(point.id)" }

    private func axisLabel(for raw: String) -> String {
        guard let index = Int(raw), labels.indices.contains(index) else { return raw }
        return labels[index]
    }

    public var body: some View {
        Group {
            if showAxes {
                baseChart
                    .chartXAxis {
                        AxisMarks { value in
                            AxisGridLine()
                            AxisValueLabel {
                                if let raw = value.as(String.self) {
                                    Text(axisLabel(for: raw))
                                }
                            }
                        }
                    }
                    .chartYAxis(.automatic)
            } else {
                baseChart
                    .chartXAxis(.hidden)
                    .chartYAxis(.hidden)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Chart"))
        .accessibilityValue(Text(accessibilitySummary))
    }

    private var baseChart: some View {
        Chart(points) { point in
            switch chartType {
            case .bar:
                BarMark(
                    x: .value("Index", xValue(point)),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(tint.gradient)
                .cornerRadius(4)
            case .line:
                LineMark(
                    x: .value("Index", xValue(point)),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(tint)
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
            case .area:
                AreaMark(
                    x: .value("Index", xValue(point)),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [tint.opacity(0.45), tint.opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Index", xValue(point)),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(tint)
                .interpolationMethod(.catmullRom)
            }
        }
    }

    private var accessibilitySummary: String {
        guard !values.isEmpty else { return "No data" }
        return points.map { "\($0.label) \($0.value.formatted())" }.joined(separator: ", ")
    }
}

/// Native SwiftUI sparkline chart rendered with `Path` and gradient fill.
public struct FichaSparklineView: View {
    public let values: [Double]
    public let tint: Color

    public init(values: [Double], tint: Color) {
        self.values = values
        self.tint = tint
    }

    public var body: some View {
        GeometryReader { geometry in
            let points = normalizedPoints(in: geometry.size)
            ZStack {
                if points.count >= 2 {
                    Path { path in
                        path.move(to: CGPoint(x: points[0].x, y: geometry.size.height))
                        for point in points {
                            path.addLine(to: point)
                        }
                        path.addLine(to: CGPoint(x: points.last!.x, y: geometry.size.height))
                        path.closeSubpath()
                    }
                    .fill(
                        LinearGradient(
                            colors: [tint.opacity(0.35), tint.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    Path { path in
                        path.move(to: points[0])
                        for point in points.dropFirst() {
                            path.addLine(to: point)
                        }
                    }
                    .stroke(tint, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Trend"))
        .accessibilityValue(Text(trendSummary))
    }

    private var trendSummary: String {
        guard let first = values.first, let last = values.last, values.count >= 2 else { return "No trend data" }
        if last > first { return "Rising from \(first.formatted()) to \(last.formatted())" }
        if last < first { return "Falling from \(first.formatted()) to \(last.formatted())" }
        return "Flat at \(first.formatted())"
    }

    private func normalizedPoints(in size: CGSize) -> [CGPoint] {
        guard values.count >= 2, size.width > 0, size.height > 0 else { return [] }
        let minVal = values.min() ?? 0
        let maxVal = values.max() ?? 1
        let span = max(maxVal - minVal, 0.0001)
        let stepX = size.width / CGFloat(values.count - 1)
        let verticalInset: CGFloat = 4
        let usableHeight = max(size.height - verticalInset * 2, 1)

        return values.enumerated().map { index, value in
            let x = CGFloat(index) * stepX
            let normalizedY = (value - minVal) / span
            let y = size.height - verticalInset - (CGFloat(normalizedY) * usableHeight)
            return CGPoint(x: x, y: y)
        }
    }
}

private struct FichaNodeModifierApplier: ViewModifier {
    let modifiers: WidgetNodeModifiers?
    let defaultAccentable: Bool

    #if canImport(WidgetKit)
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode
    #endif

    private var isAccentedRenderingMode: Bool {
        #if canImport(WidgetKit)
        widgetRenderingMode != .fullColor
        #else
        false
        #endif
    }

    /// Clamps untrusted numeric input so a hostile or mistyped spec cannot produce negative/NaN geometry.
    private static func clamp(_ value: Double?, _ range: ClosedRange<Double>) -> CGFloat? {
        guard let value, value.isFinite else { return nil }
        return CGFloat(min(max(value, range.lowerBound), range.upperBound))
    }

    func body(content: Content) -> some View {
        if let modifiers {
            let cornerRadius = Self.clamp(modifiers.cornerRadius, 0...200) ?? 0
            let styled = content
                .font(resolvedFont(modifiers))
                .ficha_monospacedDigit(modifiers.monospacedDigit)
                .ficha_foreground(modifiers.foregroundHex.flatMap { Color(hex: $0) })
                .lineLimit(modifiers.lineLimit.flatMap { $0 > 0 ? min($0, 20) : nil })
                .padding(Self.clamp(modifiers.padding, 0...200) ?? 0)
                .frame(
                    width: Self.clamp(modifiers.frame?.width, 0...2000),
                    height: Self.clamp(modifiers.frame?.height, 0...2000)
                )
                .frame(
                    maxWidth: modifiers.frame?.resolvedMaxWidth,
                    maxHeight: modifiers.frame?.resolvedMaxHeight
                )
                .background(resolvedBackground(modifiers))
                .modifier(FichaNodeSurfaceModifier(surface: modifiers.surface, cornerRadius: cornerRadius))
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay {
                    if let border = modifiers.border, let borderColor = Color(hex: border.hex) {
                        RoundedRectangle(
                            cornerRadius: Self.clamp(border.cornerRadius ?? modifiers.cornerRadius, 0...200) ?? 8,
                            style: .continuous
                        )
                        .stroke(borderColor, lineWidth: Self.clamp(border.width, 0...50) ?? 1)
                    }
                }
                .opacity(Double(Self.clamp(modifiers.opacity, 0...1) ?? 1))

            #if canImport(WidgetKit)
            if modifiers.accentable ?? defaultAccentable {
                styled.widgetAccentable()
            } else {
                styled
            }
            #else
            styled
            #endif
        } else {
            #if canImport(WidgetKit)
            if defaultAccentable {
                content.widgetAccentable()
            } else {
                content
            }
            #else
            content
            #endif
        }
    }

    private func resolvedFont(_ modifiers: WidgetNodeModifiers) -> Font? {
        let weight = modifiers.weight?.swiftUIWeight
        let design = modifiers.design?.swiftUIDesign ?? .default

        switch modifiers.font {
        case .size(let size):
            let safeSize = size.isFinite ? min(max(size, 1), 200) : 14
            return .system(size: CGFloat(safeSize), weight: weight ?? .regular, design: design)
        case .style(let name):
            let textStyle: Font.TextStyle = switch name.lowercased() {
            case "largetitle": .largeTitle
            case "title": .title
            case "title2": .title2
            case "title3": .title3
            case "headline": .headline
            case "subheadline": .subheadline
            case "callout": .callout
            case "footnote": .footnote
            case "caption": .caption
            case "caption2": .caption2
            default: .body
            }
            var font = Font.system(textStyle, design: design)
            if let weight {
                font = font.weight(weight)
            }
            return font
        case nil:
            if weight != nil || modifiers.design != nil {
                return .system(size: 14, weight: weight ?? .regular, design: design)
            }
            return nil
        }
    }

    @ViewBuilder
    private func resolvedBackground(_ modifiers: WidgetNodeModifiers) -> some View {
        if modifiers.surface == nil, let hex = modifiers.background, let color = Color(hex: hex) {
            isAccentedRenderingMode ? color.opacity(0.18) : color
        }
    }
}

private struct FichaNodeSurfaceModifier: ViewModifier {
    let surface: WidgetNodeSurface?
    let cornerRadius: CGFloat

    @ViewBuilder
    func body(content: Content) -> some View {
        switch surface {
        case .liquidGlass:
            let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            if #available(iOS 26.0, macOS 26.0, *) {
                content.glassEffect(.regular, in: shape)
            } else {
                content.background(.ultraThinMaterial, in: shape)
            }
        case nil:
            content
        }
    }
}

/// Native SwiftUI circular gauge rendering for the `circular` and `circularCapacity` styles.
private struct FichaCircularGaugeView: View {
    let style: WidgetGaugeStyle
    let value: Double
    let bounds: ClosedRange<Double>
    let label: String
    let percent: Int
    let tint: Color

    var body: some View {
        if style == .circularCapacity {
            gauge
                .gaugeStyle(.accessoryCircularCapacity)
                .tint(tint)
        } else {
            gauge
                .gaugeStyle(.accessoryCircular)
                .tint(tint)
        }
    }

    private var gauge: some View {
        Gauge(value: value, in: bounds) {
            Text(label)
        } currentValueLabel: {
            Text("\(percent)%")
        }
    }
}

/// Draws a builder selection ring/fill around the matched node without changing layout.
private struct FichaNodeSelectionOverlay: ViewModifier {
    let isSelected: Bool
    let tint: Color

    @ViewBuilder
    func body(content: Content) -> some View {
        if isSelected {
            content
                .overlay {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(tint.opacity(0.12))
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(tint, lineWidth: 2.5)
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.9), lineWidth: 1)
                            .padding(1.5)
                    }
                    .allowsHitTesting(false)
                    .shadow(color: tint.opacity(0.5), radius: 4)
                }
        } else {
            content
        }
    }
}

private extension View {
    /// Applies `color` only when provided so nodes without an explicit color keep inheriting the
    /// foreground style of their parent (e.g. a container's `foregroundHex`).
    @ViewBuilder
    func ficha_foreground(_ color: Color?) -> some View {
        if let color {
            self.foregroundStyle(color)
        } else {
            self
        }
    }

    /// Applies monospaced digits only when explicitly enabled so default typography is unchanged.
    @ViewBuilder
    func ficha_monospacedDigit(_ enabled: Bool?) -> some View {
        if enabled == true {
            self.monospacedDigit()
        } else {
            self
        }
    }
}
