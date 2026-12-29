import XCTest
@testable import FichaCore

final class FichaDataFetcherTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var stateStore: FichaStateStore!
    private var fetcher: FichaDataFetcher!

    override func setUp() {
        super.setUp()
        suiteName = "com.biermancollective.ficha.fetchertests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        stateStore = FichaStateStore(defaults: defaults)
        fetcher = FichaDataFetcher(stateStore: stateStore)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        fetcher = nil
        stateStore = nil
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testFetchDataUsesSampleJSONAndMergesLiveState() async {
        stateStore.setBool(true, forKey: "completed")
        stateStore.setString("live", forKey: "mode")

        let source = WidgetDataSource(
            url: "https://example.com/ignored-when-offline.json",
            sampleJSON: """
            {
              "title": "Daily Goal",
              "state": {
                "mode": "stale",
                "presetOnly": 42
              }
            }
            """
        )

        let payload = await fetcher.fetchData(for: source, allowNetwork: false)
        XCTAssertEqual(payload["title"] as? String, "Daily Goal")
        let state = payload["state"] as? [String: Any]
        XCTAssertEqual(state?["completed"] as? Bool, true)
        XCTAssertEqual(state?["mode"] as? String, "live")
        XCTAssertEqual(state?["presetOnly"] as? Int, 42)
    }

    func testFetchDataHandlesMalformedSampleJSONGracefully() async {
        let source = WidgetDataSource(sampleJSON: "{ not valid json")
        let payload = await fetcher.fetchData(for: source, allowNetwork: false)
        XCTAssertTrue(payload.isEmpty)
    }

    func testFetchWidgetPayloadSkipsImagePrefetchWhenNetworkDisallowed() async {
        let doc = WidgetDocument(
            name: "Photo",
            dataSource: WidgetDataSource(sampleJSON: #"{"title":"Offline"}"#),
            root: WidgetNode(type: .image, imageURL: "https://example.com/avatar.png")
        )

        let (data, images) = await fetcher.fetchWidgetPayload(for: doc, allowNetwork: false)
        XCTAssertEqual(data["title"] as? String, "Offline")
        XCTAssertTrue(images.isEmpty)
    }
}
