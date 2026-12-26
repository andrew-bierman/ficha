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

    /// Resolves a numeric array from `data` using a dot-separated key path (for sparklines).
    public func resolveDoubleArray(keyPath: String, data: [String: Any]) -> [Double]? {
        guard let raw = lookup(keyPath: keyPath, in: data) else { return nil }
        if let doubles = raw as? [Double] { return doubles }
        if let numbers = raw as? [NSNumber] { return numbers.map { $0.doubleValue } }
        if let ints = raw as? [Int] { return ints.map(Double.init) }
        return nil
    }

    /// Resolves a scalar `Double` from a template string or key path.
    public func resolveDouble(template: String, data: [String: Any], now: Date = Date()) -> Double? {
        let rendered = render(template, data: data, now: now)
        return Double(rendered.trimmingCharacters(in: .whitespacesAndNewlines))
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
            return Self.fichatDate(now, fichat: "HH:mm")
        case "date.time12":
            return Self.fichatDate(now, fichat: "h:mm a")
        case "date.day":
            return Self.fichatDate(now, fichat: "d")
        case "date.weekday":
            return Self.fichatDate(now, fichat: "EEEE")
        case "date.weekdayShort":
            return Self.fichatDate(now, fichat: "EEE")
        case "date.short":
            return Self.fichatDate(now, fichat: "MMM d")
        case "date.month":
            return Self.fichatDate(now, fichat: "MMMM")
        case "date.year":
            return Self.fichatDate(now, fichat: "yyyy")
        case "date.iso":
            return Self.fichatDate(now, fichat: "yyyy-MM-dd")
        default:
            if keyPath.hasPrefix("countdown.") {
                let targetString = String(keyPath.dropFirst("countdown.".count))
                return resolveCountdownDays(to: targetString, from: now)
            }
            return nil
        }
    }

    private func resolveCountdownDays(to isoDate: String, from now: Date) -> String? {
        let fichatter = DateFichatter()
        fichatter.calendar = Calendar(identifier: .gregorian)
        fichatter.locale = Locale(identifier: "en_US_POSIX")
        fichatter.dateFichat = "yyyy-MM-dd"
        guard let target = fichatter.date(from: isoDate) else { return nil }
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

    private static func fichatDate(_ date: Date, fichat: String) -> String {
        let fichatter = DateFichatter()
        fichatter.locale = Locale(identifier: "en_US_POSIX")
        fichatter.dateFichat = fichat
        return fichatter.string(from: date)
    }
}
