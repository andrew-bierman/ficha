#if os(macOS)
import SwiftUI
import XCTest
@testable import FichaCore

/// Cheap checks that every built-in preset has something to show, and room to show it, in every widget size.
@MainActor
final class FichaWidgetFitTests: XCTestCase {
    /// No text in any size renders as nothing or as a placeholder dash with the preset's own sample data.
    func testEveryTextHasContent() {
        var empty: [String] = []
        for preset in FichaPresets.all {
            let data = FichaTimelinePlanner.sampleData(for: preset)
            for family in WidgetFamilyKind.allCases {
                func visit(_ node: WidgetNode) {
                    if node.type == .text, let template = node.text, template.contains("{{") {
                        let text = FichaTemplateEngine().render(template, data: data, now: Date())
                        if text.trimmingCharacters(in: CharacterSet(charactersIn: " —–-“”\"·")).isEmpty {
                            empty.append("\(preset.name) [\(family.rawValue)] \(template)")
                        }
                    }
                    node.children?.forEach(visit)
                }
                visit(FichaDocumentView.displayedRoot(for: preset, family: family))
            }
        }
        XCTAssertEqual(empty, [], empty.joined(separator: "\n"))
    }

    /// The smallest height the content can shrink to fits the widget, so nothing is cropped away.
    func testNothingIsTallerThanItsWidget() {
        var cropped: [String] = []
        for preset in FichaPresets.all {
            for family in WidgetFamilyKind.allCases {
                let size = family.previewSize
                let view = FichaDocumentView(
                    document: preset, family: family,
                    data: FichaTimelinePlanner.sampleData(for: preset), showsBackground: false
                )
                .frame(width: size.width)
                let needed = NSHostingController(rootView: view)
                    .sizeThatFits(in: CGSize(width: size.width, height: 0)).height
                if needed > size.height + 1 {
                    cropped.append("\(preset.name) [\(family.rawValue)] \(Int(needed)) > \(Int(size.height))")
                }
            }
        }
        XCTAssertEqual(cropped, [], "\(cropped.count):\n" + cropped.joined(separator: "\n"))
    }

    /// Nothing in a circular Lock Screen slot is long enough to be cut off.
    func testCircularSlotsHoldOnlyShortValues() {
        var long: [String] = []
        for preset in FichaPresets.all {
            let data = FichaTimelinePlanner.sampleData(for: preset)
            let engine = FichaTemplateEngine()
            func visit(_ node: WidgetNode) {
                if node.type == .text || node.type == .badge {
                    let text = engine.render(node.text ?? "", data: data, now: Date())
                    if text.count > FichaCircularLayout.maxCharacters { long.append("\(preset.name): \(text)") }
                }
                node.children?.forEach(visit)
            }
            visit(FichaDocumentView.displayedRoot(for: preset, family: .accessoryCircular, data: data))
        }
        XCTAssertEqual(long, [], long.joined(separator: "\n"))
    }

    func testShortValue() {
        XCTAssertEqual(FichaCircularLayout.shortValue("42%"), "42%")
        XCTAssertEqual(FichaCircularLayout.shortValue("Yield 3.42%"), "3.42%")
        XCTAssertEqual(FichaCircularLayout.shortValue("6.2 ft @ 14s"), "6.2 ft")
        XCTAssertEqual(FichaCircularLayout.shortValue("70° · Eco"), "70°")
        XCTAssertEqual(FichaCircularLayout.shortValue("Fri · Jan 1"), "Fri")
        XCTAssertNil(FichaCircularLayout.shortValue("January 2027"))
        XCTAssertNil(FichaCircularLayout.shortValue("Good Morning"))
        XCTAssertNil(FichaCircularLayout.shortValue("San Francisco"))
    }

    /// A large widget is not one or two short lines in an empty card.
    func testLargeWidgetsFillTheCard() {
        var sparse: [String] = []
        // Presets made for the Lock Screen keep their one gauge at other sizes, except the StandBy ones.
        for preset in FichaPresets.all where !preset.name.hasPrefix("Lock Screen") {
            var leaves = 0
            var hasBlock = false
            func visit(_ node: WidgetNode) {
                if [.chart, .sparkline, .image, .grid].contains(node.type) { hasBlock = true }
                if let children = node.children, !children.isEmpty {
                    children.forEach(visit)
                } else if node.type != .spacer {
                    leaves += 1
                }
            }
            visit(FichaDocumentView.displayedRoot(for: preset, family: .large))
            if leaves < 4, !hasBlock { sparse.append("\(preset.name): \(leaves)") }
        }
        XCTAssertEqual(sparse, [], sparse.joined(separator: "\n"))
    }
}
#endif
