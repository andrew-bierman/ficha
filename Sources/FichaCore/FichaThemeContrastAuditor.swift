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
    /// Precomputed WCAG 2.1 sRGB linearization lookup table for 8-bit channel values `0...255`.
    private static let sRGBLinearLUT: [Double] = (0...255).map { byte in
        let channel = Double(byte) / 255.0
        return channel <= 0.04045 ? (channel / 12.92) : pow((channel + 0.055) / 1.055, 2.4)
    }

    /// Computes WCAG 2.1 relative luminance in `[0, 1]` for a valid hex color string.
    public static func relativeLuminance(of hex: String) -> Double? {
        guard let components = Color.hexComponents(hex) else { return nil }
        let rIndex = min(255, max(0, Int((components.red * 255.0).rounded())))
        let gIndex = min(255, max(0, Int((components.green * 255.0).rounded())))
        let bIndex = min(255, max(0, Int((components.blue * 255.0).rounded())))
        return 0.2126 * sRGBLinearLUT[rIndex]
            + 0.7152 * sRGBLinearLUT[gIndex]
            + 0.0722 * sRGBLinearLUT[bIndex]
    }

    private static func contrastRatio(luminance lhs: Double, and rhs: Double) -> Double {
        let lighter = max(lhs, rhs)
        let darker = min(lhs, rhs)
        return (lighter + 0.05) / (darker + 0.05)
    }

    /// Computes WCAG 2.1 contrast ratio in `[1, 21]` between two hex colors.
    public static func contrastRatio(between lhsHex: String, and rhsHex: String) -> Double? {
        guard let l1 = relativeLuminance(of: lhsHex),
              let l2 = relativeLuminance(of: rhsHex) else {
            return nil
        }
        return contrastRatio(luminance: l1, and: l2)
    }

    /// Maps a numeric contrast ratio onto a `FichaContrastGrade`.
    public static func grade(for ratio: Double?) -> FichaContrastGrade {
        guard let ratio, ratio.isFinite else { return .low }
        if ratio >= 7.0 { return .aaa }
        if ratio >= 4.5 { return .aa }
        if ratio >= 3.0 { return .aaLarge }
        return .low
    }

    /// Audits one `WidgetTheme` against its solid or gradient background endpoints without intermediate arrays.
    public static func audit(_ theme: WidgetTheme) -> FichaThemeContrastResult {
        let bgLum1: Double?
        let bgLum2: Double?
        switch theme.background.type {
        case .solid:
            bgLum1 = relativeLuminance(of: theme.background.hex ?? "#111827")
            bgLum2 = nil
        case .gradient:
            bgLum1 = theme.background.startHex.flatMap(relativeLuminance(of:))
            bgLum2 = theme.background.endHex.flatMap(relativeLuminance(of:))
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

        func minRatio(for colorLum: Double?) -> Double? {
            guard let colorLum else { return nil }
            var best: Double?
            if let bgLum1 {
                best = contrastRatio(luminance: colorLum, and: bgLum1)
            }
            if let bgLum2 {
                let ratio = contrastRatio(luminance: colorLum, and: bgLum2)
                best = best.map { min($0, ratio) } ?? ratio
            }
            return best
        }

        let fgLum = theme.foregroundHex.flatMap(relativeLuminance(of:))
        let accentLum = relativeLuminance(of: theme.accentHex)
        let minFG = minRatio(for: fgLum)
        let minAccent = minRatio(for: accentLum)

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
        var results: [FichaThemeContrastResult] = []
        results.reserveCapacity(themes.count)
        var dynamicCount = 0
        var aaStaticCount = 0
        var aaaStaticCount = 0

        for theme in themes {
            let result = audit(theme)
            results.append(result)
            switch result.foregroundGrade {
            case .dynamic:
                dynamicCount += 1
            case .aaa:
                aaaStaticCount += 1
                aaStaticCount += 1
            case .aa:
                aaStaticCount += 1
            case .aaLarge, .low:
                break
            }
        }

        return FichaThemeContrastReport(
            totalThemes: results.count,
            dynamicThemes: dynamicCount,
            aaCompliantStaticThemes: aaStaticCount,
            aaaCompliantStaticThemes: aaaStaticCount,
            results: results
        )
    }
}
