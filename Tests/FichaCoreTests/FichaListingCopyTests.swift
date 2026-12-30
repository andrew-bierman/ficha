import XCTest
@testable import FichaCore

/// The App Store listing and README state the catalog size; keep them in step with the catalog.
final class FichaListingCopyTests: XCTestCase {
    private let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private func text(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testStoreListingStatesTheCatalogSize() throws {
        let data = Data(try text(".github/asc-submit.json").utf8)
        let config = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let metadata = try XCTUnwrap(config["metadata"] as? [String: Any])
        let count = "\(FichaPresets.all.count) ready-to-use presets"

        let promotional = try XCTUnwrap(metadata["promotional_text"] as? String)
        let description = try XCTUnwrap(metadata["description"] as? String)
        XCTAssertTrue(promotional.contains(count), promotional)
        XCTAssertLessThanOrEqual(promotional.count, 170, "App Store promotional text limit")
        XCTAssertTrue(description.contains("\(count) across \(PresetCategory.allCases.count) categories"), description)
    }

    func testReadmeStatesTheCatalogSize() throws {
        let readme = try text("README.md")
        XCTAssertTrue(readme.contains("\(FichaPresets.all.count) built-in presets"))
        XCTAssertTrue(readme.contains("\(FichaPresets.all.count) Built-in Presets"))
    }
}
