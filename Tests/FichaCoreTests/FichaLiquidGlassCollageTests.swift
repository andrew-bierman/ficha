import XCTest
import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif
@testable import FichaCore

final class FichaLiquidGlassCollageTests: XCTestCase {
    func testLiquidGlassShowcaseItemsValidateAuditAndSupportDeclaredFamilies() {
        let validator = FichaValidator()
        let items = FichaLiquidGlassCollageCatalog.allItems
        XCTAssertEqual(items.count, 13)

        let ids = items.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "Showcase item IDs must be unique")

        for item in items {
            XCTAssertEqual(
                item.document.resolvedBackground.type,
                .liquidGlass,
                "Showcase item \(item.id) should use .liquidGlass background"
            )
            XCTAssertTrue(
                FichaTimelinePlanner.supportsFamily(item.document, family: item.family),
                "Showcase item \(item.id) should natively support family \(item.family.rawValue)"
            )
            let errors = validator.validate(item.document)
            XCTAssertTrue(errors.isEmpty, "Showcase item \(item.id) failed validation: \(errors)")
        }

        let report = FichaLiquidGlassCollageCatalog.auditShowcase()
        XCTAssertEqual(report.errorCount, 0, "Liquid Glass showcase has sizing errors: \(report.findings)")
        XCTAssertEqual(report.warningCount, 0, "Liquid Glass showcase has sizing warnings: \(report.findings)")
        XCTAssertEqual(report.cleanDocuments, report.totalDocuments)
    }

    @MainActor
    func testImageRendererProducesLiquidGlassCollageAcrossDarkLightAndStandBy() throws {
        let variants: [(ColorScheme, FichaCollageBackdrop)] = [
            (.dark, .wallpaper),
            (.light, .wallpaper),
            (.dark, .standBy)
        ]

        for (scheme, backdrop) in variants {
            let view = FichaLiquidGlassCollageView(colorScheme: scheme, backdrop: backdrop)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 1.0
            let cgImage = try XCTUnwrap(
                renderer.cgImage,
                "ImageRenderer failed for Liquid Glass collage (\(scheme), \(backdrop.rawValue))"
            )
            XCTAssertGreaterThan(cgImage.width, 900, "Collage width should cover multi-column grid")
            XCTAssertGreaterThan(cgImage.height, 500, "Collage height should cover header + 3 widget rows")
        }
    }

    func testCatalogInsightsCoversAllCategoriesCadencesAndJSONRoundTrip() throws {
        let insights = FichaCatalogInsights.analyze(FichaPresets.catalog)
        XCTAssertEqual(insights.totalPresets, FichaPresets.catalog.count)
        XCTAssertEqual(insights.categoriesCovered, PresetCategory.allCases.count)
        XCTAssertEqual(insights.liquidGlassCategoriesCovered, PresetCategory.allCases.count)
        XCTAssertGreaterThanOrEqual(insights.multiFamilyPresetCount, 30)

        let cadenceTotal = insights.cadenceCounts.values.reduce(0, +)
        XCTAssertEqual(cadenceTotal, FichaPresets.catalog.count)
        XCTAssertGreaterThan(insights.cadenceCounts["minute"] ?? 0, 0, "Catalog should include minute-ticking clock widgets")
        XCTAssertGreaterThan(insights.cadenceCounts["progress"] ?? 0, 0, "Catalog should include progress-ring widgets")

        let json = try FichaCatalogInsights.jsonReport(FichaPresets.catalog)
        let data = try XCTUnwrap(json.data(using: .utf8))
        let decoded = try JSONDecoder().decode(FichaWidgetKitCatalogInsights.self, from: data)
        XCTAssertEqual(decoded, insights)
    }

    @MainActor
    func testExportLiquidGlassCollageWhenRequested() throws {
        guard let rawDir = ProcessInfo.processInfo.environment["FICHA_RENDER_GLASS_COLLAGE_DIR"], !rawDir.isEmpty else {
            return
        }
        let outputDir = URL(fileURLWithPath: rawDir, isDirectory: true)
        try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

        let targets: [(String, ColorScheme, FichaCollageBackdrop)] = [
            ("liquid-glass-dark.png", .dark, .wallpaper),
            ("liquid-glass-light.png", .light, .wallpaper),
            ("liquid-glass-standby.png", .dark, .standBy)
        ]

        for (filename, scheme, backdrop) in targets {
            let renderer = ImageRenderer(content: FichaLiquidGlassCollageView(colorScheme: scheme, backdrop: backdrop))
            renderer.scale = 2.0
            let cgImage = try XCTUnwrap(renderer.cgImage)
            let png = try pngData(from: cgImage)
            XCTAssertGreaterThan(png.count, 10_000)
            try png.write(to: outputDir.appendingPathComponent(filename), options: .atomic)
        }
    }

    private func pngData(from cgImage: CGImage) throws -> Data {
        #if canImport(AppKit)
        let bitmap = NSBitmapImageRep(cgImage: cgImage)
        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "FichaLiquidGlassCollageTests", code: 1)
        }
        return data
        #elseif canImport(UIKit)
        let image = UIImage(cgImage: cgImage)
        guard let data = image.pngData() else {
            throw NSError(domain: "FichaLiquidGlassCollageTests", code: 1)
        }
        return data
        #else
        throw NSError(domain: "FichaLiquidGlassCollageTests", code: 2)
        #endif
    }
}
