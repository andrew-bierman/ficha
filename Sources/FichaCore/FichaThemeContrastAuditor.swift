import Foundation
import SwiftUI

/// WCAG 2.1 contrast classification for a `WidgetTheme` color pairing.
public enum FichaContrastGrade: String, Codable, CaseIterable, Sendable, Hashable {
    /// Contrast ratio >= 7.0:1 (WCAG AAA normal text).
    case aaa
    /// Contrast ratio >= 4.5:1 (WCAG AA normal text).
    case aa
    /// Contrast ratio >= 3.0:1 (WCAG AA large text / graphical objects).
    case aaLarge
    /// Contrast ratio < 3.0:1.
    case low
    /// Dynamic backdrop (`.liquidGlass` or `.system`) whose effective luminance depends on wallpaper/appearance.
    case dynamic
}

/// Contrast and readability audit result for one `WidgetTheme`.
public struct FichaThemeContrastResult: Codable, Equatable, Sendable {
    public let themeID: UUID
    public let themeName: String
    public let minimumForegroundContrast: Double?
    public let minimumAccentContrast: Double?
    public let foregroundGrade: FichaContrastGrade
    public let accentGrade: FichaContrastGrade

    /// `true` when foreground contrast meets WCAG AA (>= 4.5:1) or uses an adaptive dynamic surface.
    public var meetsAAForeground: Bool {
        switch foregroundGrade {
        case .aaa, .aa, .dynamic: true
        case .aaLarge, .low: false
        }
    }

    public init(
        themeID: UUID,
        themeName: String,
        minimumForegroundContrast: Double?,
        minimumAccentContrast: Double?,
        foregroundGrade: FichaContrastGrade,
        accentGrade: FichaContrastGrade
    ) {
        self.themeID = themeID
        self.themeName = themeName
        self.minimumForegroundContrast = minimumForegroundContrast
        self.minimumAccentContrast = minimumAccentContrast
        self.foregroundGrade = foregroundGrade
        self.accentGrade = accentGrade
    }
}

/// Aggregated WCAG 2.1 contrast audit summary across a theme library.
public struct FichaThemeContrastReport: Codable, Equatable, Sendable {
    public let totalThemes: Int
    public let dynamicThemes: Int
    public let aaCompliantStaticThemes: Int
    public let aaaCompliantStaticThemes: Int
    public let results: [FichaThemeContrastResult]

    public init(
        totalThemes: Int,
        dynamicThemes: Int,
        aaCompliantStaticThemes: Int,
        aaaCompliantStaticThemes: Int,
        results: [FichaThemeContrastResult]
    ) {
        self.totalThemes = totalThemes
        self.dynamicThemes = dynamicThemes
        self.aaCompliantStaticThemes = aaCompliantStaticThemes
        self.aaaCompliantStaticThemes = aaaCompliantStaticThemes
        self.results = results
    }
}

/// Evaluates WCAG 2.1 relative luminance and contrast ratios for `WidgetTheme` definitions.
public enum FichaThemeContrastAuditor {
    /// Computes WCAG 2.1 relative luminance in `[0, 1]` for a valid hex color string.
    public static func relativeLuminance(of hex: String) -> Double? {
        guard let components = Color.hexComponents(hex) else { return nil }
        func linearize(_ channel: Double) -> Double {
            channel <= 0.04045 ? (channel / 12.92) : pow((channel + 0.055) / 1.055, 2.4)
        }
        let r = linearize(components.red)
        let g = linearize(components.green)
        let b = linearize(components.blue)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    /// Computes WCAG 2.1 contrast ratio in `[1, 21]` between two hex colors.
    public static func contrastRatio(between lhsHex: String, and rhsHex: String) -> Double? {
        guard let l1 = relativeLuminance(of: lhsHex),
              let l2 = relativeLuminance(of: rhsHex) else {
            return nil
        }
        let lighter = max(l1, l2)
        let darker = min(l1, l2)
        return (lighter + 0.05) / (darker + 0.05)
    }

    /// Maps a numeric contrast ratio onto a `FichaContrastGrade`.
    public static func grade(for ratio: Double?) -> FichaContrastGrade {
        guard let ratio, ratio.isFinite else { return .low }
        if ratio >= 7.0 { return .aaa }
        if ratio >= 4.5 { return .aa }
        if ratio >= 3.0 { return .aaLarge }
        return .low
    }

    /// Audits one `WidgetTheme` against its solid or gradient background endpoints.
    public static func audit(_ theme: WidgetTheme) -> FichaThemeContrastResult {
        let backgroundHexes: [String]
        switch theme.background.type {
        case .solid:
            backgroundHexes = [theme.background.hex ?? "#111827"]
        case .gradient:
            backgroundHexes = [theme.background.startHex, theme.background.endHex].compactMap { $0 }
        case .system, .liquidGlass:
            return FichaThemeContrastResult(
                themeID: theme.id,
                themeName: theme.name,
                minimumForegroundContrast: nil,
                minimumAccentContrast: nil,
                foregroundGrade: .dynamic,
                accentGrade: .dynamic
            )
        }

        let foregroundRatios: [Double]
        if let fg = theme.foregroundHex {
            foregroundRatios = backgroundHexes.compactMap { contrastRatio(between: fg, and: $0) }
        } else {
            foregroundRatios = []
        }

        let accentRatios = backgroundHexes.compactMap { contrastRatio(between: theme.accentHex, and: $0) }

        let minFG = foregroundRatios.min()
        let minAccent = accentRatios.min()

        return FichaThemeContrastResult(
            themeID: theme.id,
            themeName: theme.name,
            minimumForegroundContrast: minFG,
            minimumAccentContrast: minAccent,
            foregroundGrade: theme.foregroundHex == nil ? .dynamic : grade(for: minFG),
            accentGrade: grade(for: minAccent)
        )
    }

    /// Audits a full list of `WidgetTheme` definitions and returns an aggregated `FichaThemeContrastReport`.
    public static func auditAll(_ themes: [WidgetTheme] = FichaThemes.all) -> FichaThemeContrastReport {
        let results = themes.map(audit)
        let dynamicCount = results.filter { $0.foregroundGrade == .dynamic }.count
        let aaStaticCount = results.filter { $0.foregroundGrade == .aa || $0.foregroundGrade == .aaa }.count
        let aaaStaticCount = results.filter { $0.foregroundGrade == .aaa }.count
        return FichaThemeContrastReport(
            totalThemes: results.count,
            dynamicThemes: dynamicCount,
            aaCompliantStaticThemes: aaStaticCount,
            aaaCompliantStaticThemes: aaaStaticCount,
            results: results
        )
    }
}
