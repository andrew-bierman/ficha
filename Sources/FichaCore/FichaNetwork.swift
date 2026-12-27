import Foundation

/// Hardened, size-bounded networking used by widget data fetching and AppIntent webhooks.
enum FichaNetwork {
    static let maxJSONBytes = 1_000_000
    static let maxImageBytes = 1_500_000
    static let maxResponseBytesForWebhook = 64_000
    static let maxWebhookBodyBytes = 8_192
    static let requestTimeout: TimeInterval = 8
    static let resourceTimeout: TimeInterval = 15

    /// Ephemeral session (no cookies/credential cache) with a hard total-time limit.
    /// Redirects to disallowed hosts are refused.
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = requestTimeout
        configuration.timeoutIntervalForResource = resourceTimeout
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.waitsForConnectivity = false
        return URLSession(configuration: configuration, delegate: RedirectGuard(), delegateQueue: nil)
    }()

    /// Performs `request`, returning the body only for 2xx responses no larger than `maxBytes`.
    /// The body is read incrementally so an oversized or endless response is aborted early.
    static func fetch(_ request: URLRequest, maxBytes: Int) async -> (data: Data, response: HTTPURLResponse)? {
        guard let url = request.url, FichaURLPolicy.isAllowedRemoteURL(url) else { return nil }
        do {
            let (bytes, response) = try await session.bytes(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return nil }
            if http.expectedContentLength > Int64(maxBytes) { return nil }

            var data = Data()
            for try await byte in bytes {
                data.append(byte)
                if data.count > maxBytes { return nil }
            }
            return (data, http)
        } catch {
            return nil
        }
    }

    /// Fire-and-forget webhook delivery. Returns `true` on a 2xx response. Invalid, non-https, or
    /// private-network URLs are rejected without making a request.
    @discardableResult
    static func sendWebhook(rawURL: String, method: String?, body: Data?) async -> Bool {
        guard let url = FichaURLPolicy.remoteURL(from: rawURL) else { return false }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: requestTimeout)
        let isGet = method?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() == "GET"
        request.httpMethod = isGet ? "GET" : "POST"
        if !isGet, let body, !body.isEmpty {
            request.httpBody = body.prefix(maxWebhookBodyBytes)
            let isJSON = (try? JSONSerialization.jsonObject(with: request.httpBody ?? Data(), options: [.fragmentsAllowed])) != nil
            request.setValue(isJSON ? "application/json" : "text/plain; charset=utf-8", forHTTPHeaderField: "Content-Type")
        }
        return await fetch(request, maxBytes: maxResponseBytesForWebhook) != nil
    }

    /// Builds the JSON body `{"key": <key>, "value": <bool>}` with proper escaping.
    static func toggleWebhookBody(key: String, value: Bool) -> Data? {
        try? JSONSerialization.data(withJSONObject: ["key": key, "value": value], options: [.sortedKeys])
    }

    private final class RedirectGuard: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
        func urlSession(
            _ session: URLSession,
            task: URLSessionTask,
            willPerformHTTPRedirection response: HTTPURLResponse,
            newRequest request: URLRequest,
            completionHandler: @escaping (URLRequest?) -> Void
        ) {
            if let target = request.url, FichaURLPolicy.isAllowedRemoteURL(target) {
                completionHandler(request)
            } else {
                completionHandler(nil)
            }
        }
    }
}
