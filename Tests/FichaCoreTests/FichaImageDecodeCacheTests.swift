import XCTest
@testable import FichaCore

@MainActor
final class FichaImageDecodeCacheTests: XCTestCase {
    /// Minimal valid 1×1 transparent PNG.
    private let tinyPNG = Data([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
        0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
        0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
        0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
        0x42, 0x60, 0x82
    ])

    func testDecodesValidImageAndRejectsEmptyOrCorruptBytes() {
        let cache = FichaImageDecodeCache(countLimit: 8, totalCostLimit: 1024 * 1024)
        XCTAssertNotNil(cache.image(for: tinyPNG, key: "https://cdn.example.com/pixel.png"))
        // Second call serves the cached decoded platform image cleanly.
        XCTAssertNotNil(cache.image(for: tinyPNG, key: "https://cdn.example.com/pixel.png"))
        XCTAssertNil(cache.image(for: Data(), key: "https://cdn.example.com/empty.png"))
        XCTAssertNil(cache.image(for: Data("not-a-png".utf8), key: "https://cdn.example.com/bad.png"))
        cache.clear()
        XCTAssertNotNil(cache.image(for: tinyPNG, key: "https://cdn.example.com/pixel.png"))
    }

    func testCacheKeyDistinguishesURLSizeAndContentFingerprint() {
        let payloadA = Data(repeating: 0x11, count: 256)
        var payloadB = payloadA
        payloadB[250] = 0x22
        let payloadC = Data(repeating: 0x11, count: 257)

        let keyA = FichaImageDecodeCache.cacheKey(urlKey: "https://cdn.example.com/a.png", data: payloadA)
        let keyA2 = FichaImageDecodeCache.cacheKey(urlKey: "https://cdn.example.com/a.png", data: payloadA)
        let keyB = FichaImageDecodeCache.cacheKey(urlKey: "https://cdn.example.com/a.png", data: payloadB)
        let keyC = FichaImageDecodeCache.cacheKey(urlKey: "https://cdn.example.com/a.png", data: payloadC)
        let keyOtherURL = FichaImageDecodeCache.cacheKey(urlKey: "https://cdn.example.com/b.png", data: payloadA)

        XCTAssertEqual(keyA, keyA2)
        XCTAssertNotEqual(keyA, keyB)
        XCTAssertNotEqual(keyA, keyC)
        XCTAssertNotEqual(keyA, keyOtherURL)
    }
}
