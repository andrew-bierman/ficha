import XCTest
@testable import FichaCore

final class FichaThemeContrastAuditorTests: XCTestCase {
    func testRelativeLuminanceAndContrastRatioAccuracy() throws {
        let whiteLum = try XCTUnwrap(FichaThemeContrastAuditor.relativeLuminance(of: "#FFFFFF"))
        let blackLum = try XCTUnwrap(FichaThemeContrastAuditor.relativeLuminance(of: "#000000"))
        XCTAssertEqual(whiteLum, 1.0, accuracy: 0.001)
        XCTAssertEqual(blackLum, 0.0, accuracy: 0.001)

        let maxContrast = try XCTUnwrap(FichaThemeContrastAuditor.contrastRatio(between: "#FFFFFF", and: "#000000"))
        XCTAssertEqual(maxContrast, 21.0, accuracy: 0.01)
        XCTAssertEqual(FichaThemeContrastAuditor.grade(for: maxContrast), .aaa)

        let sameContrast = try XCTUnwrap(FichaThemeContrastAuditor.contrastRatio(between: "#1E293B", and: "#1E293B"))
        XCTAssertEqual(sameContrast, 1.0, accuracy: 0.001)
        XCTAssertEqual(FichaThemeContrastAuditor.grade(for: sameContrast), .low)

        XCTAssertNil(FichaThemeContrastAuditor.contrastRatio(between: "invalid", and: "#FFFFFF"))
    }

    func testNewStudioThemesMeetAAAContrastAndLiquidGlassGradesDynamic() throws {
        let highContrastThemes = [
            FichaThemes.standByCrimson,
            FichaThemes.solarizedDusk,
            FichaThemes.botanicalSage,
            FichaThemes.monolithCarbon
        ]

        for theme in highContrastThemes {
            let result = FichaThemeContrastAuditor.audit(theme)
            let fgRatio = try XCTUnwrap(result.minimumForegroundContrast)
            let accRatio = try XCTUnwrap(result.minimumAccentContrast)
            XCTAssertGreaterThanOrEqual(fgRatio, 7.0, "\(theme.name) foreground should meet WCAG AAA (>= 7:1), got \(fgRatio)")
            XCTAssertGreaterThanOrEqual(accRatio, 4.5, "\(theme.name) accent should meet WCAG AA (>= 4.5:1), got \(accRatio)")
            XCTAssertEqual(result.foregroundGrade, .aaa)
            XCTAssertTrue(result.meetsAAForeground)
        }

        for glassTheme in [
            FichaThemes.emeraldGlass,
            FichaThemes.cobaltGlass,
            FichaThemes.violetPrismGlass,
            FichaThemes.frostedAlabasterGlass
        ] {
            let result = FichaThemeContrastAuditor.audit(glassTheme)
            XCTAssertEqual(result.foregroundGrade, .dynamic)
            XCTAssertEqual(result.accentGrade, .dynamic)
            XCTAssertNil(result.minimumForegroundContrast)
            XCTAssertTrue(result.meetsAAForeground)
        }
    }

    func testAuditAllProducesSerializableReportAcrossTwentyFourThemes() throws {
        let report = FichaThemeContrastAuditor.auditAll(FichaThemes.all)
        XCTAssertEqual(report.totalThemes, 24)
        XCTAssertEqual(report.dynamicThemes, 9)
        XCTAssertGreaterThanOrEqual(report.aaCompliantStaticThemes, 14)
        XCTAssertGreaterThanOrEqual(report.aaaCompliantStaticThemes, 10)
        XCTAssertEqual(report.results.count, 24)

        let data = try JSONEncoder().encode(report)
        let decoded = try JSONDecoder().decode(FichaThemeContrastReport.self, from: data)
        XCTAssertEqual(decoded, report)
    }
}
