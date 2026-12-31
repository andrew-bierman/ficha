import Foundation
import Observation

/// Curated premade themes shipped with `FichaCore`.
public enum FichaThemes {
    public static let midnightSlate = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000001")!,
        name: "Midnight Slate",
        background: .solid("#0F172A"),
        accentHex: "#38BDF8",
        foregroundHex: "#F8FAFC",
        fontDesign: .default,
        fontWeight: .medium,
        cornerRadius: 16
    )

    public static let liquidGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000002")!,
        name: "Liquid Glass",
        background: .liquidGlass,
        accentHex: "#38BDF8",
        foregroundHex: "#FFFFFF",
        fontDesign: .rounded,
        fontWeight: .medium,
        cornerRadius: 20
    )

    public static let sunsetCoral = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000003")!,
        name: "Sunset Coral",
        background: .gradient("#BE123C", "#B45309", direction: .topLeadingToBottomTrailing),
        accentHex: "#FEF08A",
        foregroundHex: "#FFFBEB",
        fontDesign: .rounded,
        fontWeight: .semibold,
        cornerRadius: 18
    )

    public static let forestMoss = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000004")!,
        name: "Forest Moss",
        background: .gradient("#064E3B", "#0F766E", direction: .topToBottom),
        accentHex: "#34D399",
        foregroundHex: "#ECFDF5",
        fontDesign: .default,
        fontWeight: .regular,
        cornerRadius: 16
    )

    public static let paperLight = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000005")!,
        name: "Paper Light",
        background: .solid("#F8FAFC"),
        accentHex: "#2563EB",
        foregroundHex: "#0F172A",
        fontDesign: .serif,
        fontWeight: .regular,
        cornerRadius: 14,
        border: WidgetBorder(hex: "#CBD5E1", width: 1, cornerRadius: 14)
    )

    public static let terminalMono = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000006")!,
        name: "Terminal Mono",
        background: .solid("#09090B"),
        accentHex: "#22C55E",
        foregroundHex: "#4ADE80",
        fontDesign: .monospaced,
        fontWeight: .medium,
        cornerRadius: 10,
        border: WidgetBorder(hex: "#22C55E", width: 1, cornerRadius: 10),
        spacing: 6
    )

    public static let lavenderDusk = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000007")!,
        name: "Lavender Dusk",
        background: .gradient("#312E81", "#6D28D9", direction: .topLeadingToBottomTrailing),
        accentHex: "#C4B5FD",
        foregroundHex: "#F5F3FF",
        fontDesign: .rounded,
        fontWeight: .medium,
        cornerRadius: 18
    )

    public static let warmSand = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000008")!,
        name: "Warm Sand",
        background: .solid("#FEF3C7"),
        accentHex: "#D97706",
        foregroundHex: "#451A03",
        fontDesign: .rounded,
        fontWeight: .medium,
        cornerRadius: 16
    )

    public static let crimsonPulse = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000009")!,
        name: "Crimson Pulse",
        background: .gradient("#450A0A", "#991B1B", direction: .topToBottom),
        accentHex: "#FCA5A5",
        foregroundHex: "#FEF2F2",
        fontDesign: .default,
        fontWeight: .semibold,
        cornerRadius: 16
    )

    public static let nordicIce = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000010")!,
        name: "Nordic Ice",
        background: .gradient("#E0F2FE", "#BAE6FD", direction: .topLeadingToBottomTrailing),
        accentHex: "#0284C7",
        foregroundHex: "#0C4A6E",
        fontDesign: .default,
        fontWeight: .medium,
        cornerRadius: 18
    )

    public static let auroraGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000011")!,
        name: "Aurora Glass",
        background: .liquidGlass,
        accentHex: "#2DD4BF",
        foregroundHex: "#F0FDFA",
        fontDesign: .rounded,
        fontWeight: .semibold,
        cornerRadius: 22
    )

    public static let amberGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000012")!,
        name: "Amber Glass",
        background: .liquidGlass,
        accentHex: "#F59E0B",
        foregroundHex: "#FFFBEB",
        fontDesign: .rounded,
        fontWeight: .semibold,
        cornerRadius: 22
    )

    public static let roseQuartzGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000013")!,
        name: "Rose Quartz Glass",
        background: .liquidGlass,
        accentHex: "#FB7185",
        foregroundHex: "#FFF1F2",
        fontDesign: .rounded,
        fontWeight: .medium,
        cornerRadius: 22
    )

    public static let obsidianMonoGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000014")!,
        name: "Obsidian Mono Glass",
        background: .liquidGlass,
        accentHex: "#E2E8F0",
        foregroundHex: "#F8FAFC",
        fontDesign: .monospaced,
        fontWeight: .medium,
        cornerRadius: 18
    )

    public static let swissEditorial = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000015")!,
        name: "Swiss Editorial",
        background: .solid("#FAFAFA"),
        accentHex: "#DC2626",
        foregroundHex: "#09090B",
        fontDesign: .serif,
        fontWeight: .semibold,
        cornerRadius: 16,
        border: WidgetBorder(hex: "#E4E4E7", width: 1, cornerRadius: 16)
    )

    public static let clinicalCalm = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000016")!,
        name: "Clinical Calm",
        background: .solid("#F4F6F8"),
        accentHex: "#059669",
        foregroundHex: "#0F172A",
        fontDesign: .rounded,
        fontWeight: .medium,
        cornerRadius: 20,
        border: WidgetBorder(hex: "#E2E8F0", width: 1, cornerRadius: 20)
    )

    public static let emeraldGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000017")!,
        name: "Emerald Glass",
        background: .liquidGlass,
        accentHex: "#34D399",
        foregroundHex: "#ECFDF5",
        fontDesign: .rounded,
        fontWeight: .semibold,
        cornerRadius: 22
    )

    public static let cobaltGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000018")!,
        name: "Cobalt Glass",
        background: .liquidGlass,
        accentHex: "#60A5FA",
        foregroundHex: "#EFF6FF",
        fontDesign: .rounded,
        fontWeight: .semibold,
        cornerRadius: 22
    )

    public static let violetPrismGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000019")!,
        name: "Violet Prism Glass",
        background: .liquidGlass,
        accentHex: "#C084FC",
        foregroundHex: "#FAF5FF",
        fontDesign: .rounded,
        fontWeight: .semibold,
        cornerRadius: 22
    )

    public static let frostedAlabasterGlass = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000020")!,
        name: "Frosted Alabaster Glass",
        background: .liquidGlass,
        accentHex: "#0284C7",
        foregroundHex: "#0F172A",
        fontDesign: .serif,
        fontWeight: .medium,
        cornerRadius: 22
    )

    public static let standByCrimson = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000021")!,
        name: "StandBy Crimson",
        background: .gradient("#050507", "#1C0609", direction: .topToBottom),
        accentHex: "#EF4444",
        foregroundHex: "#FCA5A5",
        fontDesign: .rounded,
        fontWeight: .bold,
        cornerRadius: 22
    )

    public static let solarizedDusk = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000022")!,
        name: "Solarized Dusk",
        background: .gradient("#073642", "#002B36", direction: .topLeadingToBottomTrailing),
        accentHex: "#2DD4BF",
        foregroundHex: "#FDF6E3",
        fontDesign: .monospaced,
        fontWeight: .medium,
        cornerRadius: 16
    )

    public static let botanicalSage = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000023")!,
        name: "Botanical Sage",
        background: .gradient("#ECFDF5", "#D1FAE5", direction: .topLeadingToBottomTrailing),
        accentHex: "#047857",
        foregroundHex: "#064E3B",
        fontDesign: .serif,
        fontWeight: .medium,
        cornerRadius: 18,
        border: WidgetBorder(hex: "#A7F3D0", width: 1, cornerRadius: 18)
    )

    public static let monolithCarbon = WidgetTheme(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000024")!,
        name: "Monolith Carbon",
        background: .gradient("#09090B", "#18181B", direction: .topToBottom),
        accentHex: "#A1A1AA",
        foregroundHex: "#FAFAFA",
        fontDesign: .default,
        fontWeight: .semibold,
        cornerRadius: 18,
        border: WidgetBorder(hex: "#27272A", width: 1, cornerRadius: 18)
    )

    public static let all: [WidgetTheme] = [
        midnightSlate,
        liquidGlass,
        sunsetCoral,
        forestMoss,
        paperLight,
        terminalMono,
        lavenderDusk,
        warmSand,
        crimsonPulse,
        nordicIce,
        auroraGlass,
        amberGlass,
        roseQuartzGlass,
        obsidianMonoGlass,
        swissEditorial,
        clinicalCalm,
        emeraldGlass,
        cobaltGlass,
        violetPrismGlass,
        frostedAlabasterGlass,
        standByCrimson,
        solarizedDusk,
        botanicalSage,
        monolithCarbon
    ]
}

/// Applies a `WidgetTheme` to a `WidgetDocument` or `WidgetNode` tree in a single pass.
/// Theme values act as defaults; explicit node properties win, except colors that the theme's background
/// would make unreadable (see `FichaThemeColorAdapter`).
public enum WidgetThemeResolver {
    public static func resolve(_ document: WidgetDocument) -> WidgetDocument {
        guard let theme = document.theme else { return document }
        var resolved = document
        resolved.background = theme.background
        resolved.accentHex = theme.accentHex
        resolved.root = resolve(document.root, theme: theme, originalAccentHex: document.accentHex)
        if let layouts = document.familyLayouts {
            resolved.familyLayouts = layouts.mapValues {
                resolve($0, theme: theme, originalAccentHex: document.accentHex)
            }
        }
        return resolved
    }

    /// Resolves a whole layout tree: theme defaults first, then the widget's own colors fitted to the theme.
    public static func resolve(_ root: WidgetNode, theme: WidgetTheme, originalAccentHex: String) -> WidgetNode {
        let defaulted = resolve(root, theme: theme, isRoot: true)
        return FichaThemeColorAdapter.adapt(defaulted, theme: theme, originalAccentHex: originalAccentHex)
    }

    public static func resolve(_ node: WidgetNode, theme: WidgetTheme, isRoot: Bool = false) -> WidgetNode {
        var copy = node

        if isContainerType(copy.type), copy.spacing == nil, let themeSpacing = theme.spacing {
            copy.spacing = themeSpacing
        }

        var modifiers = copy.modifiers ?? WidgetNodeModifiers()
        var touchedModifiers = false

        if isRoot, modifiers.foregroundHex == nil, let fg = theme.foregroundHex {
            modifiers.foregroundHex = fg
            touchedModifiers = true
        }

        if isTextBearingType(copy.type) {
            if modifiers.design == nil, let design = theme.fontDesign {
                modifiers.design = design
                touchedModifiers = true
            }
            if modifiers.weight == nil, let weight = theme.fontWeight {
                modifiers.weight = weight
                touchedModifiers = true
            }
        }

        if isRoot || modifiers.background != nil || modifiers.surface != nil || modifiers.border != nil {
            if modifiers.cornerRadius == nil, let radius = theme.cornerRadius {
                modifiers.cornerRadius = radius
                touchedModifiers = true
            }
        }

        if isRoot, modifiers.border == nil, let border = theme.border {
            modifiers.border = border
            touchedModifiers = true
        }

        if touchedModifiers {
            copy.modifiers = modifiers
        }

        if let children = copy.children {
            copy.children = children.map { resolve($0, theme: theme, isRoot: false) }
        }

        return copy
    }

    private static func isContainerType(_ type: WidgetNodeType) -> Bool {
        switch type {
        case .vstack, .hstack, .grid:
            return true
        default:
            return false
        }
    }

    private static func isTextBearingType(_ type: WidgetNodeType) -> Bool {
        switch type {
        case .text, .liveDate, .badge, .button, .toggle:
            return true
        default:
            return false
        }
    }
}

/// Persists user-created `WidgetTheme`s alongside `FichaStore` documents in the shared App Group container.
@MainActor
@Observable
public final class FichaThemeStore {
    nonisolated static let storageKey = "ficha.widget.themes.v1"

    private static let decoder = JSONDecoder()
    private static let encoder = JSONEncoder()
    private static let prettyEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    public private(set) var customThemes: [WidgetTheme] = []
    private let defaults: UserDefaults

    public init(defaults: UserDefaults? = nil) {
        if let defaults {
            self.defaults = defaults
        } else if let groupDefaults = UserDefaults(suiteName: FichaStore.appGroupID) {
            self.defaults = groupDefaults
        } else {
            self.defaults = .standard
        }
        self.customThemes = loadThemes()
    }

    public var allThemes: [WidgetTheme] {
        FichaThemes.all + customThemes
    }

    @discardableResult
    public func loadThemes() -> [WidgetTheme] {
        guard let data = defaults.data(forKey: Self.storageKey) else {
            return []
        }
        guard let decoded = try? Self.decoder.decode([WidgetTheme].self, from: data) else {
            return []
        }
        self.customThemes = decoded
        return decoded
    }

    @discardableResult
    public func saveThemes(_ themes: [WidgetTheme]) -> Bool {
        guard let data = try? Self.encoder.encode(themes) else { return false }
        self.customThemes = themes
        defaults.set(data, forKey: Self.storageKey)
        return true
    }

    public func upsert(_ theme: WidgetTheme) {
        var updated = customThemes
        if let index = updated.firstIndex(where: { $0.id == theme.id }) {
            updated[index] = theme
        } else {
            updated.insert(theme, at: 0)
        }
        saveThemes(updated)
    }

    public func delete(id: UUID) {
        let updated = customThemes.filter { $0.id != id }
        saveThemes(updated)
    }

    public func exportJSON(_ theme: WidgetTheme) throws -> String {
        let data = try Self.prettyEncoder.encode(theme)
        return String(decoding: data, as: UTF8.self)
    }

    public func importJSON(_ json: String) throws -> WidgetTheme {
        guard let data = json.data(using: .utf8) else {
            throw FichaValidationError.invalidJSON("Unable to encode string as UTF-8.")
        }
        let theme = try Self.decoder.decode(WidgetTheme.self, from: data)
        let errors = FichaValidator().validateTheme(theme)
        if let firstError = errors.first {
            throw firstError
        }
        upsert(theme)
        return theme
    }
}
