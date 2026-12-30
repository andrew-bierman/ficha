import XCTest
@testable import FichaCore

final class FichaDataFetcherTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var stateStore: FichaStateStore!
    private var fetcher: FichaDataFetcher!
    private var cacheDirectory: URL!

    override func setUp() {
        super.setUp()
        suiteName = "com.biermancollective.ficha.fetchertests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        stateStore = FichaStateStore(defaults: defaults)
        // No payload cache here: the public initializer would resolve the shared App Group container.
        fetcher = FichaDataFetcher(stateStore: stateStore, payloadCache: nil, configurationFactory: nil)
        cacheDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("FichaDataFetcherTests-\(UUID().uuidString)", isDirectory: true)
        FetcherStubURLProtocol.reset()
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        try? FileManager.default.removeItem(at: cacheDirectory)
        FetcherStubURLProtocol.reset()
        cacheDirectory = nil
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

    // MARK: Last successful response

    private static let dataURL = "https://api.ficha-fetcher-test.example/data.json"
    private static let staticImageURL = "https://cdn.ficha-fetcher-test.example/static.png"
    private static let dynamicImageURL = "https://cdn.ficha-fetcher-test.example/dynamic.png"

    private func makeCache() -> FichaPayloadCache {
        FichaPayloadCache(directory: cacheDirectory)
    }

    private func makeCachingFetcher() -> FichaDataFetcher {
        FichaDataFetcher(stateStore: stateStore, payloadCache: makeCache()) {
            let config = URLSessionConfiguration.ephemeral
            config.protocolClasses = [FetcherStubURLProtocol.self]
            return config
        }
    }

    private func remoteSource(headers: [String: String]? = nil) -> WidgetDataSource {
        WidgetDataSource(url: Self.dataURL, headers: headers, sampleJSON: #"{"status":"sample"}"#)
    }

    private func document(imageURL: String? = nil) -> WidgetDocument {
        WidgetDocument(
            name: "Status",
            dataSource: remoteSource(),
            root: imageURL.map { WidgetNode(type: .image, imageURL: $0) } ?? WidgetNode(type: .text, text: "{{status}}")
        )
    }

    func testFailedRequestServesLastSuccessfulResponseInsteadOfSample() async {
        let live = await makeCachingFetcher().fetchWidgetPayload(for: document()).data
        XCTAssertEqual(live["status"] as? String, "ok")
        XCTAssertEqual((live["ficha"] as? [String: Any])?["stale"] as? Bool, false)
        XCTAssertEqual(FichaTemplateEngine().render("{{ficha.stale}}", data: live), "false")

        for outcome in [FetcherStubURLProtocol.Outcome.offline, .status(503), .status(429), .body("<html></html>")] {
            FetcherStubURLProtocol.stub(Self.dataURL, with: outcome)
            // A new fetcher stands in for the next launch of the widget extension.
            let stale = await makeCachingFetcher().fetchWidgetPayload(for: document()).data
            XCTAssertEqual(stale["status"] as? String, "ok", "\(outcome)")
            XCTAssertEqual((stale["ficha"] as? [String: Any])?["stale"] as? Bool, true, "\(outcome)")
            XCTAssertEqual(FichaTemplateEngine().render("{{ficha.stale}}", data: stale), "true", "\(outcome)")
        }
    }

    func testRefusedRequestDoesNotServeTheCachedResponse() async {
        let doc = document(imageURL: Self.staticImageURL)
        _ = await makeCachingFetcher().fetchWidgetPayload(for: doc)

        for code in [401, 403, 404, 410] {
            FetcherStubURLProtocol.stub(Self.dataURL, with: .status(code))
            FetcherStubURLProtocol.stub(Self.staticImageURL, with: .status(code))
            let refused = await makeCachingFetcher().fetchWidgetPayload(for: doc)
            XCTAssertEqual(refused.data["status"] as? String, "sample", "\(code)")
            XCTAssertNil(refused.data["ficha"], "\(code)")
            XCTAssertTrue(refused.images.isEmpty, "\(code)")
        }
    }

    func testStalePayloadReportsWhenItWasFetched() async throws {
        let url = try XCTUnwrap(URL(string: Self.dataURL))
        let storedAt = Date(timeIntervalSince1970: (Date().timeIntervalSince1970 - 3_600).rounded())
        makeCache().store(Data(#"{"status":"cached"}"#.utf8), for: FichaPayloadCache.jsonKey(url: url, headers: [:]), now: storedAt)
        FetcherStubURLProtocol.stub(Self.dataURL, with: .offline)

        let data = await makeCachingFetcher().fetchWidgetPayload(for: document()).data
        XCTAssertEqual(data["status"] as? String, "cached")
        XCTAssertEqual(FichaTemplateEngine().resolveDate("{{ficha.fetchedAt}}", data: data), storedAt)
    }

    func testExpiredCacheEntryIsNotServed() async throws {
        let url = try XCTUnwrap(URL(string: Self.dataURL))
        let storedAt = Date().addingTimeInterval(-(FichaPayloadCache.defaultMaxAge + 3_600))
        makeCache().store(Data(#"{"status":"cached"}"#.utf8), for: FichaPayloadCache.jsonKey(url: url, headers: [:]), now: storedAt)
        FetcherStubURLProtocol.stub(Self.dataURL, with: .offline)

        let data = await makeCachingFetcher().fetchWidgetPayload(for: document()).data
        XCTAssertEqual(data["status"] as? String, "sample")
        XCTAssertNil(data["ficha"])
    }

    func testResponseDefiningFichaKeyIsNotOverwritten() async {
        FetcherStubURLProtocol.stub(Self.dataURL, with: .body(#"{"status":"ok","ficha":"mine"}"#))
        let data = await makeCachingFetcher().fetchData(for: remoteSource())
        XCTAssertEqual(data["ficha"] as? String, "mine")
    }

    func testFailedRequestWithEmptyCacheServesSample() async {
        FetcherStubURLProtocol.stub(Self.dataURL, with: .offline)
        let data = await makeCachingFetcher().fetchWidgetPayload(for: document()).data
        XCTAssertEqual(data["status"] as? String, "sample")
        XCTAssertNil(data["ficha"])
    }

    func testFetchDataDoesNotServeCacheByDefault() async {
        let live = await makeCachingFetcher().fetchData(for: remoteSource())
        XCTAssertEqual(live["status"] as? String, "ok")

        FetcherStubURLProtocol.stub(Self.dataURL, with: .offline)
        let strict = await makeCachingFetcher().fetchData(for: remoteSource())
        XCTAssertEqual(strict["status"] as? String, "sample")
        let lenient = await makeCachingFetcher().fetchData(for: remoteSource(), allowStaleCache: true)
        XCTAssertEqual(lenient["status"] as? String, "ok")
    }

    func testCachedResponseIsNotSharedBetweenHeaderValues() async {
        _ = await makeCachingFetcher().fetchData(for: remoteSource(headers: ["X-Token": "A"]))
        FetcherStubURLProtocol.stub(Self.dataURL, with: .status(503))

        let sameToken = await makeCachingFetcher().fetchData(for: remoteSource(headers: ["X-Token": "A"]), allowStaleCache: true)
        XCTAssertEqual(sameToken["status"] as? String, "ok")
        let otherToken = await makeCachingFetcher().fetchData(for: remoteSource(headers: ["X-Token": "B"]), allowStaleCache: true)
        XCTAssertEqual(otherToken["status"] as? String, "sample")
    }

    func testDisallowedNetworkNeitherWritesNorReadsCache() async {
        let doc = document(imageURL: Self.staticImageURL)

        _ = await makeCachingFetcher().fetchWidgetPayload(for: doc, allowNetwork: false)
        XCTAssertFalse(FileManager.default.fileExists(atPath: cacheDirectory.path))

        _ = await makeCachingFetcher().fetchWidgetPayload(for: doc)
        let preview = await makeCachingFetcher().fetchWidgetPayload(for: doc, allowNetwork: false)
        XCTAssertEqual(preview.data["status"] as? String, "sample")
        XCTAssertTrue(preview.images.isEmpty)

        let data = await makeCachingFetcher().fetchData(for: remoteSource(), allowNetwork: false, allowStaleCache: true)
        XCTAssertEqual(data["status"] as? String, "sample")
    }

    func testLiveStateIsMergedOverCachedPayload() async {
        FetcherStubURLProtocol.stub(Self.dataURL, with: .body(#"{"status":"ok","state":{"mode":"remote","remoteOnly":1}}"#))
        _ = await makeCachingFetcher().fetchData(for: remoteSource())

        stateStore.setString("live", forKey: "mode")
        FetcherStubURLProtocol.stub(Self.dataURL, with: .offline)
        let data = await makeCachingFetcher().fetchData(for: remoteSource(), allowStaleCache: true)
        XCTAssertEqual(data["status"] as? String, "ok")
        let state = data["state"] as? [String: Any]
        XCTAssertEqual(state?["mode"] as? String, "live")
        XCTAssertEqual(state?["remoteOnly"] as? Int, 1)
    }

    func testFailedImageDownloadsServeLastSuccessfulBytes() async {
        let doc = WidgetDocument(
            name: "Photos",
            dataSource: remoteSource(),
            root: WidgetNode(
                type: .vstack,
                children: [
                    WidgetNode(type: .image, imageURL: Self.staticImageURL),
                    WidgetNode(type: .image, imageURL: "{{dynamicImage}}")
                ]
            )
        )
        _ = await makeCachingFetcher().fetchWidgetPayload(for: doc)

        for url in [Self.dataURL, Self.staticImageURL, Self.dynamicImageURL] {
            FetcherStubURLProtocol.stub(url, with: .offline)
        }
        let images = await makeCachingFetcher().fetchWidgetPayload(for: doc).images
        XCTAssertEqual(images[Self.staticImageURL], Data("STATIC".utf8))
        XCTAssertEqual(images[Self.dynamicImageURL], Data("DYNAMIC".utf8))
        XCTAssertEqual(FetcherStubURLProtocol.requestCount(for: Self.staticImageURL), 2)
    }

    func testFailedImageDownloadWithEmptyCacheIsOmitted() async {
        FetcherStubURLProtocol.stub(Self.staticImageURL, with: .offline)
        let images = await makeCachingFetcher().fetchWidgetPayload(for: document(imageURL: Self.staticImageURL)).images
        XCTAssertTrue(images.isEmpty)
    }
}

private final class FetcherStubURLProtocol: URLProtocol, @unchecked Sendable {
    /// Replaces the default 200 response for one URL.
    enum Outcome: Sendable {
        case offline
        case status(Int)
        case body(String)
    }

    private final class CounterBox: @unchecked Sendable {
        private let lock = NSLock()
        private var counts: [String: Int] = [:]
        private var outcomes: [String: Outcome] = [:]

        func reset() {
            lock.lock()
            counts.removeAll()
            outcomes.removeAll()
            lock.unlock()
        }

        func setOutcome(_ outcome: Outcome, for key: String) {
            lock.lock()
            outcomes[key] = outcome
            lock.unlock()
        }

        func outcome(for key: String) -> Outcome? {
            lock.lock()
            defer { lock.unlock() }
            return outcomes[key]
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

    static func stub(_ urlString: String, with outcome: Outcome) {
        counter.setOutcome(outcome, for: urlString)
    }

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.host?.hasSuffix(".ficha-fetcher-test.example") == true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url else { return }
        Self.counter.increment(url.absoluteString)

        var statusCode = 200
        var body: Data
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

        switch Self.counter.outcome(for: url.absoluteString) {
        case .offline:
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        case .status(let code):
            statusCode = code
        case .body(let text):
            body = Data(text.utf8)
        case nil:
            break
        }

        let response = HTTPURLResponse(url: url, statusCode: statusCode, httpVersion: "HTTP/1.1", headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
