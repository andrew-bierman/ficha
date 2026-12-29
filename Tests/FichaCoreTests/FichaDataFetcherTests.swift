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

    func testClassifyImageURLsSeparatesStaticAndTemplatedAcrossLayouts() {
        let doc = WidgetDocument(
            name: "Mixed",
            root: WidgetNode(
                type: .vstack,
                children: [
                    WidgetNode(type: .image, imageURL: "https://cdn.example.com/logo.png"),
                    WidgetNode(type: .image, imageURL: "{{avatar}}"),
                    WidgetNode(type: .image, imageURL: "{{avatar}}")
                ]
            ),
            familyLayouts: [
                .large: WidgetNode(type: .image, imageURL: "https://cdn.example.com/banner.png")
            ]
        )

        let classified = FichaDataFetcher.classifyImageURLs(for: doc)
        XCTAssertEqual(
            classified.staticURLs,
            ["https://cdn.example.com/logo.png", "https://cdn.example.com/banner.png"]
        )
        XCTAssertEqual(classified.templatedRawURLs, ["{{avatar}}"])
    }

    func testFetchWidgetPayloadPrefetchesStaticAndDynamicImagesWithoutDuplicates() async {
        FetcherStubURLProtocol.reset()
        let stubFetcher = FichaDataFetcher(stateStore: stateStore) {
            let config = URLSessionConfiguration.ephemeral
            config.protocolClasses = [FetcherStubURLProtocol.self]
            return config
        }

        let doc = WidgetDocument(
            name: "Dashboard",
            dataSource: WidgetDataSource(url: "https://api.ficha-fetcher-test.example/data.json"),
            root: WidgetNode(
                type: .vstack,
                children: [
                    WidgetNode(type: .image, imageURL: "https://cdn.ficha-fetcher-test.example/static.png"),
                    WidgetNode(type: .image, imageURL: "{{dynamicImage}}"),
                    WidgetNode(type: .image, imageURL: "{{duplicateStatic}}")
                ]
            )
        )

        let (data, images) = await stubFetcher.fetchWidgetPayload(for: doc, allowNetwork: true)
        XCTAssertEqual(data["status"] as? String, "ok")
        XCTAssertEqual(images["https://cdn.ficha-fetcher-test.example/static.png"], Data("STATIC".utf8))
        XCTAssertEqual(images["https://cdn.ficha-fetcher-test.example/dynamic.png"], Data("DYNAMIC".utf8))
        XCTAssertEqual(FetcherStubURLProtocol.requestCount(for: "https://cdn.ficha-fetcher-test.example/static.png"), 1)
        XCTAssertEqual(FetcherStubURLProtocol.requestCount(for: "https://cdn.ficha-fetcher-test.example/dynamic.png"), 1)
    }
}

private final class FetcherStubURLProtocol: URLProtocol, @unchecked Sendable {
    private final class CounterBox: @unchecked Sendable {
        private let lock = NSLock()
        private var counts: [String: Int] = [:]

        func reset() {
            lock.lock()
            counts.removeAll()
            lock.unlock()
        }

        func increment(_ key: String) {
            lock.lock()
            counts[key, default: 0] += 1
            lock.unlock()
        }

        func count(for key: String) -> Int {
            lock.lock()
            defer { lock.unlock() }
            return counts[key, default: 0]
        }
    }

    private static let counter = CounterBox()

    static func reset() {
        counter.reset()
    }

    static func requestCount(for urlString: String) -> Int {
        counter.count(for: urlString)
    }

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.host?.hasSuffix(".ficha-fetcher-test.example") == true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url else { return }
        Self.counter.increment(url.absoluteString)

        let body: Data
        switch url.path {
        case "/data.json":
            body = Data(#"{"status":"ok","dynamicImage":"https://cdn.ficha-fetcher-test.example/dynamic.png","duplicateStatic":"https://cdn.ficha-fetcher-test.example/static.png"}"#.utf8)
        case "/static.png":
            body = Data("STATIC".utf8)
        case "/dynamic.png":
            body = Data("DYNAMIC".utf8)
        default:
            body = Data()
        }

        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
