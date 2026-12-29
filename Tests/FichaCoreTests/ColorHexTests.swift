import SwiftUI
import XCTest
@testable import FichaCore

final class ColorHexTests: XCTestCase {
    func testHexComponentsParsesShortAndLongFormats() throws {
        let short = try XCTUnwrap(Color.hexComponents("#F80"))
        XCTAssertEqual(short.red, 1.0, accuracy: 0.001)
        XCTAssertEqual(short.green, 8.0 / 15.0, accuracy: 0.001)
        XCTAssertEqual(short.blue, 0.0, accuracy: 0.001)
        XCTAssertEqual(short.alpha, 1.0, accuracy: 0.001)

        let six = try XCTUnwrap(Color.hexComponents("  #38BDF8  "))
        XCTAssertEqual(six.red, 0x38 / 255.0, accuracy: 0.001)
        XCTAssertEqual(six.green, 0xBD / 255.0, accuracy: 0.001)
        XCTAssertEqual(six.blue, 0xF8 / 255.0, accuracy: 0.001)
        XCTAssertEqual(six.alpha, 1.0, accuracy: 0.001)

        let eight = try XCTUnwrap(Color.hexComponents("#00FF0080"))
        XCTAssertEqual(eight.red, 0.0, accuracy: 0.001)
        XCTAssertEqual(eight.green, 1.0, accuracy: 0.001)
        XCTAssertEqual(eight.blue, 0.0, accuracy: 0.001)
        XCTAssertEqual(eight.alpha, 0x80 / 255.0, accuracy: 0.001)

        XCTAssertNotNil(Color.hexComponents("AABBCC"))
    }

    func testHexComponentsRejectsMalformedInputs() {
        for bad in ["", "#", "#12", "#1234", "#12345", "#1234567", "#123456789", "0xFFFFFF", "##FFFFFF", "#GGGGGG", "#FF 000"] {
            XCTAssertNil(Color.hexComponents(bad), "Expected '\(bad)' to be rejected")
        }
    }

    func testIsValidHexRequiresHashPrefix() {
        XCTAssertTrue(Color.isValidHex("#0F172A"))
        XCTAssertTrue(Color.isValidHex("  #ABC  "))
        XCTAssertFalse(Color.isValidHex("0F172A"))
        XCTAssertFalse(Color.isValidHex("#XYZ"))
    }

    func testToHexStringRoundTripsSRGBColor() throws {
        let color = try XCTUnwrap(Color(hex: "#38BDF8"))
        XCTAssertEqual(color.toHexString(), "#38BDF8")
    }
}
