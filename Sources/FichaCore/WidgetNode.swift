import Foundation
import SwiftUI

/// Supported declarative node primitives.
public enum WidgetNodeType: String, Codable, CaseIterable, Sendable, Hashable {
    case vstack
    case hstack
    case zstack
    case grid
    case spacer
    case divider
    case text
    case liveDate
    case symbol
    case image
    case gauge
    case badge
    case sparkline
    case chart
    case shape
    case button
    case toggle
}

/// SwiftUI `Text.DateStyle` mapping for live ticking dates and timers.
public enum WidgetLiveDateStyle: String, Codable, CaseIterable, Sendable, Hashable {
    case timer
    case relative
    case offset
    case time
    case date

    public var swiftUIStyle: Text.DateStyle {
        switch self {
        case .timer: .timer
        case .relative: .relative
        case .offset: .offset
        case .time: .time
        case .date: .date
        }
    }
}

/// Interactive action kinds executed via `AppIntent` in WidgetKit.
public enum WidgetActionKind: String, Codable, CaseIterable, Sendable, Hashable {
    case refresh
    case toggleState
    case incrementState
    case setState
    case webhook
}

/// Declarative action specification for `button` and `toggle` nodes.
public struct WidgetNodeAction: Codable, Sendable, Hashable {
    public var type: WidgetActionKind
    public var stateKey: String?
    public var delta: Double?
    public var value: String?
    public var webhookURL: String?
    public var method: String?

    public init(
        type: WidgetActionKind,
        stateKey: String? = nil,
        delta: Double? = nil,
        value: String? = nil,
        webhookURL: String? = nil,
        method: String? = nil
    ) {
        self.type = type
        self.stateKey = stateKey
        self.delta = delta
        self.value = value
        self.webhookURL = webhookURL
        self.method = method
    }
}

/// Image scaling mode for `image` nodes.
public enum WidgetImageContentMode: String, Codable, CaseIterable, Sendable, Hashable {
    case fit
    case fill

    public var swiftUIMode: ContentMode {
        switch self {
        case .fit: .fit
        case .fill: .fill
        }
    }
}

/// Vector shape primitives for `shape` nodes.
public enum WidgetShapeKind: String, Codable, CaseIterable, Sendable, Hashable {
    case circle
    case capsule
    case roundedRectangle
    case rectangle
}

/// Chart mark types for `chart` nodes.
public enum WidgetChartType: String, Codable, CaseIterable, Sendable, Hashable {
    case bar
    case line
    case area
}

/// Visual style for `gauge` nodes; `linear` keeps the classic ProgressView look.
public enum WidgetGaugeStyle: String, Codable, CaseIterable, Sendable, Hashable {
    case linear
    case circular
    case circularCapacity
}

/// Alignment options for stack containers and text.
public enum WidgetAlignment: String, Codable, CaseIterable, Sendable, Hashable {
    case leading
    case center
    case trailing
    case top
    case bottom

    public var horizontalAlignment: HorizontalAlignment {
        switch self {
        case .leading: .leading
        case .trailing: .trailing
        default: .center
        }
    }

    public var verticalAlignment: VerticalAlignment {
        switch self {
        case .top: .top
        case .bottom: .bottom
        default: .center
        }
    }

    public var zAlignment: Alignment {
        switch self {
        case .leading: .leading
        case .trailing: .trailing
        case .top: .top
        case .bottom: .bottom
        case .center: .center
        }
    }

    public var textAlignment: TextAlignment {
        switch self {
        case .leading: .leading
        case .trailing: .trailing
        default: .center
        }
    }
}

/// Recursive declarative node representing a SwiftUI view in a Ficha widget.
public struct WidgetNode: Codable, Sendable, Hashable, Identifiable {
    public var id: String
    public var type: WidgetNodeType
    public var children: [WidgetNode]?
    public var spacing: Double?
    public var alignment: WidgetAlignment?

    // Content properties
    public var text: String?
    public var systemName: String?
    public var label: String?
    public var value: Double?
    public var valueTemplate: String?
    public var minValue: Double?
    public var maxValue: Double?
    public var gaugeStyle: WidgetGaugeStyle?
    public var values: [Double]?
    public var valuesKey: String?

    // Interactivity & deep links
    public var url: String?
    public var action: WidgetNodeAction?
    public var stateKey: String?

    // Live ticking dates & timers
    public var targetDate: String?
    public var dateStyle: WidgetLiveDateStyle?

    // Richer nodes: image, grid, shape, chart
    public var imageURL: String?
    public var contentMode: WidgetImageContentMode?
    public var columns: Int?
    public var shapeKind: WidgetShapeKind?
    public var cornerRadius: Double?
    public var chartType: WidgetChartType?
    public var labels: [String]?
    public var labelsKey: String?
    public var showAxes: Bool?

    // Modifiers
    public var modifiers: WidgetNodeModifiers?

    enum CodingKeys: String, CodingKey {
        case id, type, children, spacing, alignment
        case text, systemName, label, value, valueTemplate, minValue, maxValue, gaugeStyle, values, valuesKey
        case url, action, stateKey
        case targetDate, dateStyle
        case imageURL, contentMode, columns, shapeKind, cornerRadius, chartType, labels, labelsKey, showAxes
        case modifiers
    }

    public init(
        id: String = UUID().uuidString,
        type: WidgetNodeType,
        spacing: Double? = nil,
        alignment: WidgetAlignment? = nil,
        children: [WidgetNode]? = nil,
        text: String? = nil,
        systemName: String? = nil,
        label: String? = nil,
        value: Double? = nil,
        valueTemplate: String? = nil,
        minValue: Double? = nil,
        maxValue: Double? = nil,
        gaugeStyle: WidgetGaugeStyle? = nil,
        values: [Double]? = nil,
        valuesKey: String? = nil,
        url: String? = nil,
        action: WidgetNodeAction? = nil,
        stateKey: String? = nil,
        targetDate: String? = nil,
        dateStyle: WidgetLiveDateStyle? = nil,
        imageURL: String? = nil,
        contentMode: WidgetImageContentMode? = nil,
        columns: Int? = nil,
        shapeKind: WidgetShapeKind? = nil,
        cornerRadius: Double? = nil,
        chartType: WidgetChartType? = nil,
        labels: [String]? = nil,
        labelsKey: String? = nil,
        showAxes: Bool? = nil,
        modifiers: WidgetNodeModifiers? = nil
    ) {
        self.id = id
        self.type = type
        self.children = children
        self.spacing = spacing
        self.alignment = alignment
        self.text = text
        self.systemName = systemName
        self.label = label
        self.value = value
        self.valueTemplate = valueTemplate
        self.minValue = minValue
        self.maxValue = maxValue
        self.gaugeStyle = gaugeStyle
        self.values = values
        self.valuesKey = valuesKey
        self.url = url
        self.action = action
        self.stateKey = stateKey
        self.targetDate = targetDate
        self.dateStyle = dateStyle
        self.imageURL = imageURL
        self.contentMode = contentMode
        self.columns = columns
        self.shapeKind = shapeKind
        self.cornerRadius = cornerRadius
        self.chartType = chartType
        self.labels = labels
        self.labelsKey = labelsKey
        self.showAxes = showAxes
        self.modifiers = modifiers
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.type = try container.decode(WidgetNodeType.self, forKey: .type)
        self.children = try container.decodeIfPresent([WidgetNode].self, forKey: .children)
        self.spacing = try container.decodeIfPresent(Double.self, forKey: .spacing)
        self.alignment = try container.decodeIfPresent(WidgetAlignment.self, forKey: .alignment)
        self.text = try container.decodeIfPresent(String.self, forKey: .text)
        self.systemName = try container.decodeIfPresent(String.self, forKey: .systemName)
        self.label = try container.decodeIfPresent(String.self, forKey: .label)
        self.value = try container.decodeIfPresent(Double.self, forKey: .value)
        self.valueTemplate = try container.decodeIfPresent(String.self, forKey: .valueTemplate)
        self.minValue = try container.decodeIfPresent(Double.self, forKey: .minValue)
        self.maxValue = try container.decodeIfPresent(Double.self, forKey: .maxValue)
        self.gaugeStyle = try container.decodeIfPresent(WidgetGaugeStyle.self, forKey: .gaugeStyle)
        self.values = try container.decodeIfPresent([Double].self, forKey: .values)
        self.valuesKey = try container.decodeIfPresent(String.self, forKey: .valuesKey)
        self.url = try container.decodeIfPresent(String.self, forKey: .url)
        self.action = try container.decodeIfPresent(WidgetNodeAction.self, forKey: .action)
        self.stateKey = try container.decodeIfPresent(String.self, forKey: .stateKey)
        self.targetDate = try container.decodeIfPresent(String.self, forKey: .targetDate)
        self.dateStyle = try container.decodeIfPresent(WidgetLiveDateStyle.self, forKey: .dateStyle)
        self.imageURL = try container.decodeIfPresent(String.self, forKey: .imageURL)
        self.contentMode = try container.decodeIfPresent(WidgetImageContentMode.self, forKey: .contentMode)
        self.columns = try container.decodeIfPresent(Int.self, forKey: .columns)
        self.shapeKind = try container.decodeIfPresent(WidgetShapeKind.self, forKey: .shapeKind)
        self.cornerRadius = try container.decodeIfPresent(Double.self, forKey: .cornerRadius)
        self.chartType = try container.decodeIfPresent(WidgetChartType.self, forKey: .chartType)
        self.labels = try container.decodeIfPresent([String].self, forKey: .labels)
        self.labelsKey = try container.decodeIfPresent(String.self, forKey: .labelsKey)
        self.showAxes = try container.decodeIfPresent(Bool.self, forKey: .showAxes)
        self.modifiers = try container.decodeIfPresent(WidgetNodeModifiers.self, forKey: .modifiers)
    }
}
