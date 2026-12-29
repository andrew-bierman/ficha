import Foundation

/// Fetches JSON payloads and prefetches remote images for widgets
/// (since `AsyncImage` does not execute inside WidgetKit extensions).
public struct FichaDataFetcher: Sendable {
    /// Upper bound on distinct images prefetched per widget (WidgetKit extensions have a small memory budget).
    public static let maxPrefetchedImages = 12
    /// Upper bound on custom request headers forwarded to a data source.
    public static let maxHeaders = 10
    private static let forbiddenHeaders: Set<String> = ["host", "content-length", "connection", "transfer-encoding"]

    private let stateStore: FichaStateStore

    public init(stateStore: FichaStateStore = .shared) {
        self.stateStore = stateStore
    }

    /// Fetches JSON for `dataSource`, falling back to `sampleJSON`, and merges interactive `state` values.
    /// - Parameter allowNetwork: pass `false` (e.g. for widget-gallery previews) to use only `sampleJSON`.
    public func fetchData(for dataSource: WidgetDataSource?, allowNetwork: Bool = true) async -> [String: Any] {
        var payload: [String: Any] = [:]

        if let dataSource {
            if allowNetwork, let url = dataSource.url.flatMap(FichaURLPolicy.remoteURL(from:)) {
                var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: FichaNetwork.requestTimeout)
                for (key, value) in (dataSource.headers ?? [:]).prefix(Self.maxHeaders) {
                    let name = key.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !name.isEmpty, !Self.forbiddenHeaders.contains(name.lowercased()) else { continue }
                    request.setValue(value, forHTTPHeaderField: name)
                }
                if let result = await FichaNetwork.fetch(request, maxBytes: FichaNetwork.maxJSONBytes),
                   let dict = try? JSONSerialization.jsonObject(with: result.data) as? [String: Any] {
                    payload = dict
                }
            }

            if payload.isEmpty,
               let sample = dataSource.sampleJSON,
               let data = sample.data(using: .utf8),
               let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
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

    /// Fetches both JSON data and any remote images referenced by `image` nodes in `document`.
    public func fetchWidgetPayload(
        for document: WidgetDocument,
        allowNetwork: Bool = true
    ) async -> (data: [String: Any], images: [String: Data]) {
        let data = await fetchData(for: document.dataSource, allowNetwork: allowNetwork)
        var images: [String: Data] = [:]
        if allowNetwork {
            images = await prefetchImages(for: document, data: data)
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

        // Deterministic order, bounded count, https-only, no private hosts.
        let allowed = urls.sorted().compactMap { raw -> (String, URL)? in
            FichaURLPolicy.remoteURL(from: raw).map { (raw, $0) }
        }.prefix(Self.maxPrefetchedImages)
        guard !allowed.isEmpty else { return [:] }

        return await withTaskGroup(of: (String, Data?).self, returning: [String: Data].self) { group in
            for (urlString, url) in allowed {
                group.addTask {
                    let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: FichaNetwork.requestTimeout)
                    guard let result = await FichaNetwork.fetch(request, maxBytes: FichaNetwork.maxImageBytes),
                          !result.data.isEmpty else {
                        return (urlString, nil)
                    }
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
