import SwiftUI

public extension Color {
    /// Initializes a `Color` from a hex string (`#RGB`, `#RRGGBB`, or `#RRGGBBAA`; the leading `#` is optional).
    init?(hex: String) {
        guard let c = Self.hexComponents(hex) else { return nil }
        self.init(.sRGB, red: c.red, green: c.green, blue: c.blue, opacity: c.alpha)
    }

    /// Strictly parses `#RGB`, `#RRGGBB`, or `#RRGGBBAA` (leading `#` optional) into 0...1 components.
    /// Rejects stray characters, embedded `#`, `0x` prefixes, and non-ASCII digits.
    static func hexComponents(_ hex: String) -> (red: Double, green: Double, blue: Double, alpha: Double)? {
        var body = Substring(hex.trimmingCharacters(in: .whitespacesAndNewlines))
        if body.hasPrefix("#") { body = body.dropFirst() }
        guard [3, 6, 8].contains(body.utf8.count) else { return nil }

        var nibbles: [UInt8] = []
        nibbles.reserveCapacity(8)
        for byte in body.utf8 {
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): nibbles.append(byte - UInt8(ascii: "0"))
            case UInt8(ascii: "a")...UInt8(ascii: "f"): nibbles.append(byte - UInt8(ascii: "a") + 10)
            case UInt8(ascii: "A")...UInt8(ascii: "F"): nibbles.append(byte - UInt8(ascii: "A") + 10)
            default: return nil
            }
        }

        func channel(_ index: Int, short: Bool) -> Double {
            if short { return Double(nibbles[index]) / 15.0 }
            return Double(nibbles[index * 2] << 4 | nibbles[index * 2 + 1]) / 255.0
        }

        switch nibbles.count {
        case 3:
            return (channel(0, short: true), channel(1, short: true), channel(2, short: true), 1.0)
        case 6:
            return (channel(0, short: false), channel(1, short: false), channel(2, short: false), 1.0)
        default:
            return (channel(0, short: false), channel(1, short: false), channel(2, short: false), channel(3, short: false))
        }
    }

    /// Validates whether a string is a supported hex color (`#RGB`, `#RRGGBB`, or `#RRGGBBAA`). The `#` is required.
    static func isValidHex(_ hex: String) -> Bool {
        guard hex.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("#") else { return false }
        return hexComponents(hex) != nil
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
}
