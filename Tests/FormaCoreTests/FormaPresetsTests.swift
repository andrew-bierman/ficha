import XCTest
@testable import FormaCore

final class FormaPresetsTests: XCTestCase {
    func testAllFivePresetsValidateAndRoundTripJSON() throws {
        XCTAssertEqual(FormaPresets.all.count, 5)
        let validator = FormaValidator()
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        for preset in FormaPresets.all {
            let errors = validator.validate(preset)
            XCTAssertTrue(errors.isEmpty, "Preset \(preset.name) had errors: \(errors)")

            let data = try encoder.encode(preset)
            let json = String(decoding: data, as: UTF8.self)
            let result = validator.validateJSON(json)
            switch result {
            case .success(let decoded):
                XCTAssertEqual(decoded.name, preset.name)
                XCTAssertEqual(decoded.family, preset.family)
            case .failure(let failure):
                XCTFail("Preset \(preset.name) failed JSON round-trip: \(failure.errors)")
            }
        }
    }
}
