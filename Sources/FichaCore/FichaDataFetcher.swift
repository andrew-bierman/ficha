import Foundation

/// Fetches JSON payloads and prefetches remote images for widgets
/// (since `AsyncImage` does not execute inside WidgetKit extensions).
public struct FichaDataFetcher: Sendable {
    public init() {}

    /// Fetches JSON for `dataSource`, falling back to `sampleJSON`, and merges interactive `state` values.
    public func fetchData(for dataSource: WidgetDataSource?) async -> [String: Any] {
        var payload: [String: Any] = [:]

        if let dataSource {
            if let urlString = dataSource.url?.trimmingCharacters(in: .whitespacesAndNewlines),
               !urlString.isEmpty,
               let url = URL(string: urlString) {
                var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 8)
                for (key, value) in dataSource.headers ?? [:] {
                    request.setValue(value, forHTTPHeaderField: key)
                }
                if let (data, response) = try? await URLSession.shared.data(for: request),
                   let http = response as? HTTPURLResponse,
                   (200..<300).contains(http.statusCode),
                   let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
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

        let stateValues = FichaStateStore.shared.allValues()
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
    public func fetchWidgetPayload(for document: WidgetDocument) async -> (data: [String: Any], images: [String: Data]) {
        let data = await fetchData(for: document.dataSource)
        let images = await prefetchImages(for: document, data: data)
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

        guard !urls.isEmpty else { return [:] }

        return await withTaskGroup(of: (String, Data?).self, returning: [String: Data].self) { group in
            for urlString in urls {
                group.addTask {
                    guard let url = URL(string: urlString) else { return (urlString, nil) }
                    let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 8)
                    guard let (data, response) = try? await URLSession.shared.data(for: request),
                          let http = response as? HTTPURLResponse,
                          (200..<300).contains(http.statusCode),
                          !data.isEmpty else {
                        return (urlString, nil)
                    }
                    return (urlString, data)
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
