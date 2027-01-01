import XCTest

/// A widget whose view tree uses `glassEffect` comes out blank on the Home Screen and desktop, content
/// included. Nothing in-process shows it: `ImageRenderer` and previews do not archive the view as WidgetKit
/// does. So this guards the source that the widget extension draws; `scripts/verify-widget-render.sh` checks
/// the pixels of the real extension.
final class FichaWidgetGlassGuardTests: XCTestCase {
    func testNothingTheWidgetDrawsUsesGlassOrMaterials() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        var scanned = 0
        for folder in ["Sources/FichaCore", "Apps/FichaWidget"] {
            let directory = root.appendingPathComponent(folder)
            for name in try FileManager.default.contentsOfDirectory(atPath: directory.path)
            where name.hasSuffix(".swift") {
                let source = try String(contentsOf: directory.appendingPathComponent(name), encoding: .utf8)
                let code = source.split(separator: "\n")
                    .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
                    .joined(separator: "\n")
                for banned in [".glassEffect(", "GlassEffectContainer", "Material, in:", ".fill(.ultraThinMaterial"] {
                    XCTAssertFalse(code.contains(banned), "\(folder)/\(name) uses \(banned)")
                }
                scanned += 1
            }
        }
        XCTAssertGreaterThan(scanned, 10)
    }
}
