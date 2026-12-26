import SwiftUI

/// Renders a complete `WidgetDocument` including its background, accent, and recursive `root` node.
/// Shared by both `FormaApp` (live previews) and `FormaWidget` (WidgetKit extension) for 100% identical rendering.
public struct FormaDocumentView: View {
    public let document: WidgetDocument
    public let data: [String: Any]
    public let now: Date

    public init(document: WidgetDocument, data: [String: Any] = [:], now: Date = Date()) {
        self.document = document
        self.data = data
        self.now = now
    }

    public var body: some View {
        ZStack {
            backgroundView
            FormaNodeRenderer(
                node: document.root,
                accentHex: document.accentHex,
                data: data,
                now: now
            )
        }
    }

    @ViewBuilder
    private var backgroundView: some View {
        switch document.background.type {
        case .solid:
            Color(hex: document.background.hex ?? "#0F172A") ?? Color(red: 0.06, green: 0.09, blue: 0.16)
        case .gradient:
            let start = Color(hex: document.background.startHex ?? "#0F172A") ?? .black
            let end = Color(hex: document.background.endHex ?? "#1E293B") ?? .gray
            let direction = document.background.direction ?? .topLeadingToBottomTrailing
            LinearGradient(
                colors: [start, end],
                startPoint: direction.startPoint,
                endPoint: direction.endPoint
            )
        case .system:
            Color.clear
        }
    }
}

/// Recursively renders a `WidgetNode` and its SwiftUI modifiers.
public struct FormaNodeRenderer: View {
    public let node: WidgetNode
    public let accentHex: String
    public let data: [String: Any]
    public let now: Date

    private let engine = FormaTemplateEngine()

    public init(node: WidgetNode, accentHex: String = "#38BDF8", data: [String: Any] = [:], now: Date = Date()) {
        self.node = node
        self.accentHex = accentHex
        self.data = data
        self.now = now
    }

    public var body: some View {
        coreView
            .modifier(FormaNodeModifierApplier(modifiers: node.modifiers))
    }

    @ViewBuilder
    private var coreView: some View {
        switch node.type {
        case .vstack:
            VStack(
                alignment: node.alignment?.horizontalAlignment ?? .center,
                spacing: node.spacing.map { CGFloat($0) }
            ) {
                ForEach(node.children ?? []) { child in
                    FormaNodeRenderer(node: child, accentHex: accentHex, data: data, now: now)
                }
            }

        case .hstack:
            HStack(
                alignment: node.alignment?.verticalAlignment ?? .center,
                spacing: node.spacing.map { CGFloat($0) }
            ) {
                ForEach(node.children ?? []) { child in
                    FormaNodeRenderer(node: child, accentHex: accentHex, data: data, now: now)
                }
            }

        case .zstack:
            ZStack(alignment: node.alignment?.zAlignment ?? .center) {
                ForEach(node.children ?? []) { child in
                    FormaNodeRenderer(node: child, accentHex: accentHex, data: data, now: now)
                }
            }

        case .spacer:
            Spacer(minLength: node.spacing.map { CGFloat($0) })

        case .divider:
            Divider()
                .overlay(Color.white.opacity(0.14))

        case .text:
            let rendered = engine.render(node.text ?? "", data: data, now: now)
            Text(rendered)
                .multilineTextAlignment(node.alignment?.textAlignment ?? .leading)

        case .symbol:
            Image(systemName: node.systemName ?? "sparkles")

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

            VStack(alignment: .leading, spacing: 4) {
                if !labelText.isEmpty {
                    HStack {
                        Text(labelText)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(Int(round(((clamped - minVal) / (maxVal - minVal)) * 100)))%")
                            .font(.caption2.monospacedDigit().weight(.semibold))
                            .foregroundStyle(tint)
                    }
                }
                ProgressView(value: clamped - minVal, total: maxVal - minVal)
                    .tint(tint)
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
            let series: [Double] = {
                if let key = node.valuesKey,
                   let dynamic = engine.resolveDoubleArray(keyPath: key, data: data),
                   !dynamic.isEmpty {
                    return dynamic
                }
                return node.values ?? [0.2, 0.5, 0.4, 0.8, 0.6, 0.9]
            }()
            let tint = Color(hex: node.modifiers?.foregroundHex ?? accentHex) ?? .accentColor
            FormaSparklineView(values: series, tint: tint)
        }
    }
}

/// Native SwiftUI sparkline chart rendered with `Path` and gradient fill.
public struct FormaSparklineView: View {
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

private struct FormaNodeModifierApplier: ViewModifier {
    let modifiers: WidgetNodeModifiers?

    func body(content: Content) -> some View {
        if let modifiers {
            content
                .font(resolvedFont(modifiers))
                .foregroundStyle(resolvedForeground(modifiers))
                .lineLimit(modifiers.lineLimit)
                .padding(modifiers.padding.map { CGFloat($0) } ?? 0)
                .frame(
                    width: modifiers.frame?.width.map { CGFloat($0) },
                    height: modifiers.frame?.height.map { CGFloat($0) }
                )
                .frame(
                    maxWidth: modifiers.frame?.resolvedMaxWidth,
                    maxHeight: modifiers.frame?.resolvedMaxHeight
                )
                .background(resolvedBackground(modifiers))
                .clipShape(RoundedRectangle(cornerRadius: CGFloat(modifiers.cornerRadius ?? 0), style: .continuous))
                .overlay {
                    if let border = modifiers.border, let borderColor = Color(hex: border.hex) {
                        RoundedRectangle(
                            cornerRadius: CGFloat(border.cornerRadius ?? modifiers.cornerRadius ?? 8),
                            style: .continuous
                        )
                        .stroke(borderColor, lineWidth: CGFloat(border.width ?? 1))
                    }
                }
                .opacity(modifiers.opacity ?? 1.0)
        } else {
            content
        }
    }

    private func resolvedFont(_ modifiers: WidgetNodeModifiers) -> Font? {
        let weight = modifiers.weight?.swiftUIWeight
        let design = modifiers.design?.swiftUIDesign ?? .default

        switch modifiers.font {
        case .size(let size):
            return .system(size: CGFloat(size), weight: weight ?? .regular, design: design)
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

    private func resolvedForeground(_ modifiers: WidgetNodeModifiers) -> AnyShapeStyle {
        if let hex = modifiers.foregroundHex, let color = Color(hex: hex) {
            return AnyShapeStyle(color)
        }
        return AnyShapeStyle(.primary)
    }

    @ViewBuilder
    private func resolvedBackground(_ modifiers: WidgetNodeModifiers) -> some View {
        if let hex = modifiers.background, let color = Color(hex: hex) {
            color
        }
    }
}
