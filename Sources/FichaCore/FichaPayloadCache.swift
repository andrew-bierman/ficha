import CryptoKit
import Foundation

/// On-disk store of the last successful JSON and image responses, shared by the app and the widget extension.
///
/// WidgetKit extensions are short-lived, so an in-memory cache cannot carry data from one timeline reload to
/// the next. Every operation is best effort: a failed read is a miss and a failed write is ignored.
///
/// File names are SHA-256 digests of the cache key, so URLs and header values (API tokens) never reach the
/// file system. Each file starts with a small header holding its store date, which keeps the date and the
/// body in one atomic write.
struct FichaPayloadCache: Sendable {
    struct Entry: Equatable, Sendable {
        let data: Data
        let storedAt: Date
    }

    static let defaultMaxAge: TimeInterval = 7 * 24 * 60 * 60
    static let defaultMaxTotalBytes = 24_000_000

    static let shared = FichaPayloadCache(directory: defaultDirectory())

    /// Magic bytes followed by the store date as a big-endian `Double` bit pattern.
    private static let magic = Data("FPC1".utf8)
    private static let headerLength = magic.count + MemoryLayout<UInt64>.size

    #if os(iOS)
    // Lock Screen widgets reload while the device is locked, so entries must stay readable then.
    private static let writingOptions: Data.WritingOptions = [.atomic, .completeFileProtectionUntilFirstUserAuthentication]
    #else
    private static let writingOptions: Data.WritingOptions = [.atomic]
    #endif

    let directory: URL
    /// Entries older than this are never served.
    let maxAge: TimeInterval
    /// Total size that `prune(now:)` trims the directory to.
    let maxTotalBytes: Int

    init(
        directory: URL,
        maxAge: TimeInterval = FichaPayloadCache.defaultMaxAge,
        maxTotalBytes: Int = FichaPayloadCache.defaultMaxTotalBytes
    ) {
        self.directory = directory
        self.maxAge = maxAge
        self.maxTotalBytes = maxTotalBytes
    }

    // MARK: Keys

    /// Key for a JSON response. Includes the forwarded headers so that changing an API token never serves
    /// a body cached for another account.
    static func jsonKey(url: URL, headers: [String: String]) -> String {
        // Length prefixes keep the parts unambiguous whatever characters they contain.
        let fingerprint = headers
            .map { (name: $0.key.lowercased(), value: $0.value) }
            .sorted { ($0.name, $0.value) < ($1.name, $1.value) }
            .map { "\($0.name.utf8.count):\($0.name)\($0.value.utf8.count):\($0.value)" }
            .joined()
        return "json|\(fingerprint)|\(url.absoluteString)"
    }

    static func imageKey(url: URL) -> String {
        "image|\(url.absoluteString)"
    }

    // MARK: Reading and writing

    func store(_ data: Data, for key: String, now: Date = Date()) {
        guard prepareDirectory() else { return }
        var contents = Self.header(for: now)
        contents.append(data)
        try? contents.write(to: fileURL(for: key), options: Self.writingOptions)
    }

    /// Returns the stored entry, or `nil` when it is missing, unreadable, or older than `maxAge`.
    func load(key: String, now: Date = Date()) -> Entry? {
        guard let contents = try? Data(contentsOf: fileURL(for: key)),
              let storedAt = Self.storedAt(fromHeader: contents.prefix(Self.headerLength)),
              isCurrent(storedAt, now: now) else {
            return nil
        }
        return Entry(data: Data(contents.dropFirst(Self.headerLength)), storedAt: storedAt)
    }

    /// Deletes expired and unreadable entries, then the oldest ones until `maxTotalBytes` is met.
    func prune(now: Date = Date()) {
        let fileManager = FileManager.default
        guard let urls = try? fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        var entries: [(url: URL, storedAt: Date, bytes: Int)] = []
        for url in urls where Self.isEntryFileName(url.lastPathComponent) {
            guard let handle = try? FileHandle(forReadingFrom: url) else { continue }
            let header = try? handle.read(upToCount: Self.headerLength)
            try? handle.close()

            guard let header, let storedAt = Self.storedAt(fromHeader: header), isCurrent(storedAt, now: now) else {
                try? fileManager.removeItem(at: url)
                continue
            }
            let bytes = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
            entries.append((url: url, storedAt: storedAt, bytes: bytes))
        }

        var totalBytes = entries.reduce(0) { $0 + $1.bytes }
        for entry in entries.sorted(by: { $0.storedAt < $1.storedAt }) {
            guard totalBytes > maxTotalBytes else { break }
            try? fileManager.removeItem(at: entry.url)
            totalBytes -= entry.bytes
        }
    }

    // MARK: Files

    func fileURL(for key: String) -> URL {
        let name = SHA256.hash(data: Data(key.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
        return directory.appendingPathComponent(name, isDirectory: false)
    }

    /// App Group caches directory, or this process's own caches directory when the group is unavailable.
    private static func defaultDirectory() -> URL {
        let fileManager = FileManager.default
        let caches: URL
        if let container = fileManager.containerURL(forSecurityApplicationGroupIdentifier: FichaStore.appGroupID) {
            caches = container.appendingPathComponent("Library/Caches", isDirectory: true)
        } else {
            caches = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first ?? fileManager.temporaryDirectory
        }
        return caches.appendingPathComponent("FichaPayloadCache", isDirectory: true)
    }

    private func prepareDirectory() -> Bool {
        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: directory.path) { return true }
        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            return false
        }
        var url = directory
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? url.setResourceValues(values)
        return true
    }

    /// The age is compared as a magnitude so a clock that was set back cannot keep an entry alive forever.
    private func isCurrent(_ storedAt: Date, now: Date) -> Bool {
        abs(now.timeIntervalSince(storedAt)) <= maxAge
    }

    private static func isEntryFileName(_ name: String) -> Bool {
        name.utf8.count == SHA256Digest.byteCount * 2 && name.allSatisfy(\.isHexDigit)
    }

    private static func header(for date: Date) -> Data {
        var header = magic
        withUnsafeBytes(of: date.timeIntervalSinceReferenceDate.bitPattern.bigEndian) { header.append(contentsOf: $0) }
        return header
    }

    private static func storedAt(fromHeader header: Data) -> Date? {
        guard header.count == headerLength, header.starts(with: magic) else { return nil }
        let bits = header.dropFirst(magic.count).reduce(UInt64(0)) { ($0 << 8) | UInt64($1) }
        let interval = TimeInterval(bitPattern: bits)
        guard interval.isFinite else { return nil }
        return Date(timeIntervalSinceReferenceDate: interval)
    }
}
