import Foundation

/// Fetches JSON payloads and prefetches remote images for widgets
/// (since `AsyncImage` does not execute inside WidgetKit extensions).
public struct FichaDataFetcher: Sendable {
    /// Upper bound on distinct images prefetched per widget (WidgetKit extensions have a small memory budget).
    public static let maxPrefetchedImages = 12
    /// Upper bound on custom request headers forwarded to a data source.
    public static let maxHeaders = 10
    private static let forbiddenHeaders: Set<String> = ["host", "content-length", "connection", "transfer-encoding"]

    /// Top-level payload key holding `fetchedAt` (ISO-8601) and `stale` for remote data, e.g. `{{ficha.fetchedAt}}`.
    static let freshnessKey = "ficha"

    /// Statuses that refuse this request (credentials revoked, resource gone), as opposed to a service that is
    /// unwell or unreachable. The last successful response is not served for these.
    private static let refusedStatuses: Set<Int> = [401, 403, 404, 410]

    private let stateStore: FichaStateStore
    private let payloadCache: FichaPayloadCache?
    private let configurationFactory: (@Sendable () -> URLSessionConfiguration)?

    public init(stateStore: FichaStateStore = .shared) {
        self.stateStore = stateStore
        self.payloadCache = FichaPayloadCache.shared
        self.configurationFactory = nil
    }

    init(
        stateStore: FichaStateStore = .shared,
        payloadCache: FichaPayloadCache? = nil,
        configurationFactory: (@Sendable () -> URLSessionConfiguration)?
    ) {
        self.stateStore = stateStore
        self.payloadCache = payloadCache
        self.configurationFactory = configurationFactory
    }

    /// Fetches JSON for `dataSource`, falling back to `sampleJSON`, and merges interactive `state` values.
    /// Remote payloads also carry a `ficha` object with `fetchedAt` and `stale`, unless the response defines that key.
    /// - Parameters:
    ///   - allowNetwork: pass `false` (e.g. for widget-gallery previews) to use only `sampleJSON`.
    ///   - allowStaleCache: pass `true` to use the last successful response before `sampleJSON` when the request
    ///     fails. Leave it `false` where the caller needs to see the failure (e.g. the in-app Test Fetch).
    public func fetchData(
        for dataSource: WidgetDataSource?,
        allowNetwork: Bool = true,
        allowStaleCache: Bool = false
    ) async -> [String: Any] {
        var payload: [String: Any] = [:]

        if let dataSource {
            if allowNetwork,
               let url = dataSource.url.flatMap(FichaURLPolicy.remoteURL(from:)),
               let remote = await fetchRemotePayload(url: url, headers: dataSource.headers, allowStaleCache: allowStaleCache) {
                payload = remote
            }

            if payload.isEmpty,
               let sample = dataSource.sampleJSON,
               let dict = Self.jsonObject(from: Data(sample.utf8)) {
                payload = dict
            }
        }

        let stateValues = stateStore.allValues()
        if !stateValues.isEmpty {
            var mergedState = (payload["state"] as? [String: Any]) ?? [:]
            for (key, value) in stateValues {
                mergedState[key] = value
            }
            payload["state"] = mergedState
        }

        return payload
    }

    /// Requests a JSON object and remembers it. When the request fails and `allowStaleCache` is set, returns the
    /// last remembered response for the same URL and headers instead.
    private func fetchRemotePayload(
        url: URL,
        headers: [String: String]?,
        allowStaleCache: Bool
    ) async -> [String: Any]? {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: FichaNetwork.requestTimeout)
        // Sorted so the forwarded subset, and with it the cache key, is the same on every reload.
        for (key, value) in (headers ?? [:]).sorted(by: { $0.key < $1.key }).prefix(Self.maxHeaders) {
            let name = key.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty, !Self.forbiddenHeaders.contains(name.lowercased()) else { continue }
            request.setValue(value, forHTTPHeaderField: name)
        }
        let cacheKey = FichaPayloadCache.jsonKey(url: url, headers: request.allHTTPHeaderFields ?? [:])

        let response = await FichaNetwork.perform(
            request,
            maxBytes: FichaNetwork.maxJSONBytes,
            configuration: configurationFactory?()
        )
        if let result = response.result,
           let payload = Self.jsonObject(from: result.data) {
            let now = Date()
            payloadCache?.store(result.data, for: cacheKey, now: now)
            payloadCache?.prune(now: now)
            return Self.addingFreshness(to: payload, fetchedAt: now, stale: false)
        }

        guard allowStaleCache,
              !Self.isRefusal(response.status),
              let entry = payloadCache?.load(key: cacheKey),
              let payload = Self.jsonObject(from: entry.data) else {
            return nil
        }
        return Self.addingFreshness(to: payload, fetchedAt: entry.storedAt, stale: true)
    }

    private static func isRefusal(_ status: Int?) -> Bool {
        status.map(refusedStatuses.contains) ?? false
    }

    private static func jsonObject(from data: Data) -> [String: Any]? {
        try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }

    /// An empty payload stays empty so it still falls back to `sampleJSON`.
    private static func addingFreshness(to payload: [String: Any], fetchedAt: Date, stale: Bool) -> [String: Any] {
        guard !payload.isEmpty, payload[freshnessKey] == nil else { return payload }
        var payload = payload
        payload[freshnessKey] = ["fetchedAt": fetchedAt.ISO8601Format(), "stale": stale] as [String: Any]
        return payload
    }

    /// Fetches both JSON data and any remote images referenced by `image` nodes in `document`.
    /// Static image URLs (without `{{...}}` templates) are prefetched concurrently with JSON data
    /// to cut end-to-end timeline refresh latency. Failed requests fall back to the last successful response.
    public func fetchWidgetPayload(
        for document: WidgetDocument,
        allowNetwork: Bool = true
    ) async -> (data: [String: Any], images: [String: Data]) {
        guard allowNetwork else {
            let data = await fetchData(for: document.dataSource, allowNetwork: false)
            return (data, [:])
        }

        let classified = Self.classifyImageURLs(for: document)
        let allowedStatic = Self.allowedImageTargets(from: classified.staticURLs, limit: Self.maxPrefetchedImages)

        async let staticImages = fetchImageTargets(allowedStatic)
        let data = await fetchData(for: document.dataSource, allowNetwork: true, allowStaleCache: true)
        var images = await staticImages

        guard !classified.templatedRawURLs.isEmpty else {
            return (data, images)
        }

        let remainingBudget = Self.maxPrefetchedImages - allowedStatic.count
        guard remainingBudget > 0 else {
            return (data, images)
        }

        let engine = FichaTemplateEngine()
        let alreadyFetched = Set(allowedStatic.map(\.0))
        var dynamicURLs: Set<String> = []
        for raw in classified.templatedRawURLs {
            let resolved = engine.render(raw, data: data).trimmingCharacters(in: .whitespacesAndNewlines)
            if !resolved.isEmpty,
               resolved != "—",
               !alreadyFetched.contains(resolved),
               let url = URL(string: resolved),
               url.scheme != nil {
                dynamicURLs.insert(resolved)
            }
        }

        let allowedDynamic = Self.allowedImageTargets(from: dynamicURLs, limit: remainingBudget)
        if !allowedDynamic.isEmpty {
            let dynamicImages = await fetchImageTargets(allowedDynamic)
            for (key, value) in dynamicImages {
                images[key] = value
            }
        }

        return (data, images)
    }

    /// Prefetches all remote `image` node URLs across `root` and `familyLayouts`.
    public func prefetchImages(for document: WidgetDocument, data: [String: Any]) async -> [String: Data] {
        let engine = FichaTemplateEngine()
        var urls: Set<String> = []
        collectImageURLs(from: document.root, engine: engine, data: data, into: &urls)
        for layout in document.familyLayouts?.values ?? Dictionary<WidgetFamilyKind, WidgetNode>().values {
            collectImageURLs(from: layout, engine: engine, data: data, into: &urls)
        }

        let allowed = Self.allowedImageTargets(from: urls, limit: Self.maxPrefetchedImages)
        return await fetchImageTargets(allowed)
    }

    /// Separates literal `imageURL` values from template expressions (`{{...}}`) across `root` and `familyLayouts`.
    static func classifyImageURLs(for document: WidgetDocument) -> (staticURLs: Set<String>, templatedRawURLs: [String]) {
        var staticURLs: Set<String> = []
        var templatedRawURLs: [String] = []
        var seenTemplated: Set<String> = []

        func visit(_ node: WidgetNode) {
            if node.type == .image, let raw = node.imageURL?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
                if raw.contains("{{") {
                    if seenTemplated.insert(raw).inserted {
                        templatedRawURLs.append(raw)
                    }
                } else if raw != "—", let url = URL(string: raw), url.scheme != nil {
                    staticURLs.insert(raw)
                }
            }
            for child in node.children ?? [] {
                visit(child)
            }
        }

        visit(document.root)
        for layout in document.familyLayouts?.values ?? Dictionary<WidgetFamilyKind, WidgetNode>().values {
            visit(layout)
        }
        return (staticURLs, templatedRawURLs)
    }

    private static func allowedImageTargets(from urls: Set<String>, limit: Int) -> [(String, URL)] {
        guard limit > 0, !urls.isEmpty else { return [] }
        // Deterministic order, bounded count, https-only, no private hosts.
        return Array(
            urls.sorted().compactMap { raw -> (String, URL)? in
                FichaURLPolicy.remoteURL(from: raw).map { (raw, $0) }
            }.prefix(limit)
        )
    }

    /// Downloads `targets` concurrently, using the last successful download for any that fail.
    private func fetchImageTargets(_ targets: [(String, URL)]) async -> [String: Data] {
        guard !targets.isEmpty else { return [:] }
        let makeConfiguration = configurationFactory
        let payloadCache = self.payloadCache
        defer { payloadCache?.prune() }

        return await withTaskGroup(of: (String, Data?).self, returning: [String: Data].self) { group in
            for (urlString, url) in targets {
                group.addTask {
                    let cacheKey = FichaPayloadCache.imageKey(url: url)
                    let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: FichaNetwork.requestTimeout)
                    let response = await FichaNetwork.perform(
                        request,
                        maxBytes: FichaNetwork.maxImageBytes,
                        configuration: makeConfiguration?()
                    )
                    guard let result = response.result, !result.data.isEmpty else {
                        let cached = Self.isRefusal(response.status) ? nil : payloadCache?.load(key: cacheKey)?.data
                        return (urlString, cached)
                    }
                    payloadCache?.store(result.data, for: cacheKey)
                    return (urlString, result.data)
                }
            }

            var result: [String: Data] = [:]
            for await (key, imageData) in group {
                if let imageData {
                    result[key] = imageData
                }
            }
            return result
        }
    }

    private func collectImageURLs(
        from node: WidgetNode,
        engine: FichaTemplateEngine,
        data: [String: Any],
        into urls: inout Set<String>
    ) {
        if node.type == .image, let raw = node.imageURL, !raw.isEmpty {
            let resolved = engine.render(raw, data: data).trimmingCharacters(in: .whitespacesAndNewlines)
            if !resolved.isEmpty, resolved != "—", let url = URL(string: resolved), url.scheme != nil {
                urls.insert(resolved)
            }
        }
        for child in node.children ?? [] {
            collectImageURLs(from: child, engine: engine, data: data, into: &urls)
        }
    }
}
