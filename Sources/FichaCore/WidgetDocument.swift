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
