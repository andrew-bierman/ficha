import XCTest
@testable import FichaCore

final class FichaValidatorTests: XCTestCase {
    private let validator = FichaValidator()

    func testValidPresetProducesZeroErrors() {
        let errors = validator.validate(FichaPresets.minimalClock)
        XCTAssertTrue(errors.isEmpty, "Expected no validation errors, got: \(errors)")
    }

    func testEmptyNameFails() {
        var doc = FichaPresets.minimalClock
        doc.name = "   "
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains(.emptyName))
    }

    func testInvalidJSONFails() {
        let result = validator.validateJSON("{ not valid json }")
        if case .failure(let failure) = result {
            XCTAssertTrue(failure.errors.contains {
                if case .invalidJSON = $0 { return true }
                return false
            })
        } else {
            XCTFail("Expected invalidJSON failure")
        }
    }

    func testUnknownNodeTypeFails() {
        let json = """
        {
          "name": "Bad Node",
          "root": { "type": "carousel_3d" }
        }
        """
        let result = validator.validateJSON(json)
        if case .failure(let failure) = result {
            XCTAssertTrue(failure.errors.contains {
                if case .unknownNodeType = $0 { return true }
                return false
            }, "Expected unknownNodeType error, got: \(failure.errors)")
        } else {
            XCTFail("Expected unknownNodeType failure")
        }
    }

    func testBadHexColorFails() {
        var doc = FichaPresets.minimalClock
        doc.accentHex = "not-a-hex"
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains(.invalidHexColor("not-a-hex")))
    }

    func testDepthCapEnforced() {
        var node = WidgetNode(type: .text, text: "Leaf")
        for _ in 0..<(FichaValidator.maxDepth + 1) {
            node = WidgetNode(type: .vstack, children: [node])
        }
        let doc = WidgetDocument(name: "Deep Tree", root: node)
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains {
            if case .maxDepthExceeded = $0 { return true }
            return false
        })
    }

    func testNodeCountCapEnforced() {
        let children = (0..<(FichaValidator.maxNodeCount + 5)).map { idx in
            WidgetNode(type: .text, text: "Item \(idx)")
        }
        let doc = WidgetDocument(name: "Huge Tree", root: WidgetNode(type: .vstack, children: children))
        let errors = validator.validate(doc)
        XCTAssertTrue(errors.contains {
            if case .maxNodeCountExceeded = $0 { return true }
            return false
        })
    }
}
