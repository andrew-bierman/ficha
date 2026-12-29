import Foundation
import XCTest
@testable import FichaCore

private final class FichaNetworkStubProtocol: URLProtocol, @unchecked Sendable {
    struct StubResponse: @unchecked Sendable {
        let statusCode: Int
        let headers: [String: String]
        let chunks: [Data]
        let redirectTo: URL?
    }

    private static let lock = NSLock()
    private static var responses: [String: StubResponse] = [:]

    static func set(_ urlString: String, _ response: StubResponse) {
        lock.lock()
        responses[urlString] = response
        lock.unlock()
    }

    static func reset() {
        lock.lock()
        responses.removeAll()
        lock.unlock()
    }

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.host?.hasSuffix(".ficha-test.example") == true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url else { return }
        Self.lock.lock()
        let stub = Self.responses[url.absoluteString]
        Self.lock.unlock()

        guard let stub else {
            client?.urlProtocol(self, didFailWithError: URLError(.resourceUnavailable))
            return
        }

        if let redirect = stub.redirectTo,
           let response = HTTPURLResponse(url: url, statusCode: 302, httpVersion: "HTTP/1.1", headerFields: ["Location": redirect.absoluteString]) {
            client?.urlProtocol(self, wasRedirectedTo: URLRequest(url: redirect), redirectResponse: response)
            return
        }

        if let response = HTTPURLResponse(url: url, statusCode: stub.statusCode, httpVersion: "HTTP/1.1", headerFields: stub.headers) {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }
        for chunk in stub.chunks {
            client?.urlProtocol(self, didLoad: chunk)
        }
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

final class FichaNetworkTests: XCTestCase {
    override func tearDown() {
        FichaNetworkStubProtocol.reset()
        super.tearDown()
    }

    private func stubConfiguration() -> URLSessionConfiguration {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [FichaNetworkStubProtocol.self]
        return config
    }

    func testChunkedFetchReassemblesPayloadWithinLimit() async {
        let urlString = "https://cdn.ficha-test.example/payload.json"
        let chunkA = Data("{\"hello\":".utf8)
        let chunkB = Data("\"world\"}".utf8)
        FichaNetworkStubProtocol.set(
            urlString,
            .init(statusCode: 200, headers: ["Content-Length": "\(chunkA.count + chunkB.count)"], chunks: [chunkA, chunkB], redirectTo: nil)
        )

        let request = URLRequest(url: URL(string: urlString)!)
        let result = await FichaNetwork.fetch(request, maxBytes: 1024, configuration: stubConfiguration())
        XCTAssertEqual(result?.data, chunkA + chunkB)
        XCTAssertEqual(result?.response.statusCode, 200)
    }

    func testNon2xxAndOversizedResponsesReturnNil() async {
        let errorURL = "https://cdn.ficha-test.example/missing.json"
        FichaNetworkStubProtocol.set(
            errorURL,
            .init(statusCode: 404, headers: [:], chunks: [Data("not found".utf8)], redirectTo: nil)
        )
        let errorResult = await FichaNetwork.fetch(URLRequest(url: URL(string: errorURL)!), maxBytes: 1024, configuration: stubConfiguration())
        XCTAssertNil(errorResult)

        let headerOverURL = "https://cdn.ficha-test.example/too-big-header.bin"
        FichaNetworkStubProtocol.set(
            headerOverURL,
            .init(statusCode: 200, headers: ["Content-Length": "2048"], chunks: [Data(repeating: 1, count: 16)], redirectTo: nil)
        )
        let headerOverResult = await FichaNetwork.fetch(URLRequest(url: URL(string: headerOverURL)!), maxBytes: 1024, configuration: stubConfiguration())
        XCTAssertNil(headerOverResult)

        let streamOverURL = "https://cdn.ficha-test.example/too-big-stream.bin"
        FichaNetworkStubProtocol.set(
            streamOverURL,
            .init(statusCode: 200, headers: [:], chunks: [Data(repeating: 1, count: 600), Data(repeating: 2, count: 600)], redirectTo: nil)
        )
        let streamOverResult = await FichaNetwork.fetch(URLRequest(url: URL(string: streamOverURL)!), maxBytes: 1024, configuration: stubConfiguration())
        XCTAssertNil(streamOverResult)
    }

    func testDisallowedURLsAreRejectedBeforeRequest() async {
        let httpResult = await FichaNetwork.fetch(URLRequest(url: URL(string: "http://cdn.ficha-test.example/a.json")!), maxBytes: 1024, configuration: stubConfiguration())
        XCTAssertNil(httpResult)

        let privateResult = await FichaNetwork.fetch(URLRequest(url: URL(string: "https://127.0.0.1/a.json")!), maxBytes: 1024, configuration: stubConfiguration())
        XCTAssertNil(privateResult)
    }
}
