import Foundation

/// Evaluates `{{key.path}}` and built-in `{{date.*}}` template tokens against JSON payloads.
public struct FichaTemplateEngine: Sendable {
    public init() {}

    /// Renders `template` using raw JSON `Data` if provided.
    public func render(_ template: String, jsonData: Data?, now: Date = Date()) -> String {
        let dictionary: [String: Any]
        if let jsonData,
           let parsed = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
            dictionary = parsed
        } else {
            dictionary = [:]
        }
        return render(template, data: dictionary, now: now)
    }

    /// Renders `template` using a decoded JSON dictionary and current `Date`.
    public func render(_ template: String, data: [String: Any] = [:], now: Date = Date()) -> String {
        guard template.contains("{{") else { return template }

        var output = ""
        var searchStart = template.startIndex

        while let openRange = template.range(of: "{{", range: searchStart..<template.endIndex) {
            output.append(contentsOf: template[searchStart..<openRange.lowerBound])

            guard let closeRange = template.range(of: "}}", range: openRange.upperBound..<template.endIndex) else {
                output.append(contentsOf: template[openRange.lowerBound..<template.endIndex])
                return output
            }

            let rawToken = String(template[openRange.upperBound..<closeRange.lowerBound])
                .trimmingCharacters(in: .whitespacesAndNewlines)

            let resolved = resolveToken(rawToken, data: data, now: now)
            output.append(resolved)
            searchStart = closeRange.upperBound
        }

        output.append(contentsOf: template[searchStart..<template.endIndex])
        return output
    }

    /// Resolves a numeric array from `data` using a dot-separated key path (for sparklines & charts).
    public func resolveDoubleArray(keyPath: String, data: [String: Any]) -> [Double]? {
        guard let raw = lookup(keyPath: keyPath, in: data) else { return nil }
        if let doubles = raw as? [Double] { return doubles }
        if let numbers = raw as? [NSNumber] { return numbers.map { $0.doubleValue } }
        if let ints = raw as? [Int] { return ints.map(Double.init) }
        return nil
    }

    /// Resolves a string array from `data` using a dot-separated key path (for chart axis labels).
    public func resolveStringArray(keyPath: String, data: [String: Any]) -> [String]? {
        guard let raw = lookup(keyPath: keyPath, in: data) else { return nil }
        if let strings = raw as? [String] { return strings }
        if let items = raw as? [Any] { return items.map(stringify) }
        return nil
    }

    /// Resolves a scalar `Double` from a template string or key path.
    public func resolveDouble(template: String, data: [String: Any], now: Date = Date()) -> Double? {
        let rendered = render(template, data: data, now: now)
        return Double(rendered.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// Resolves a `Date` from an ISO-8601 string, `yyyy-MM-dd`, epoch timestamp, or `{{template}}`.
    public func resolveDate(_ raw: String, data: [String: Any] = [:], now: Date = Date()) -> Date? {
        let rendered = render(raw, data: data, now: now).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rendered.isEmpty, rendered != "—" else { return nil }

        if let numeric = Double(rendered) {
            // Treat values larger than 1e12 as milliseconds since epoch.
            let seconds = numeric > 1_000_000_000_000 ? numeric / 1000.0 : numeric
            return Date(timeIntervalSince1970: seconds)
        }

        let isoFractional = ISO8601DateFormatter()
        isoFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = isoFractional.date(from: rendered) {
            return date
        }

        let isoStandard = ISO8601DateFormatter()
        isoStandard.formatOptions = [.withInternetDateTime]
        if let date = isoStandard.date(from: rendered) {
            return date
        }

        for format in ["yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd HH:mm", "yyyy-MM-dd"] {
            let formatter = DateFormatter()
            formatter.calendar = Calendar(identifier: .gregorian)
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = format
            if let date = formatter.date(from: rendered) {
                return date
            }
        }

        return nil
    }

    /// Builds multi-entry timeline items when `document.entriesPath` points to an array in `data`.
    public func resolveTimelineEntries(
        for document: WidgetDocument,
        data: [String: Any],
        now: Date = Date()
    ) -> [(date: Date, data: [String: Any])] {
        guard let entriesPath = document.entriesPath?.trimmingCharacters(in: .whitespacesAndNewlines),
              !entriesPath.isEmpty,
              let rawArray = lookup(keyPath: entriesPath, in: data) as? [[String: Any]],
              !rawArray.isEmpty else {
            return [(date: now, data: data)]
        }

        let stepSeconds = TimeInterval(max(5, document.refreshMinutes) * 60)
        var entries: [(date: Date, data: [String: Any])] = []

        for (index, item) in rawArray.enumerated() {
            var merged = data
            for (key, value) in item {
                merged[key] = value
            }

            let entryDate: Date
            if let rawDate = item["date"] as? String,
               let parsed = resolveDate(rawDate, data: merged, now: now) {
                entryDate = parsed
            } else if let epoch = item["date"] as? Double {
                let seconds = epoch > 1_000_000_000_000 ? epoch / 1000.0 : epoch
                entryDate = Date(timeIntervalSince1970: seconds)
            } else {
                entryDate = now.addingTimeInterval(TimeInterval(index) * stepSeconds)
            }

            entries.append((date: entryDate, data: merged))
        }

        return entries.sorted { $0.date < $1.date }
    }

    private func resolveToken(_ rawToken: String, data: [String: Any], now: Date) -> String {
        let parts = rawToken.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false)
        let keyPath = String(parts[0]).trimmingCharacters(in: .whitespacesAndNewlines)
        let fallback = parts.count > 1 ? String(parts[1]).trimmingCharacters(in: .whitespacesAndNewlines) : "—"

        if let builtIn = resolveBuiltIn(keyPath, now: now) {
            return builtIn
        }

        if let value = lookup(keyPath: keyPath, in: data) {
            return stringify(value)
        }

        return fallback
    }

    private func resolveBuiltIn(_ keyPath: String, now: Date) -> String? {
        switch keyPath {
        case "date.time":
            return Self.formatDate(now, format: "HH:mm")
        case "date.time12":
            return Self.formatDate(now, format: "h:mm a")
        case "date.day":
            return Self.formatDate(now, format: "d")
        case "date.weekday":
            return Self.formatDate(now, format: "EEEE")
        case "date.weekdayShort":
            return Self.formatDate(now, format: "EEE")
        case "date.short":
            return Self.formatDate(now, format: "MMM d")
        case "date.month":
            return Self.formatDate(now, format: "MMMM")
        case "date.year":
            return Self.formatDate(now, format: "yyyy")
        case "date.iso":
            return Self.formatDate(now, format: "yyyy-MM-dd")
        default:
            if keyPath.hasPrefix("countdown.") {
                let targetString = String(keyPath.dropFirst("countdown.".count))
                return resolveCountdownDays(to: targetString, from: now)
            }
            return nil
        }
    }

    private func resolveCountdownDays(to isoDate: String, from now: Date) -> String? {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        guard let target = formatter.date(from: isoDate) else { return nil }
        let startOfNow = Calendar.current.startOfDay(for: now)
        let startOfTarget = Calendar.current.startOfDay(for: target)
        let days = Calendar.current.dateComponents([.day], from: startOfNow, to: startOfTarget).day ?? 0
        return "\(days)"
    }

    private func lookup(keyPath: String, in root: Any) -> Any? {
        let normalized = keyPath
            .replacingOccurrences(of: "[", with: ".")
            .replacingOccurrences(of: "]", with: "")
        let segments = normalized.split(separator: ".").map(String.init)
        var current: Any = root

        for segment in segments {
            if let dict = current as? [String: Any], let next = dict[segment] {
                current = next
            } else if let array = current as? [Any], let index = Int(segment), array.indices.contains(index) {
                current = array[index]
            } else {
                return nil
            }
        }
        return current
    }

    private func stringify(_ value: Any) -> String {
        switch value {
        case let str as String:
            return str
        case let num as NSNumber:
            if CFGetTypeID(num) == CFBooleanGetTypeID() {
                return num.boolValue ? "true" : "false"
            }
            return num.stringValue
        default:
            return String(describing: value)
        }
    }

    private static func formatDate(_ date: Date, format: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        return formatter.string(from: date)
    }
}
