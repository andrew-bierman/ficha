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
        guard let scheme = url.scheme, !scheme.isEmpty else { return false }
        return !isBlockedLinkScheme(scheme)
    }

    /// Returns `true` when `url` is safe for the runtime to request over the network.
    public static func isAllowedRemoteURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme, equalsASCII(scheme, "https"),
              url.user == nil, url.password == nil,
              let host = url.host, !host.isEmpty else {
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
        let stripped: Substring = host.hasSuffix(".") ? host.dropLast() : Substring(host)
        if equalsASCII(stripped, "localhost")
            || hasASCIISuffix(stripped, ".localhost")
            || hasASCIISuffix(stripped, ".local")
            || hasASCIISuffix(stripped, ".internal") {
            return true
        }
        if stripped.utf8.contains(0x3A) { // ':'
            return isPrivateIPv6(stripped)
        }
        if let octets = parseIPv4(stripped) {
            return isPrivateIPv4(octets)
        }
        return false
    }

    private static func isBlockedLinkScheme(_ scheme: String) -> Bool {
        switch scheme.utf8.count {
        case 4:
            return equalsASCII(scheme, "data") || equalsASCII(scheme, "file") || equalsASCII(scheme, "blob")
        case 5:
            return equalsASCII(scheme, "about")
        case 8:
            return equalsASCII(scheme, "vbscript")
        case 10:
            return equalsASCII(scheme, "javascript")
        default:
            return false
        }
    }

    private static func parseIPv4(_ host: Substring) -> (UInt8, UInt8, UInt8, UInt8)? {
        let utf8 = host.utf8
        guard utf8.count >= 7 && utf8.count <= 15 else { return nil }
        var o0: UInt8 = 0
        var o1: UInt8 = 0
        var o2: UInt8 = 0
        var o3: UInt8 = 0
        var partIndex = 0
        var value = 0
        var digits = 0

        for byte in utf8 {
            if byte == 0x2E { // '.'
                guard digits > 0, value <= 255, partIndex < 3 else { return nil }
                switch partIndex {
                case 0: o0 = UInt8(value)
                case 1: o1 = UInt8(value)
                case 2: o2 = UInt8(value)
                default: return nil
                }
                partIndex += 1
                value = 0
                digits = 0
            } else if byte >= 0x30 && byte <= 0x39 {
                digits += 1
                if digits > 3 { return nil }
                value = value * 10 + Int(byte - 0x30)
            } else {
                return nil
            }
        }
        guard partIndex == 3, digits > 0, value <= 255 else { return nil }
        o3 = UInt8(value)
        return (o0, o1, o2, o3)
    }

    private static func isPrivateIPv4(_ o: (UInt8, UInt8, UInt8, UInt8)) -> Bool {
        switch (o.0, o.1) {
        case (0, _), (10, _), (127, _): return true
        case (169, 254): return true
        case (172, 16...31): return true
        case (192, 168): return true
        case (100, 64...127): return true // CGNAT
        default: return o.0 >= 224 // multicast / reserved
        }
    }

    private static func isPrivateIPv6(_ host: Substring) -> Bool {
        var h = host
        while h.first == "[" { h = h.dropFirst() }
        while h.last == "]" { h = h.dropLast() }
        if let zoneIndex = h.firstIndex(of: "%") {
            h = h[..<zoneIndex]
        }
        if h == "::" || h == "::1" { return true }
        if hasASCIIPrefix(h, "ff") { return true } // ff00::/8 multicast
        if hasASCIIPrefix(h, "fe8") || hasASCIIPrefix(h, "fe9") || hasASCIIPrefix(h, "fea") || hasASCIIPrefix(h, "feb") {
            return true // fe80::/10 link-local
        }
        if hasASCIIPrefix(h, "fc") || hasASCIIPrefix(h, "fd") { return true } // fc00::/7 unique local
        if hasASCIIPrefix(h, "::ffff:") {
            let tail = h.dropFirst(7)
            if let octets = parseIPv4(tail) { return isPrivateIPv4(octets) }
            return true // hex-form mapped address: be conservative
        }
        if let mappedRange = rangeOfASCIIMappedPrefix(in: h) {
            let prefix = h[..<mappedRange.lowerBound]
            if prefix.split(separator: ":").allSatisfy({ $0.utf8.allSatisfy { $0 == 0x30 } }) {
                let tail = h[mappedRange.upperBound...]
                if let octets = parseIPv4(tail) { return isPrivateIPv4(octets) }
                return true
            }
        }
        let groups = h.split(separator: ":", omittingEmptySubsequences: false)
        if groups.count == 8,
           groups.dropLast().allSatisfy({ !$0.isEmpty && $0.utf8.allSatisfy { $0 == 0x30 } }),
           let last = groups.last,
           (last == "0" || last == "0000" || last == "1" || last == "0001") {
            return true // uncompressed :: or ::1
        }
        return false
    }

    private static func rangeOfASCIIMappedPrefix(in slice: Substring) -> Range<String.Index>? {
        let utf8 = slice.utf8
        guard utf8.count >= 6 else { return nil }
        var idx = utf8.startIndex
        while idx < utf8.endIndex {
            if utf8[idx] == 0x3A { // ':'
                let i1 = utf8.index(after: idx)
                if i1 < utf8.endIndex, asciiLowercase(utf8[i1]) == 0x66 {
                    let i2 = utf8.index(after: i1)
                    if i2 < utf8.endIndex, asciiLowercase(utf8[i2]) == 0x66 {
                        let i3 = utf8.index(after: i2)
                        if i3 < utf8.endIndex, asciiLowercase(utf8[i3]) == 0x66 {
                            let i4 = utf8.index(after: i3)
                            if i4 < utf8.endIndex, asciiLowercase(utf8[i4]) == 0x66 {
                                let i5 = utf8.index(after: i4)
                                if i5 < utf8.endIndex, utf8[i5] == 0x3A {
                                    return idx..<utf8.index(after: i5)
                                }
                            }
                        }
                    }
                }
            }
            utf8.formIndex(after: &idx)
        }
        return nil
    }

    private static func equalsASCII<S: StringProtocol>(_ value: S, _ lowerTarget: String) -> Bool {
        let vUTF8 = value.utf8
        let tUTF8 = lowerTarget.utf8
        guard vUTF8.count == tUTF8.count else { return false }
        var vi = vUTF8.startIndex
        var ti = tUTF8.startIndex
        while ti < tUTF8.endIndex {
            if asciiLowercase(vUTF8[vi]) != tUTF8[ti] { return false }
            vUTF8.formIndex(after: &vi)
            tUTF8.formIndex(after: &ti)
        }
        return true
    }

    private static func hasASCIIPrefix(_ value: Substring, _ lowerPrefix: String) -> Bool {
        let vUTF8 = value.utf8
        let pUTF8 = lowerPrefix.utf8
        guard vUTF8.count >= pUTF8.count else { return false }
        var vi = vUTF8.startIndex
        var pi = pUTF8.startIndex
        while pi < pUTF8.endIndex {
            if asciiLowercase(vUTF8[vi]) != pUTF8[pi] { return false }
            vUTF8.formIndex(after: &vi)
            pUTF8.formIndex(after: &pi)
        }
        return true
    }

    private static func hasASCIISuffix(_ value: Substring, _ lowerSuffix: String) -> Bool {
        let vUTF8 = value.utf8
        let sUTF8 = lowerSuffix.utf8
        guard vUTF8.count >= sUTF8.count else { return false }
        var vi = vUTF8.endIndex
        var si = sUTF8.endIndex
        while si > sUTF8.startIndex {
            vUTF8.formIndex(before: &vi)
            sUTF8.formIndex(before: &si)
            if asciiLowercase(vUTF8[vi]) != sUTF8[si] { return false }
        }
        return true
    }

    @inline(__always)
    private static func asciiLowercase(_ byte: UInt8) -> UInt8 {
        (byte >= 0x41 && byte <= 0x5A) ? (byte &+ 32) : byte
    }
}
