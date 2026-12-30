import XCTest
@testable import FichaCore

final class FichaComponentSnippetsTests: XCTestCase {
    private let validator = FichaValidator()
    private let auditor = FichaLayoutAuditor()

    func testAllSnippetsHaveUniqueIDsAndPassValidationAndSizingAuditAcrossHomeFamilies() {
        let snippets = FichaComponentSnippets.all
        XCTAssertGreaterThanOrEqual(snippets.count, 8)
        XCTAssertEqual(Set(snippets.map(\.id)).count, snippets.count)

        let homeFamilies: [WidgetFamilyKind] = [.small, .medium, .large, .extraLarge]
        for snippet in snippets {
            XCTAssertFalse(snippet.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(snippet.summary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(snippet.searchableText.isEmpty)

            let first = snippet.makeNode()
            let second = snippet.makeNode()
            XCTAssertNotEqual(first.id, second.id, "Each snippet insertion must generate fresh node IDs")

            for family in homeFamilies {
                let doc = WidgetDocument(
                    name: "Snippet \(snippet.id)",
                    family: family,
                    background: .liquidGlass,
                    root: WidgetNode(
                        type: .vstack,
                        spacing: 8,
                        alignment: .leading,
                        children: [snippet.makeNode()],
                        modifiers: WidgetNodeModifiers(padding: 14)
                    )
                )

                let validationErrors = validator.validate(doc)
                XCTAssertTrue(
                    validationErrors.isEmpty,
                    "Snippet '\(snippet.id)' failed FichaValidator on \(family.rawValue): \(validationErrors)"
                )

                let findings = auditor.audit(doc)
                XCTAssertTrue(
                    findings.isEmpty,
                    "Snippet '\(snippet.id)' had FichaLayoutAuditor findings on \(family.rawValue): \(findings.map(\.message))"
                )
            }
        }
    }
}
