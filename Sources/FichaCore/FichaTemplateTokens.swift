import Foundation

/// Logical grouping of built-in `FichaTemplateEngine` tokens for menus and documentation.
public enum FichaTemplateTokenCategory: String, CaseIterable, Identifiable, Sendable, Hashable {
    case clock
    case calendar
    case progress
    case countdown

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .clock: "Time & Greeting"
        case .calendar: "Calendar"
        case .progress: "Progress & Percent"
        case .countdown: "Countdowns"
        }
    }

    public var systemImage: String {
        switch self {
        case .clock: "clock"
        case .calendar: "calendar"
        case .progress: "chart.bar.fill"
        case .countdown: "hourglass"
        }
    }
}

/// Metadata for a built-in template token supported by `FichaTemplateEngine`.
public struct FichaTemplateToken: Identifiable, Equatable, Hashable, Sendable {
    public let token: String
    public let category: FichaTemplateTokenCategory
    public let summary: String

    public var id: String { token }
    public var syntax: String { "{{\(token)}}" }

    public init(token: String, category: FichaTemplateTokenCategory, summary: String) {
        self.token = token
        self.category = category
        self.summary = summary
    }
}

/// Single source of truth for built-in template tokens and JSON/state key discovery used by
/// the visual widget builder and template token picker.
public enum FichaTemplateTokens {
    /// All built-in tokens resolved by `FichaTemplateEngine` (`resolveBuiltIn`).
    public static let builtIn: [FichaTemplateToken] = [
        FichaTemplateToken(token: "date.time", category: .clock, summary: "24-hour clock (HH:mm)"),
        FichaTemplateToken(token: "date.time12", category: .clock, summary: "12-hour clock (h:mm a)"),
        FichaTemplateToken(token: "date.greeting", category: .clock, summary: "Time-of-day greeting"),
        FichaTemplateToken(token: "date.day", category: .calendar, summary: "Day of month"),
        FichaTemplateToken(token: "date.weekday", category: .calendar, summary: "Full weekday name"),
        FichaTemplateToken(token: "date.weekdayShort", category: .calendar, summary: "Short weekday name"),
        FichaTemplateToken(token: "date.short", category: .calendar, summary: "Short month and day"),
        FichaTemplateToken(token: "date.month", category: .calendar, summary: "Full month name"),
        FichaTemplateToken(token: "date.year", category: .calendar, summary: "Four-digit year"),
        FichaTemplateToken(token: "date.iso", category: .calendar, summary: "ISO date (yyyy-MM-dd)"),
        FichaTemplateToken(token: "date.week", category: .calendar, summary: "ISO week number"),
        FichaTemplateToken(token: "date.quarter", category: .calendar, summary: "Calendar quarter (Q1...Q4)"),
        FichaTemplateToken(token: "date.timezone", category: .clock, summary: "Time zone abbreviation"),
        FichaTemplateToken(token: "time.Europe/London", category: .clock, summary: "Clock in another time zone"),
        FichaTemplateToken(token: "weekday.Asia/Tokyo", category: .calendar, summary: "Weekday in another time zone"),
        FichaTemplateToken(token: "date.quarterProgress", category: .progress, summary: "Quarter progress (0...1 for gauges)"),
        FichaTemplateToken(token: "date.dayProgress", category: .progress, summary: "Day progress (0...1 for gauges)"),
        FichaTemplateToken(token: "date.dayPercent", category: .progress, summary: "Day elapsed percent"),
        FichaTemplateToken(token: "date.monthProgress", category: .progress, summary: "Month progress (0...1 for gauges)"),
        FichaTemplateToken(token: "date.monthPercent", category: .progress, summary: "Month elapsed percent"),
        FichaTemplateToken(token: "date.yearProgress", category: .progress, summary: "Year progress (0...1 for gauges)"),
        FichaTemplateToken(token: "date.yearPercent", category: .progress, summary: "Year elapsed percent"),
        FichaTemplateToken(token: "countdown.2026-12-31", category: .countdown, summary: "Days until target ISO date")
    ]

    /// Raw token names in canonical menu order.
    public static var builtInTokenNames: [String] {
        builtIn.map(\.token)
    }

    /// Built-in tokens filtered to a single category.
    public static func tokens(in category: FichaTemplateTokenCategory) -> [FichaTemplateToken] {
        builtIn.filter { $0.category == category }
    }

    /// Flattens a JSON payload into dot-separated scalar key paths understood by `FichaTemplateEngine`.
    /// Excludes `state.*` keys (surfaced separately) and bounds traversal for large payloads.
    public static func flattenedKeys(
        from sampleJSON: String?,
        maxKeys: Int = 200,
        maxArrayItems: Int = 10,
        maxDepth: Int = 8
    ) -> [String] {
        guard let sampleJSON,
              let data = sampleJSON.data(using: .utf8),
              let root = try? JSONSerialization.jsonObject(with: data) else {
            return []
        }

        var keys: [String] = []

        func walk(_ value: Any, prefix: String, depth: Int) {
            guard keys.count < maxKeys, depth <= maxDepth else { return }

            if let dict = value as? [String: Any] {
                for key in dict.keys.sorted() {
                    guard keys.count < maxKeys else { return }
                    let path = prefix.isEmpty ? key : "\(prefix).\(key)"
                    if let nested = dict[key] as? [String: Any] {
                        walk(nested, prefix: path, depth: depth + 1)
                    } else if let array = dict[key] as? [Any] {
                        walk(array, prefix: path, depth: depth + 1)
                    } else {
                        keys.append(path)
                    }
                }
            } else if let array = value as? [Any] {
                for (index, element) in array.prefix(maxArrayItems).enumerated() {
                    guard keys.count < maxKeys else { return }
                    let path = prefix.isEmpty ? "\(index)" : "\(prefix).\(index)"
                    if element is [String: Any] || element is [Any] {
                        walk(element, prefix: path, depth: depth + 1)
                    } else {
                        keys.append(path)
                    }
                }
            }
        }

        walk(root, prefix: "", depth: 0)

        var seen = Set<String>()
        return keys.filter { key in
            if key.hasPrefix("state.") { return false }
            return seen.insert(key).inserted
        }
    }

    /// Combines live persisted state keys with any `"state": { ... }` keys found in `sampleJSON`.
    public static func stateKeys(
        from sampleJSON: String?,
        liveKeys: [String] = []
    ) -> [String] {
        var keys = Set(liveKeys)
        if let sampleJSON,
           let data = sampleJSON.data(using: .utf8),
           let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let state = root["state"] as? [String: Any] {
            keys.formUnion(state.keys)
        }
        if keys.isEmpty {
            return ["count", "enabled"]
        }
        return keys.sorted()
    }
}
