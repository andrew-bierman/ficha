import Foundation
import SwiftUI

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
