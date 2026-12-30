import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Memory-bounded, thread-safe cache of decoded platform images so `FichaNodeRenderer` does not
/// re-decode PNG/JPEG bytes on every SwiftUI body evaluation during editing, scrolling, or updates.
final class FichaImageDecodeCache: @unchecked Sendable {
    static let shared = FichaImageDecodeCache()

    #if canImport(UIKit)
    typealias PlatformImage = UIImage
    #elseif canImport(AppKit)
    typealias PlatformImage = NSImage
    #endif

    #if canImport(UIKit) || canImport(AppKit)
    private let cache: NSCache<NSString, PlatformImage>
    #endif

    init(countLimit: Int = 48, totalCostLimit: Int = 24 * 1024 * 1024) {
        #if canImport(UIKit) || canImport(AppKit)
        let cache = NSCache<NSString, PlatformImage>()
        cache.countLimit = countLimit
        cache.totalCostLimit = totalCostLimit
        self.cache = cache
        #endif
    }

    func image(for data: Data, key: String) -> Image? {
        #if canImport(UIKit) || canImport(AppKit)
        guard !data.isEmpty else { return nil }
        let cacheKey = Self.cacheKey(urlKey: key, data: data) as NSString
        if let cached = cache.object(forKey: cacheKey) {
            return Self.swiftUIImage(from: cached)
        }
        guard let decoded = PlatformImage(data: data) else { return nil }
        cache.setObject(decoded, forKey: cacheKey, cost: Self.estimatedCost(for: decoded, rawBytes: data.count))
        return Self.swiftUIImage(from: decoded)
        #else
        return nil
        #endif
    }

    func clear() {
        #if canImport(UIKit) || canImport(AppKit)
        cache.removeAllObjects()
        #endif
    }

    static func cacheKey(urlKey: String, data: Data) -> String {
        "\(urlKey)#\(data.count)#\(fingerprint(data))"
    }

    /// O(1) FNV-1a content fingerprint over head + tail slices so updated images at the same URL
    /// produce a distinct key without hashing megabytes on the main actor.
    static func fingerprint(_ data: Data) -> UInt64 {
        var hash: UInt64 = 14_695_981_039_346_656_037
        let prime: UInt64 = 1_099_511_628_211
        let sampleCount = 64

        func mix(_ bytes: Data.SubSequence) {
            for byte in bytes {
                hash ^= UInt64(byte)
                hash &*= prime
            }
        }

        if data.count <= sampleCount * 2 {
            mix(data[data.startIndex..<data.endIndex])
        } else {
            let headEnd = data.index(data.startIndex, offsetBy: sampleCount)
            let tailStart = data.index(data.endIndex, offsetBy: -sampleCount)
            mix(data[data.startIndex..<headEnd])
            mix(data[tailStart..<data.endIndex])
        }
        return hash
    }

    #if canImport(UIKit)
    private static func swiftUIImage(from image: UIImage) -> Image {
        Image(uiImage: image)
    }

    private static func estimatedCost(for image: UIImage, rawBytes: Int) -> Int {
        if let cg = image.cgImage {
            return max(rawBytes, cg.bytesPerRow * cg.height)
        }
        return max(1, rawBytes)
    }
    #elseif canImport(AppKit)
    private static func swiftUIImage(from image: NSImage) -> Image {
        Image(nsImage: image)
    }

    private static func estimatedCost(for image: NSImage, rawBytes: Int) -> Int {
        if let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            return max(rawBytes, cg.bytesPerRow * cg.height)
        }
        return max(1, rawBytes)
    }
    #endif
}
