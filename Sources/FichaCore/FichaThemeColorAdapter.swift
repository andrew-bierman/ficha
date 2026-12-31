import Foundation
import SwiftUI

/// Fits a widget's hard-coded node colors to an applied theme. Presets are authored for their own background, so
/// keeping those colors verbatim under another theme can leave white text on a white widget.
/// Neutrals (whites, grays, slates) take the theme's foreground, the widget's own accent becomes the theme accent,
/// and other hues are kept unless they cannot be read on the new background.
enum FichaThemeColorAdapter {
    private struct RGBA {
        var r, g, b, a: Double

        init?(_ hex: String?) {
            guard let hex, let c = Color.hexComponents(hex) else { return nil }
            (r, g, b, a) = (c.red, c.green, c.blue, c.alpha)
        }

        init(r: Double, g: Double, b: Double, a: Double = 1) {
            (self.r, self.g, self.b, self.a) = (r, g, b, a)
        }

        var isNeutral: Bool { max(r, g, b) - min(r, g, b) < 0.2 }

        var luminance: Double {
            func linear(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
            return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        }

        func over(_ base: RGBA) -> RGBA {
            RGBA(r: r * a + base.r * (1 - a), g: g * a + base.g * (1 - a), b: b * a + base.b * (1 - a))
        }

        func mixed(with other: RGBA, _ t: Double) -> RGBA {
            RGBA(r: r + (other.r - r) * t, g: g + (other.g - g) * t, b: b + (other.b - b) * t, a: a)
        }

        func alpha(_ value: Double) -> RGBA { RGBA(r: r, g: g, b: b, a: value) }

        /// Worst contrast against any of `surfaces`; `nil` when the surface is unknown (glass or system).
        func contrast(on surfaces: [RGBA]) -> Double? {
            surfaces.map { surface in
                let lighter = max(over(surface).luminance, surface.luminance)
                let darker = min(over(surface).luminance, surface.luminance)
                return (lighter + 0.05) / (darker + 0.05)
            }.min()
        }

        var hex: String {
            func byte(_ v: Double) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
            let rgb = String(format: "#%02X%02X%02X", byte(r), byte(g), byte(b))
            return a >= 1 ? rgb : rgb + String(format: "%02X", byte(a))
        }

        func sameHue(as other: RGBA) -> Bool {
            abs(r - other.r) + abs(g - other.g) + abs(b - other.b) < 0.01
        }
    }

    private struct Context {
        let foreground: RGBA?
        let accent: RGBA?
        let originalAccent: RGBA?
        var surfaces: [RGBA]
        /// Inside a colored fill, where the original colors were chosen for that fill.
        var onTint = false
    }

    private static let minimumContrast = 3.0

    static func adapt(_ root: WidgetNode, theme: WidgetTheme, originalAccentHex: String) -> WidgetNode {
        let background = theme.background
        let surfaces: [RGBA] = switch background.type {
        case .solid: [RGBA(background.hex ?? "#0F172A")].compactMap { $0 }
        case .gradient: [RGBA(background.startHex ?? "#0F172A"), RGBA(background.endHex ?? "#1E293B")].compactMap { $0 }
        case .system, .liquidGlass: []
        }
        return adapt(root, Context(
            foreground: RGBA(theme.foregroundHex),
            accent: RGBA(theme.accentHex),
            originalAccent: RGBA(originalAccentHex),
            surfaces: surfaces
        ))
    }

    private static func adapt(_ node: WidgetNode, _ inherited: Context) -> WidgetNode {
        var node = node
        var context = inherited

        if var modifiers = node.modifiers {
            if let fill = RGBA(modifiers.background), modifiers.surface == nil {
                let adapted: RGBA
                if fill.isNeutral {
                    adapted = context.foreground.map { $0.alpha(min(fill.a, 0.1)) } ?? fill
                    context.onTint = false
                } else {
                    adapted = isAccent(fill, context) ? (context.accent?.alpha(fill.a) ?? fill) : fill
                    context.onTint = adapted.a > 0.5
                }
                modifiers.background = adapted.hex
                context.surfaces = context.surfaces.map { adapted.over($0) }
                if context.surfaces.isEmpty, adapted.a > 0.5 { context.surfaces = [adapted] }
            }
            if let color = RGBA(modifiers.foregroundHex) {
                let decoration = node.type == .shape || node.type == .divider
                modifiers.foregroundHex = foreground(color, decoration: decoration, context).hex
            }
            if var border = modifiers.border, let color = RGBA(border.hex) {
                if color.isNeutral {
                    border.hex = context.foreground.map { $0.alpha(min(color.a, 0.25)).hex } ?? border.hex
                } else if isAccent(color, context), let accent = context.accent {
                    border.hex = accent.alpha(color.a).hex
                }
                modifiers.border = border
            }
            node.modifiers = modifiers
        }

        if let children = node.children {
            // Text laid over a photo keeps the colors picked for the photo.
            if node.type == .zstack, children.contains(where: { $0.type == .image }) { return node }
            // A filled shape behind its siblings is what they are read against.
            if node.type == .zstack, let shape = children.first, shape.type == .shape,
               let fill = RGBA(shape.modifiers?.foregroundHex), !fill.isNeutral, fill.a > 0.5 {
                context.surfaces = [isAccent(fill, context) ? (context.accent ?? fill) : fill]
                context.onTint = true
            }
            node.children = children.map { adapt($0, context) }
        }
        return node
    }

    private static func isAccent(_ color: RGBA, _ context: Context) -> Bool {
        context.originalAccent.map(color.sameHue(as:)) ?? false
    }

    private static func foreground(_ color: RGBA, decoration: Bool, _ context: Context) -> RGBA {
        let readable = (color.contrast(on: context.surfaces) ?? minimumContrast) >= minimumContrast

        if context.onTint {
            if readable { return color }
            let candidates = [context.foreground, RGBA(r: 0, g: 0, b: 0), RGBA(r: 1, g: 1, b: 1)].compactMap { $0 }
            return candidates.max {
                ($0.contrast(on: context.surfaces) ?? 0) < ($1.contrast(on: context.surfaces) ?? 0)
            } ?? color
        }

        if color.isNeutral {
            guard let themeColor = context.foreground else { return color }
            if color.a < 1 { return themeColor.alpha(color.a) }
            // Whites and near-blacks are primary text; the grays between them are secondary.
            let primary = color.luminance > 0.6 || color.luminance < 0.05
            if primary { return themeColor }
            if decoration { return themeColor.alpha(0.2) }
            let secondary = themeColor.alpha(0.75)
            return (secondary.contrast(on: context.surfaces) ?? minimumContrast) >= minimumContrast
                ? secondary : themeColor
        }

        if isAccent(color, context), let accent = context.accent { return accent.alpha(color.a) }
        // Faint colored tracks and glows are meant to be low contrast.
        if readable || decoration || color.a < 0.5 { return color }

        let black = RGBA(r: 0, g: 0, b: 0)
        let white = RGBA(r: 1, g: 1, b: 1)
        let pole = (black.contrast(on: context.surfaces) ?? 0) > (white.contrast(on: context.surfaces) ?? 0)
            ? black : white
        for step in 1...8 {
            let candidate = color.mixed(with: pole, Double(step) / 10)
            if (candidate.contrast(on: context.surfaces) ?? minimumContrast) >= minimumContrast { return candidate }
        }
        return context.foreground ?? pole
    }
}
