import XCTest
@testable import FichaCore

final class DataFetcherFamilyScopeTests: XCTestCase {
    private func makeMultiFamilyDocument() -> WidgetDocument {
        let smallRoot = WidgetNode(
            id: "small-root",
            type: .vstack,
            children: [
                WidgetNode(id: "img-small", type: .image, imageURL: "https://example.com/small.png"),
                WidgetNode(id: "img-small-tpl", type: .image, imageURL: "{{avatar.small}}")
            ]
        )
        let largeOverride = WidgetNode(
            id: "large-root",
            type: .vstack,
            children: [
                WidgetNode(id: "img-large", type: .image, imageURL: "https://example.com/large.png"),
                WidgetNode(id: "img-large-tpl", type: .image, imageURL: "{{avatar.large}}")
            ]
        )
        return WidgetDocument(
            name: "Multi-Family Image Test",
            family: .small,
            root: smallRoot,
            familyLayouts: [.large: largeOverride],
            dataSource: WidgetDataSource(sampleJSON: #"{"title":"Hello"}"#)
        )
    }

    func testClassifyImageURLsScopedToSmallFamilyExcludesLargeOverride() {
        let doc = makeMultiFamilyDocument()
        let result = FichaDataFetcher.classifyImageURLs(for: doc, family: .small)

        XCTAssertEqual(result.staticURLs, ["https://example.com/small.png"])
        XCTAssertEqual(result.templatedRawURLs, ["{{avatar.small}}"])
    }

    func testClassifyImageURLsScopedToLargeFamilyUsesOverrideOnly() {
        let doc = makeMultiFamilyDocument()
        let result = FichaDataFetcher.classifyImageURLs(for: doc, family: .large)

        XCTAssertEqual(result.staticURLs, ["https://example.com/large.png"])
        XCTAssertEqual(result.templatedRawURLs, ["{{avatar.large}}"])
    }

    func testClassifyImageURLsScopedToUnoverriddenFamilyFallsBackToRoot() {
        let doc = makeMultiFamilyDocument()
        let result = FichaDataFetcher.classifyImageURLs(for: doc, family: .medium)

        XCTAssertEqual(result.staticURLs, ["https://example.com/small.png"])
        XCTAssertEqual(result.templatedRawURLs, ["{{avatar.small}}"])
    }

    func testClassifyImageURLsWithNilFamilyIncludesAllFamilies() {
        let doc = makeMultiFamilyDocument()
        let result = FichaDataFetcher.classifyImageURLs(for: doc, family: nil)

        XCTAssertEqual(result.staticURLs, ["https://example.com/small.png", "https://example.com/large.png"])
        XCTAssertEqual(Set(result.templatedRawURLs), ["{{avatar.small}}", "{{avatar.large}}"])
    }

    func testFetchWidgetPayloadOfflineWithFamilyScopeReturnsSampleData() async {
        let doc = makeMultiFamilyDocument()
        let suiteName = "DataFetcherFamilyScopeTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let fetcher = FichaDataFetcher(stateStore: FichaStateStore(defaults: defaults))
        let payload = await fetcher.fetchWidgetPayload(for: doc, family: .small, allowNetwork: false)

        XCTAssertEqual(payload.data["title"] as? String, "Hello")
        XCTAssertTrue(payload.images.isEmpty)
    }
}
