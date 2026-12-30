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
    /// Redirects to disallowed hosts are refused and bodies are buffered in OS-sized chunks.
    private static let sessionDelegate = SessionDelegate()
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = requestTimeout
        configuration.timeoutIntervalForResource = resourceTimeout
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.waitsForConnectivity = false
        return URLSession(configuration: configuration, delegate: sessionDelegate, delegateQueue: nil)
    }()

    /// Performs `request`, returning the body only for 2xx responses no larger than `maxBytes`.
    /// Reads in OS-sized `Data` chunks (avoiding per-byte async iterator overhead) and cancels
    /// immediately on non-2xx status, oversized `Content-Length`, or exceeding `maxBytes`.
    static func fetch(_ request: URLRequest, maxBytes: Int, configuration: URLSessionConfiguration? = nil) async -> (data: Data, response: HTTPURLResponse)? {
        await perform(request, maxBytes: maxBytes, configuration: configuration).result
    }

    /// `fetch`, also reporting the HTTP status the server answered with, or `nil` when it never answered.
    static func perform(
        _ request: URLRequest,
        maxBytes: Int,
        configuration: URLSessionConfiguration? = nil
    ) async -> (result: (data: Data, response: HTTPURLResponse)?, status: Int?) {
        guard let url = request.url, FichaURLPolicy.isAllowedRemoteURL(url) else { return (nil, nil) }
        let delegate: SessionDelegate
        let targetSession: URLSession
        if let configuration {
            delegate = SessionDelegate()
            targetSession = URLSession(configuration: configuration, delegate: delegate, delegateQueue: nil)
        } else {
            delegate = sessionDelegate
            targetSession = session
        }
        defer {
            if configuration != nil {
                targetSession.finishTasksAndInvalidate()
            }
        }
        let state = TransferState(maxBytes: maxBytes)
        let task = targetSession.dataTask(with: request)
        let result: (data: Data, response: HTTPURLResponse)? = await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                state.setContinuation(continuation)
                delegate.register(taskID: task.taskIdentifier, state: state)
                task.resume()
            }
        } onCancel: {
            task.cancel()
        }
        return (result, state.statusCode)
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

    private final class TransferState: @unchecked Sendable {
        private let lock = NSLock()
        private let maxBytes: Int
        private var continuation: CheckedContinuation<(data: Data, response: HTTPURLResponse)?, Never>?
        private var response: HTTPURLResponse?
        private var receivedStatus: Int?
        private var buffer = Data()
        private var finished = false

        init(maxBytes: Int) {
            self.maxBytes = maxBytes
        }

        func setContinuation(_ continuation: CheckedContinuation<(data: Data, response: HTTPURLResponse)?, Never>) {
            lock.lock()
            self.continuation = continuation
            lock.unlock()
        }

        var statusCode: Int? {
            lock.lock()
            defer { lock.unlock() }
            return receivedStatus
        }

        func acceptResponse(_ http: HTTPURLResponse) -> Bool {
            lock.lock()
            defer { lock.unlock() }
            receivedStatus = http.statusCode
            guard (200..<300).contains(http.statusCode), http.expectedContentLength <= Int64(maxBytes) else {
                return false
            }
            if http.expectedContentLength > 0 {
                buffer.reserveCapacity(min(Int(http.expectedContentLength), maxBytes))
            }
            response = http
            return true
        }

        func appendChunk(_ chunk: Data) -> Bool {
            lock.lock()
            defer { lock.unlock() }
            guard !finished, buffer.count + chunk.count <= maxBytes else {
                return false
            }
            buffer.append(chunk)
            return true
        }

        func finish(error: Error?) {
            lock.lock()
            guard !finished else {
                lock.unlock()
                return
            }
            finished = true
            let result: (data: Data, response: HTTPURLResponse)?
            if error == nil, let response, buffer.count <= maxBytes {
                result = (buffer, response)
            } else {
                result = nil
            }
            buffer = Data()
            let cont = continuation
            continuation = nil
            lock.unlock()
            cont?.resume(returning: result)
        }
    }

    private final class SessionDelegate: NSObject, URLSessionDataDelegate, @unchecked Sendable {
        private let lock = NSLock()
        private var transfers: [Int: TransferState] = [:]

        func register(taskID: Int, state: TransferState) {
            lock.lock()
            transfers[taskID] = state
            lock.unlock()
        }

        private func state(for taskID: Int) -> TransferState? {
            lock.lock()
            let state = transfers[taskID]
            lock.unlock()
            return state
        }

        private func removeState(for taskID: Int) -> TransferState? {
            lock.lock()
            let state = transfers.removeValue(forKey: taskID)
            lock.unlock()
            return state
        }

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

        func urlSession(
            _ session: URLSession,
            dataTask: URLSessionDataTask,
            didReceive response: URLResponse,
            completionHandler: @escaping (URLSession.ResponseDisposition) -> Void
        ) {
            guard let http = response as? HTTPURLResponse,
                  let state = state(for: dataTask.taskIdentifier),
                  state.acceptResponse(http) else {
                completionHandler(.cancel)
                return
            }
            completionHandler(.allow)
        }

        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
            guard let state = state(for: dataTask.taskIdentifier) else { return }
            if !state.appendChunk(data) {
                dataTask.cancel()
            }
        }

        func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
            removeState(for: task.taskIdentifier)?.finish(error: error)
        }
    }
}
