import SwiftUI
import Charts

/// Native SwiftUI Charts view supporting bar, line, and area marks across iOS and macOS.
public struct FichaChartView: View, Equatable {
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
        var result: [DataPoint] = []
        result.reserveCapacity(values.count)
        for index in values.indices {
            let label = index < labels.count ? labels[index] : "\(index + 1)"
            result.append(DataPoint(id: index, label: label, value: values[index]))
        }
        return result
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
        var summary = ""
        summary.reserveCapacity(values.count * 12)
        for index in values.indices {
            if index > 0 { summary.append(", ") }
            let label = index < labels.count ? labels[index] : "\(index + 1)"
            summary.append(label)
            summary.append(" ")
            summary.append(values[index].formatted())
        }
        return summary
    }
}

/// Native SwiftUI sparkline chart rendered with `Path` and gradient fill.
public struct FichaSparklineView: View, Equatable {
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
        var minVal = values[0]
        var maxVal = values[0]
        for value in values.dropFirst() {
            if value < minVal { minVal = value }
            if value > maxVal { maxVal = value }
        }
        let span = max(maxVal - minVal, 0.0001)
        let stepX = size.width / CGFloat(values.count - 1)
        let verticalInset: CGFloat = 4
        let usableHeight = max(size.height - verticalInset * 2, 1)

        var points: [CGPoint] = []
        points.reserveCapacity(values.count)
        for index in values.indices {
            let x = CGFloat(index) * stepX
            let normalizedY = (values[index] - minVal) / span
            let y = size.height - verticalInset - (CGFloat(normalizedY) * usableHeight)
            points.append(CGPoint(x: x, y: y))
        }
        return points
    }
}
