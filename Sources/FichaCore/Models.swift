import Foundation
import SwiftUI

/// Supported widget families matching WidgetKit's Home Screen, Lock Screen, and iPadOS/macOS sizes.
public enum WidgetFamilyKind: String, Codable, CodingKeyRepresentable, CaseIterable, Sendable, Hashable, Identifiable {
    case small
    case medium
    case large
    case extraLarge
    case accessoryCircular
    case accessoryRectangular
    case accessoryInline

    public var id: String { rawValue }

    public var isAccessory: Bool {
        switch self {
        case .accessoryCircular, .accessoryRectangular, .accessoryInline:
            return true
        case .small, .medium, .large, .extraLarge:
            return false
        }
    }

    public var displayName: String {
        switch self {
        case .small: "Small"
        case .medium: "Medium"
        case .large: "Large"
        case .extraLarge: "Extra Large"
        case .accessoryCircular: "Lock Circular"
        case .accessoryRectangular: "Lock Rectangular"
        case .accessoryInline: "Lock Inline"
        }
    }

    /// Standard preview dimensions (points) used in the in-app gallery and editor.
    public var previewSize: CGSize {
        switch self {
        case .small: CGSize(width: 170, height: 170)
        case .medium: CGSize(width: 364, height: 170)
        case .large: CGSize(width: 364, height: 364)
        case .extraLarge: CGSize(width: 715, height: 364)
        case .accessoryCircular: CGSize(width: 76, height: 76)
        case .accessoryRectangular: CGSize(width: 172, height: 76)
        case .accessoryInline: CGSize(width: 220, height: 36)
        }
    }

    /// Corner radius used for in-app preview clipping.
    public var previewCornerRadius: CGFloat {
        switch self {
        case .accessoryCircular: 38
        case .accessoryRectangular: 14
        case .accessoryInline: 10
        case .small, .medium, .large, .extraLarge: 22
        }
    }
}

/// Gradient direction for widget backgrounds.
public enum WidgetGradientDirection: String, Codable, CaseIterable, Sendable, Hashable {
    case topToBottom
    case leadingToTrailing
    case topLeadingToBottomTrailing

    public var startPoint: UnitPoint {
        switch self {
        case .topToBottom: .top
        case .leadingToTrailing: .leading
        case .topLeadingToBottomTrailing: .topLeading
        }
    }

    public var endPoint: UnitPoint {
        switch self {
        case .topToBottom: .bottom
        case .leadingToTrailing: .trailing
        case .topLeadingToBottomTrailing: .bottomTrailing
        }
    }
}

/// Background style for a widget document.
public struct WidgetBackground: Codable, Sendable, Hashable {
    public enum Kind: String, Codable, CaseIterable, Sendable, Hashable {
        case solid
        case gradient
        case system
        case liquidGlass
    }

    public var type: Kind
    public var hex: String?
    public var startHex: String?
    public var endHex: String?
    public var direction: WidgetGradientDirection?

    public init(
        type: Kind = .solid,
        hex: String? = "#111827",
        startHex: String? = nil,
        endHex: String? = nil,
        direction: WidgetGradientDirection? = .topLeadingToBottomTrailing
    ) {
        self.type = type
        self.hex = hex
        self.startHex = startHex
        self.endHex = endHex
        self.direction = direction
    }

    public static func solid(_ hex: String) -> WidgetBackground {
        WidgetBackground(type: .solid, hex: hex)
    }

    public static func gradient(
        _ startHex: String,
        _ endHex: String,
        direction: WidgetGradientDirection = .topLeadingToBottomTrailing
    ) -> WidgetBackground {
        WidgetBackground(type: .gradient, hex: nil, startHex: startHex, endHex: endHex, direction: direction)
    }

    public static let system = WidgetBackground(type: .system, hex: nil, direction: nil)
    public static let liquidGlass = WidgetBackground(type: .liquidGlass, hex: nil, direction: nil)
}

/// Remote JSON data source and optional offline sample JSON for live previews.
public struct WidgetDataSource: Codable, Sendable, Hashable {
    public var url: String?
    public var headers: [String: String]?
    public var sampleJSON: String?

    public init(url: String? = nil, headers: [String: String]? = nil, sampleJSON: String? = nil) {
        self.url = url
        self.headers = headers
        self.sampleJSON = sampleJSON
    }
}

/// Smart Stack relevance hint for `TimelineEntryRelevance`.
public struct WidgetRelevance: Codable, Sendable, Hashable {
    public var score: Double
    public var durationMinutes: Int?

    public init(score: Double, durationMinutes: Int? = 60) {
        self.score = score
        self.durationMinutes = durationMinutes
    }
}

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

/// SwiftUI font weight mapping.
public enum WidgetFontWeight: String, Codable, CaseIterable, Sendable, Hashable {
    case ultraLight
    case thin
    case light
    case regular
    case medium
    case semibold
    case bold
    case heavy
    case black

    public var swiftUIWeight: Font.Weight {
        switch self {
        case .ultraLight: .ultraLight
        case .thin: .thin
        case .light: .light
        case .regular: .regular
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        case .heavy: .heavy
        case .black: .black
        }
    }
}

/// SwiftUI font design mapping.
public enum WidgetFontDesign: String, Codable, CaseIterable, Sendable, Hashable {
    case `default`
    case rounded
    case monospaced
    case serif

    public var swiftUIDesign: Font.Design {
        switch self {
        case .default: .default
        case .rounded: .rounded
        case .monospaced: .monospaced
        case .serif: .serif
        }
    }
}

/// Font specification supporting either numeric point size or a semantic text style name.
public enum WidgetFont: Codable, Sendable, Hashable {
    case size(Double)
    case style(String)

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let number = try? container.decode(Double.self) {
            self = .size(number)
        } else if let text = try? container.decode(String.self) {
            self = .style(text)
        } else {
            throw DecodingError.typeMismatch(
                WidgetFont.self,
                DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Expected number or string for font")
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .size(let value):
            try container.encode(value)
        case .style(let name):
            try container.encode(name)
        }
    }
}

/// Frame dimensions; `maxWidth`/`maxHeight` accept `"infinity"` or a numeric point value.
public struct WidgetFrame: Codable, Sendable, Hashable {
    public var width: Double?
    public var height: Double?
    public var maxWidth: String?
    public var maxHeight: String?

    public init(width: Double? = nil, height: Double? = nil, maxWidth: String? = nil, maxHeight: String? = nil) {
        self.width = width
        self.height = height
        self.maxWidth = maxWidth
        self.maxHeight = maxHeight
    }

    public var resolvedMaxWidth: CGFloat? {
        Self.resolveDimension(maxWidth)
    }

    public var resolvedMaxHeight: CGFloat? {
        Self.resolveDimension(maxHeight)
    }

    private static func resolveDimension(_ raw: String?) -> CGFloat? {
        guard let raw else { return nil }
        if raw.lowercased() == "infinity" { return .infinity }
        if let numeric = Double(raw) { return CGFloat(numeric) }
        return nil
    }
}

/// Border modifier specification.
public struct WidgetBorder: Codable, Sendable, Hashable {
    public var hex: String
    public var width: Double?
    public var cornerRadius: Double?

    public init(hex: String, width: Double? = 1, cornerRadius: Double? = 8) {
        self.hex = hex
        self.width = width
        self.cornerRadius = cornerRadius
    }
}

/// Surface material applied to a `WidgetNode` container.
public enum WidgetNodeSurface: String, Codable, CaseIterable, Sendable, Hashable {
    case liquidGlass
}

/// Native SwiftUI & WidgetKit modifiers applicable to any `WidgetNode`.
public struct WidgetNodeModifiers: Codable, Sendable, Hashable {
    public var padding: Double?
    public var background: String?
    public var surface: WidgetNodeSurface?
    public var foregroundHex: String?
    public var cornerRadius: Double?
    public var frame: WidgetFrame?
    public var font: WidgetFont?
    public var weight: WidgetFontWeight?
    public var design: WidgetFontDesign?
    public var lineLimit: Int?
    public var opacity: Double?
    public var border: WidgetBorder?
    public var accentable: Bool?
    public var monospacedDigit: Bool?

    public init(
        padding: Double? = nil,
        background: String? = nil,
        surface: WidgetNodeSurface? = nil,
        foregroundHex: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        font: WidgetFont? = nil,
        weight: WidgetFontWeight? = nil,
        design: WidgetFontDesign? = nil,
        lineLimit: Int? = nil,
        opacity: Double? = nil,
        border: WidgetBorder? = nil,
        accentable: Bool? = nil,
        monospacedDigit: Bool? = nil
    ) {
        self.padding = padding
        self.background = background
        self.surface = surface
        self.foregroundHex = foregroundHex
        self.cornerRadius = cornerRadius
        self.frame = frame
        self.font = font
        self.weight = weight
        self.design = design
        self.lineLimit = lineLimit
        self.opacity = opacity
        self.border = border
        self.accentable = accentable
        self.monospacedDigit = monospacedDigit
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

/// Named, reusable style bundle that can be applied to any `WidgetDocument`.
/// Theme values act as defaults; explicit node modifiers always win.
public struct WidgetTheme: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var name: String
    public var background: WidgetBackground
    public var accentHex: String
    public var foregroundHex: String?
    public var fontDesign: WidgetFontDesign?
    public var fontWeight: WidgetFontWeight?
    public var cornerRadius: Double?
    public var border: WidgetBorder?
    public var spacing: Double?

    public init(
        id: UUID = UUID(),
        name: String,
        background: WidgetBackground = .solid("#0F172A"),
        accentHex: String = "#38BDF8",
        foregroundHex: String? = nil,
        fontDesign: WidgetFontDesign? = nil,
        fontWeight: WidgetFontWeight? = nil,
        cornerRadius: Double? = nil,
        border: WidgetBorder? = nil,
        spacing: Double? = nil
    ) {
        self.id = id
        self.name = name
        self.background = background
        self.accentHex = accentHex
        self.foregroundHex = foregroundHex
        self.fontDesign = fontDesign
        self.fontWeight = fontWeight
        self.cornerRadius = cornerRadius
        self.border = border
        self.spacing = spacing
    }
}

/// Top-level persisted widget specification.
public struct WidgetDocument: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var name: String
    public var family: WidgetFamilyKind
    public var refreshMinutes: Int
    public var accentHex: String
    public var background: WidgetBackground
    public var theme: WidgetTheme?
    public var dataSource: WidgetDataSource?
    public var root: WidgetNode
    public var familyLayouts: [WidgetFamilyKind: WidgetNode]?
    public var widgetURL: String?
    public var entriesPath: String?
    public var relevance: WidgetRelevance?
    public var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, name, family, refreshMinutes, accentHex, background, theme, dataSource, root
        case familyLayouts, widgetURL, entriesPath, relevance, updatedAt
    }

    public init(
        id: UUID = UUID(),
        name: String,
        family: WidgetFamilyKind = .small,
        refreshMinutes: Int = 30,
        accentHex: String = "#38BDF8",
        background: WidgetBackground = .solid("#0F172A"),
        theme: WidgetTheme? = nil,
        dataSource: WidgetDataSource? = nil,
        root: WidgetNode,
        familyLayouts: [WidgetFamilyKind: WidgetNode]? = nil,
        widgetURL: String? = nil,
        entriesPath: String? = nil,
        relevance: WidgetRelevance? = nil,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.family = family
        self.refreshMinutes = refreshMinutes
        self.accentHex = accentHex
        self.background = background
        self.theme = theme
        self.dataSource = dataSource
        self.root = root
        self.familyLayouts = familyLayouts
        self.widgetURL = widgetURL
        self.entriesPath = entriesPath
        self.relevance = relevance
        self.updatedAt = updatedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.name = try container.decode(String.self, forKey: .name)
        self.family = try container.decodeIfPresent(WidgetFamilyKind.self, forKey: .family) ?? .small
        self.refreshMinutes = try container.decodeIfPresent(Int.self, forKey: .refreshMinutes) ?? 30
        self.accentHex = try container.decodeIfPresent(String.self, forKey: .accentHex) ?? "#38BDF8"
        self.background = try container.decodeIfPresent(WidgetBackground.self, forKey: .background) ?? .solid("#0F172A")
        self.theme = try container.decodeIfPresent(WidgetTheme.self, forKey: .theme)
        self.dataSource = try container.decodeIfPresent(WidgetDataSource.self, forKey: .dataSource)
        self.root = try container.decode(WidgetNode.self, forKey: .root)
        self.familyLayouts = try container.decodeIfPresent([WidgetFamilyKind: WidgetNode].self, forKey: .familyLayouts)
        self.widgetURL = try container.decodeIfPresent(String.self, forKey: .widgetURL)
        self.entriesPath = try container.decodeIfPresent(String.self, forKey: .entriesPath)
        self.relevance = try container.decodeIfPresent(WidgetRelevance.self, forKey: .relevance)
        self.updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }

    /// Effective background, preferring the attached theme when present.
    public var resolvedBackground: WidgetBackground {
        theme?.background ?? background
    }

    /// Effective accent hex, preferring the attached theme when present.
    public var resolvedAccentHex: String {
        theme?.accentHex ?? accentHex
    }

    /// Returns the layout tree for `targetFamily`, falling back to `root`.
    public func resolvedRoot(for targetFamily: WidgetFamilyKind) -> WidgetNode {
        familyLayouts?[targetFamily] ?? root
    }
}
