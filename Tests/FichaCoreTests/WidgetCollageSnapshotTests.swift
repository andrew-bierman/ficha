import XCTest
import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif
@testable import FichaCore

final class WidgetCollageSnapshotTests: XCTestCase {
    func testScreenshotConfigParsing() {
        let disabled = FichaScreenshotConfig.parse(arguments: ["FichaApp"])
        XCTAssertFalse(disabled.isEnabled)
        XCTAssertNil(disabled.initialTab)

        let parsed = FichaScreenshotConfig.parse(arguments: [
            "FichaApp",
            "--ficha-screenshot-mode",
            "--ficha-tab", "builder",
            "--ficha-preset", "hourly-temperature-curve",
            "--ficha-select-node", "0.1",
            "--ficha-appearance", "dark"
        ])
        XCTAssertTrue(parsed.isEnabled)
        XCTAssertEqual(parsed.initialTab, .builder)
        XCTAssertEqual(parsed.presetQuery, "hourly-temperature-curve")
        XCTAssertEqual(parsed.selectedNodePath, [0, 1])
        XCTAssertEqual(parsed.appearance, .dark)
        XCTAssertEqual(parsed.referenceDate, FichaScreenshotConfig.fixedReferenceDate)

        let matched = parsed.matchingDocument(in: FichaPresets.all)
        XCTAssertEqual(matched?.name, FichaPresets.hourlyTemperatureCurve.name)
    }

    func testHeroCollageCatalogValidatesCleanly() {
        let validator = FichaValidator()
        XCTAssertGreaterThanOrEqual(FichaHeroCollageCatalog.allItems.count, 11)
        for item in FichaHeroCollageCatalog.allItems {
            let errors = validator.validate(item.document)
            XCTAssertTrue(errors.isEmpty, "Hero collage item \(item.id) failed validation: \(errors)")
            let data = FichaHeroCollageCatalog.sampleData(for: item.document)
            XCTAssertNotNil(data["state"], "Seeded interactive state should be merged for \(item.id)")
        }
    }

    @MainActor
    func testRenderHeroWidgetCollageWhenRequested() throws {
        guard let rawDir = ProcessInfo.processInfo.environment["FICHA_RENDER_COLLAGE_DIR"], !rawDir.isEmpty else {
            return
        }
        let outputDir = URL(fileURLWithPath: rawDir, isDirectory: true)
        try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

        try renderCollage(colorScheme: .dark, to: outputDir.appendingPathComponent("hero-widgets-dark.png"))
        try renderCollage(colorScheme: .light, to: outputDir.appendingPathComponent("hero-widgets-light.png"))
    }

    @MainActor
    private func renderCollage(colorScheme: ColorScheme, to url: URL) throws {
        let view = FichaHeroCollageView(colorScheme: colorScheme)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0
        guard let cgImage = renderer.cgImage else {
            XCTFail("ImageRenderer failed to produce CGImage for \(url.lastPathComponent)")
            return
        }
        let data = try pngData(from: cgImage)
        XCTAssertGreaterThan(data.count, 10_000, "Rendered PNG should not be empty")
        try data.write(to: url, options: .atomic)
    }

    private func pngData(from cgImage: CGImage) throws -> Data {
        #if canImport(AppKit)
        let bitmap = NSBitmapImageRep(cgImage: cgImage)
        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "WidgetCollageSnapshotTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
        }
        return data
        #elseif canImport(UIKit)
        let image = UIImage(cgImage: cgImage)
        guard let data = image.pngData() else {
            throw NSError(domain: "WidgetCollageSnapshotTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
        }
        return data
        #else
        throw NSError(domain: "WidgetCollageSnapshotTests", code: 2, userInfo: [NSLocalizedDescriptionKey: "Unsupported platform"])
        #endif
    }
}
