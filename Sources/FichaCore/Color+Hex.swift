import SwiftUI

public extension Color {
    /// Initializes a `Color` from a hex string (`#RGB`, `#RRGGBB`, or `#RRGGBBAA`; the leading `#` is optional).
    init?(hex: String) {
        guard let c = Self.hexComponents(hex) else { return nil }
        self.init(.sRGB, red: c.red, green: c.green, blue: c.blue, opacity: c.alpha)
    }

    /// Strictly parses `#RGB`, `#RRGGBB`, or `#RRGGBBAA` (leading `#` optional) into 0...1 components.
    /// Rejects stray characters, embedded `#`, `0x` prefixes, and non-ASCII digits without heap allocations.
    static func hexComponents(_ hex: String) -> (red: Double, green: Double, blue: Double, alpha: Double)? {
        let trimmed = trimWhitespace(Substring(hex))
        let body = trimmed.first == "#" ? trimmed.dropFirst() : trimmed
        return parseHexBody(body)
    }

    /// Validates whether a string is a supported hex color (`#RGB`, `#RRGGBB`, or `#RRGGBBAA`). The `#` is required.
    static func isValidHex(_ hex: String) -> Bool {
        let trimmed = trimWhitespace(Substring(hex))
        guard trimmed.first == "#" else { return false }
        return parseHexBody(trimmed.dropFirst()) != nil
    }

    /// Converts a `Color` to `#RRGGBB` hex string when possible.
    func toHexString() -> String {
        #if canImport(UIKit)
        let uiColor = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard uiColor.getRed(&r, green: &g, blue: &b, alpha: &a) else {
            return "#0A84FF"
        }
        return String(format: "#%02X%02X%02X", Int(round(r * 255)), Int(round(g * 255)), Int(round(b * 255)))
        #elseif canImport(AppKit)
        let nsColor = NSColor(self).usingColorSpace(.sRGB) ?? NSColor.controlAccentColor
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        nsColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(round(r * 255)), Int(round(g * 255)), Int(round(b * 255)))
        #else
        return "#0A84FF"
        #endif
    }

    private static func parseHexBody(_ body: Substring) -> (red: Double, green: Double, blue: Double, alpha: Double)? {
        let utf8 = body.utf8
        let count = utf8.count
        guard count == 3 || count == 6 || count == 8 else { return nil }

        var iter = utf8.makeIterator()
        if count == 3 {
            guard let n0 = iter.next().flatMap(hexNibble),
                  let n1 = iter.next().flatMap(hexNibble),
                  let n2 = iter.next().flatMap(hexNibble) else {
                return nil
            }
            return (Double(n0) / 15.0, Double(n1) / 15.0, Double(n2) / 15.0, 1.0)
        }

        guard let r0 = iter.next().flatMap(hexNibble),
              let r1 = iter.next().flatMap(hexNibble),
              let g0 = iter.next().flatMap(hexNibble),
              let g1 = iter.next().flatMap(hexNibble),
              let b0 = iter.next().flatMap(hexNibble),
              let b1 = iter.next().flatMap(hexNibble) else {
            return nil
        }

        let red = Double((r0 << 4) | r1) / 255.0
        let green = Double((g0 << 4) | g1) / 255.0
        let blue = Double((b0 << 4) | b1) / 255.0

        if count == 6 {
            return (red, green, blue, 1.0)
        }

        guard let a0 = iter.next().flatMap(hexNibble),
              let a1 = iter.next().flatMap(hexNibble) else {
            return nil
        }
        return (red, green, blue, Double((a0 << 4) | a1) / 255.0)
    }

    @inline(__always)
    private static func hexNibble(_ byte: UInt8) -> UInt8? {
        switch byte {
        case 0x30...0x39: byte &- 0x30       // '0'...'9'
        case 0x61...0x66: byte &- 0x61 &+ 10 // 'a'...'f'
        case 0x41...0x46: byte &- 0x41 &+ 10 // 'A'...'F'
        default: nil
        }
    }

    private static func trimWhitespace(_ slice: Substring) -> Substring {
        var start = slice.startIndex
        while start < slice.endIndex, slice[start].isWhitespace || slice[start].isNewline {
            start = slice.index(after: start)
        }
        var end = slice.endIndex
        while end > start {
            let prev = slice.index(before: end)
            if !slice[prev].isWhitespace && !slice[prev].isNewline { break }
            end = prev
        }
        return slice[start..<end]
    }
}
