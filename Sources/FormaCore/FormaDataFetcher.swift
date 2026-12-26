import Foundation

/// Fetches JSON payloads for widgets with remote `WidgetDataSource` URLs,
/// falling back to `sampleJSON` when offline or when no URL is configured.
public struct FormaDataFetcher: Sendable {
    public init() {}

    public func fetchData(for dataSource: WidgetDataSource?) async -> [String: Any] {
        guard let dataSource else { return [:] }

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
                return dict
            }
        }

        if let sample = dataSource.sampleJSON,
           let data = sample.data(using: .utf8),
           let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            return dict
        }

        return [:]
    }
}
