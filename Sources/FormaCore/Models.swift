import Foundation
import SwiftUI

/// Supported widget families matching WidgetKit's small, medium, and large sizes.
public enum WidgetFamilyKind: String, Codable, CaseIterable, Sendable, Hashable, Identifiable {
    case small
    case medium
    case large

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .small: "Small"
        case .medium: "Medium"
        case .large: "Large"
        }
    }

    /// Standard preview dimensions (points) used in the in-app gallery and editor.
    public var previewSize: CGSize {
        switch self {
        case .small: CGSize(width: 170, height: 170)
        case .medium: CGSize(width: 364, height: 170)
        case .large: CGSize(width: 364, height: 364)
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

    public static let system = WidgetBackground(type: .system, hex: nil)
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

/// Supported declarative node primitives.
public enum WidgetNodeType: String, Codable, CaseIterable, Sendable, Hashable {
    case vstack
    case hstack
    case zstack
    case spacer
    case divider
    case text
    case symbol
    case gauge
    case badge
    case sparkline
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

/// Native SwiftUI modifiers applicable to any `WidgetNode`.
public struct WidgetNodeModifiers: Codable, Sendable, Hashable {
    public var padding: Double?
    public var background: String?
    public var foregroundHex: String?
    public var cornerRadius: Double?
    public var frame: WidgetFrame?
    public var font: WidgetFont?
    public var weight: WidgetFontWeight?
    public var design: WidgetFontDesign?
    public var lineLimit: Int?
    public var opacity: Double?
    public var border: WidgetBorder?

    public init(
        padding: Double? = nil,
        background: String? = nil,
        foregroundHex: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        font: WidgetFont? = nil,
        weight: WidgetFontWeight? = nil,
        design: WidgetFontDesign? = nil,
        lineLimit: Int? = nil,
        opacity: Double? = nil,
        border: WidgetBorder? = nil
    ) {
        self.padding = padding
        self.background = background
        self.foregroundHex = foregroundHex
        self.cornerRadius = cornerRadius
        self.frame = frame
        self.font = font
        self.weight = weight
        self.design = design
        self.lineLimit = lineLimit
        self.opacity = opacity
        self.border = border
    }
}

/// Recursive declarative node representing a SwiftUI view in a Glint widget.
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
    public var values: [Double]?
    public var valuesKey: String?

    // Modifiers
    public var modifiers: WidgetNodeModifiers?

    enum CodingKeys: String, CodingKey {
        case id, type, children, spacing, alignment
        case text, systemName, label, value, valueTemplate, minValue, maxValue, values, valuesKey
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
        values: [Double]? = nil,
        valuesKey: String? = nil,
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
        self.values = values
        self.valuesKey = valuesKey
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
        self.values = try container.decodeIfPresent([Double].self, forKey: .values)
        self.valuesKey = try container.decodeIfPresent(String.self, forKey: .valuesKey)
        self.modifiers = try container.decodeIfPresent(WidgetNodeModifiers.self, forKey: .modifiers)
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
    public var dataSource: WidgetDataSource?
    public var root: WidgetNode
    public var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, name, family, refreshMinutes, accentHex, background, dataSource, root, updatedAt
    }

    public init(
        id: UUID = UUID(),
        name: String,
        family: WidgetFamilyKind = .small,
        refreshMinutes: Int = 30,
        accentHex: String = "#38BDF8",
        background: WidgetBackground = .solid("#0F172A"),
        dataSource: WidgetDataSource? = nil,
        root: WidgetNode,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.family = family
        self.refreshMinutes = refreshMinutes
        self.accentHex = accentHex
        self.background = background
        self.dataSource = dataSource
        self.root = root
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
        self.dataSource = try container.decodeIfPresent(WidgetDataSource.self, forKey: .dataSource)
        self.root = try container.decode(WidgetNode.self, forKey: .root)
        self.updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }
}
