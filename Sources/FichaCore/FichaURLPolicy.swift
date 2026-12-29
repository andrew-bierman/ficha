import Foundation

/// Central URL safety rules shared by the validator, the data fetcher, and AppIntents.
///
/// Widget specs are untrusted (they can be imported from the clipboard), so any URL the
/// runtime will *request* (data sources, webhooks, images) must be `https` and must not
/// point at loopback, link-local, or private-network hosts (SSRF / LAN probing).
/// URLs that are only *opened* (deep links via `widgetURL`/`url`) may use custom app schemes
/// but never script-like or local-file schemes.
public enum FichaURLPolicy {
    /// Schemes that must never be opened from a widget spec.
    static let blockedLinkSchemes: Set<String> = ["javascript", "data", "file", "blob", "vbscript", "about"]

    /// Returns `true` when `url` is safe to open as a deep link / `Link` destination.
    public static func isAllowedLinkURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased(), !scheme.isEmpty else { return false }
        return !blockedLinkSchemes.contains(scheme)
    }

    /// Returns `true` when `url` is safe for the runtime to request over the network.
    public static func isAllowedRemoteURL(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https",
              url.user == nil, url.password == nil,
              let host = url.host?.lowercased(), !host.isEmpty else {
            return false
        }
        return !isPrivateOrLocalHost(host)
    }

    /// Parses `raw` (trimmed) and applies `isAllowedRemoteURL`.
    public static func remoteURL(from raw: String) -> URL? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let url = URL(string: trimmed), isAllowedRemoteURL(url) else { return nil }
        return url
    }

    /// Detects `localhost`, `.local`/`.internal` names and private/loopback/link-local IP literals.
    static func isPrivateOrLocalHost(_ host: String) -> Bool {
        let host = host.hasSuffix(".") ? String(host.dropLast()) : host
        if host == "localhost" || host.hasSuffix(".localhost") || host.hasSuffix(".local") || host.hasSuffix(".internal") {
            return true
        }
        if host.contains(":") {
            return isPrivateIPv6(host)
        }
        if let octets = parseIPv4(host) {
            return isPrivateIPv4(octets)
        }
        return false
    }

    private static func parseIPv4(_ host: String) -> [Int]? {
        let parts = host.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return nil }
        var octets: [Int] = []
        for part in parts {
            guard !part.isEmpty, part.utf8.allSatisfy({ $0 >= 48 && $0 <= 57 }), let value = Int(part), value <= 255 else {
                return nil
            }
            octets.append(value)
        }
        return octets
    }

    private static func isPrivateIPv4(_ o: [Int]) -> Bool {
        switch (o[0], o[1]) {
        case (0, _), (10, _), (127, _): return true
        case (169, 254): return true
        case (172, 16...31): return true
        case (192, 168): return true
        case (100, 64...127): return true // CGNAT
        default: return o[0] >= 224 // multicast / reserved
        }
    }

    private static func isPrivateIPv6(_ host: String) -> Bool {
        var h = host.trimmingCharacters(in: CharacterSet(charactersIn: "[]"))
        if let zoneIndex = h.firstIndex(of: "%") {
            h = String(h[..<zoneIndex])
        }
        if h == "::" || h == "::1" { return true }
        if h.hasPrefix("ff") { return true } // ff00::/8 multicast
        if h.hasPrefix("fe8") || h.hasPrefix("fe9") || h.hasPrefix("fea") || h.hasPrefix("feb") { return true } // fe80::/10
        if h.hasPrefix("fc") || h.hasPrefix("fd") { return true } // fc00::/7 unique local
        if h.hasPrefix("::ffff:") {
            let tail = String(h.dropFirst("::ffff:".count))
            if let octets = parseIPv4(tail) { return isPrivateIPv4(octets) }
            return true // hex-form mapped address: be conservative
        }
        if let mappedRange = h.range(of: ":ffff:") {
            let prefix = h[..<mappedRange.lowerBound]
            if prefix.split(separator: ":").allSatisfy({ $0.allSatisfy { $0 == "0" } }) {
                let tail = String(h[mappedRange.upperBound...])
                if let octets = parseIPv4(tail) { return isPrivateIPv4(octets) }
                return true
            }
        }
        let groups = h.split(separator: ":", omittingEmptySubsequences: false)
        if groups.count == 8,
           groups.dropLast().allSatisfy({ !$0.isEmpty && $0.allSatisfy { $0 == "0" } }),
           let last = groups.last,
           (last == "0" || last == "0000" || last == "1" || last == "0001") {
            return true // uncompressed :: or ::1
        }
        return false
    }
}
