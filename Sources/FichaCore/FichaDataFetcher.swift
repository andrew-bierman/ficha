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
        if let headers, !headers.isEmpty {
            // Sorted so the forwarded subset, and with it the cache key, is the same on every reload.
            let entries = headers.count == 1 ? Array(headers) : headers.sorted(by: { $0.key < $1.key })
            for (key, value) in entries.prefix(Self.maxHeaders) {
                let name = key.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty, !Self.forbiddenHeaders.contains(name.lowercased()) else { continue }
                request.setValue(value, forHTTPHeaderField: name)
            }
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
    /// - Parameters:
    ///   - document: The widget document to fetch payload data and images for.
    ///   - family: When provided (e.g. inside WidgetKit), restricts image prefetching to that family's
    ///     resolved layout instead of downloading images from unused family overrides.
    ///   - allowNetwork: Pass `false` for offline/preview snapshots using bundled `sampleJSON` only.
    public func fetchWidgetPayload(
        for document: WidgetDocument,
        family: WidgetFamilyKind? = nil,
        allowNetwork: Bool = true
    ) async -> (data: [String: Any], images: [String: Data]) {
        guard allowNetwork else {
            let data = await fetchData(for: document.dataSource, allowNetwork: false)
            return (data, [:])
        }

        let classified = Self.classifyImageURLs(for: document, family: family)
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
        var alreadyFetched: Set<String> = []
        alreadyFetched.reserveCapacity(allowedStatic.count)
        for (raw, _) in allowedStatic {
            alreadyFetched.insert(raw)
        }
        var dynamicURLs: Set<String> = []
        for raw in classified.templatedRawURLs {
            let resolved = engine.render(raw, data: data).trimmingCharacters(in: .whitespacesAndNewlines)
            if !resolved.isEmpty,
               resolved != "—",
               !alreadyFetched.contains(resolved),
               resolved.contains("://") {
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

    /// Prefetches all remote `image` node URLs across `root` and `familyLayouts` (or only `family`'s resolved layout when specified).
    public func prefetchImages(
        for document: WidgetDocument,
        data: [String: Any],
        family: WidgetFamilyKind? = nil
    ) async -> [String: Data] {
        let engine = FichaTemplateEngine()
        var urls: Set<String> = []
        if let family {
            collectImageURLs(from: document.resolvedRoot(for: family), engine: engine, data: data, into: &urls)
        } else {
            collectImageURLs(from: document.root, engine: engine, data: data, into: &urls)
            if let familyLayouts = document.familyLayouts {
                for layout in familyLayouts.values {
                    collectImageURLs(from: layout, engine: engine, data: data, into: &urls)
                }
            }
        }

        let allowed = Self.allowedImageTargets(from: urls, limit: Self.maxPrefetchedImages)
        return await fetchImageTargets(allowed)
    }

    /// Separates literal `imageURL` values from template expressions (`{{...}}`) across `root` and `familyLayouts`,
    /// or only the resolved layout for `family` when specified.
    static func classifyImageURLs(
        for document: WidgetDocument,
        family: WidgetFamilyKind? = nil
    ) -> (staticURLs: Set<String>, templatedRawURLs: [String]) {
        var staticURLs: Set<String> = []
        var templatedRawURLs: [String] = []
        var seenTemplated: Set<String> = []

        func visit(_ node: WidgetNode) {
            if node.type == .image, let raw = node.imageURL?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
                if raw.contains("{{") {
                    if seenTemplated.insert(raw).inserted {
                        templatedRawURLs.append(raw)
                    }
                } else if raw != "—", raw.contains("://") {
                    staticURLs.insert(raw)
                }
            }
            if let children = node.children {
                for child in children {
                    visit(child)
                }
            }
        }

        if let family {
            visit(document.resolvedRoot(for: family))
        } else {
            visit(document.root)
            if let familyLayouts = document.familyLayouts {
                for layout in familyLayouts.values {
                    visit(layout)
                }
            }
        }
        return (staticURLs, templatedRawURLs)
    }

    private static func allowedImageTargets(from urls: Set<String>, limit: Int) -> [(String, URL)] {
        guard limit > 0, !urls.isEmpty else { return [] }
        // Deterministic order, bounded count, https-only, no private hosts.
        let ordered = urls.count == 1 ? Array(urls) : urls.sorted()
        var targets: [(String, URL)] = []
        targets.reserveCapacity(min(limit, ordered.count))
        for raw in ordered {
            if let url = FichaURLPolicy.remoteURL(from: raw) {
                targets.append((raw, url))
                if targets.count == limit {
                    break
                }
            }
        }
        return targets
    }

    /// Downloads `targets` concurrently, using the last successful download for any that fail.
    private func fetchImageTargets(_ targets: [(String, URL)]) async -> [String: Data] {
        guard !targets.isEmpty else { return [:] }
        let makeConfiguration = configurationFactory
        let payloadCache = self.payloadCache

        let (images, storedAny) = await withTaskGroup(of: (String, Data?, Bool).self, returning: ([String: Data], Bool).self) { group in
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
                        return (urlString, cached, false)
                    }
                    payloadCache?.store(result.data, for: cacheKey)
                    return (urlString, result.data, true)
                }
            }

            var result: [String: Data] = [:]
            result.reserveCapacity(targets.count)
            var stored = false
            for await (key, imageData, didStore) in group {
                if didStore { stored = true }
                if let imageData {
                    result[key] = imageData
                }
            }
            return (result, stored)
        }

        if storedAny {
            payloadCache?.prune()
        }
        return images
    }

    private func collectImageURLs(
        from node: WidgetNode,
        engine: FichaTemplateEngine,
        data: [String: Any],
        into urls: inout Set<String>
    ) {
        if node.type == .image, let raw = node.imageURL, !raw.isEmpty {
            let resolved = engine.render(raw, data: data).trimmingCharacters(in: .whitespacesAndNewlines)
            if !resolved.isEmpty, resolved != "—", resolved.contains("://") {
                urls.insert(resolved)
            }
        }
        if let children = node.children {
            for child in children {
                collectImageURLs(from: child, engine: engine, data: data, into: &urls)
            }
        }
    }
}
