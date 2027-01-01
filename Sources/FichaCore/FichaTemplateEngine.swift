import Foundation

/// Evaluates `{{key.path}}` and built-in `{{date.*}}` template tokens against JSON payloads.
public struct FichaTemplateEngine: Sendable {
    /// Maximum timeline entries emitted for one `entriesPath` array (WidgetKit discourages very large timelines).
    public static let maxTimelineEntries = 48
    /// Maximum number of points resolved for a sparkline/chart series.
    public static let maxSeriesPoints = 500

    private static let posixLocale = Locale(identifier: "en_US_POSIX")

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
        guard let firstOpen = template.range(of: "{{") else { return template }

        var output = ""
        output.reserveCapacity(template.utf8.count)
        var searchStart = template.startIndex
        var nextOpen: Range<String.Index>? = firstOpen

        while let openRange = nextOpen {
            output.append(contentsOf: template[searchStart..<openRange.lowerBound])

            guard let closeRange = template.range(of: "}}", range: openRange.upperBound..<template.endIndex) else {
                output.append(contentsOf: template[openRange.lowerBound..<template.endIndex])
                return output
            }

            let rawToken = template[openRange.upperBound..<closeRange.lowerBound]
            output.append(resolveToken(rawToken, data: data, now: now))
            searchStart = closeRange.upperBound
            nextOpen = template.range(of: "{{", range: searchStart..<template.endIndex)
        }

        output.append(contentsOf: template[searchStart..<template.endIndex])
        return output
    }

    /// Resolves a numeric array from `data` using a dot-separated key path (for sparklines & charts).
    public func resolveDoubleArray(keyPath: String, data: [String: Any]) -> [Double]? {
        guard let raw = lookup(keyPath: Substring(keyPath), in: data) as? [Any] else { return nil }
        var result: [Double] = []
        result.reserveCapacity(min(raw.count, Self.maxSeriesPoints))
        for item in raw.prefix(Self.maxSeriesPoints) {
            if let number = item as? NSNumber, !Self.isBoolean(number), number.doubleValue.isFinite {
                result.append(number.doubleValue)
            } else if let text = item as? String,
                      let parsed = Double(text.trimmingCharacters(in: .whitespacesAndNewlines)),
                      parsed.isFinite {
                result.append(parsed)
            }
            // null, bool, NaN/inf and non-numeric entries are skipped rather than failing the whole series.
        }
        return result.isEmpty ? nil : result
    }

    /// Resolves a string array from `data` using a dot-separated key path (for chart axis labels).
    public func resolveStringArray(keyPath: String, data: [String: Any]) -> [String]? {
        guard let raw = lookup(keyPath: Substring(keyPath), in: data) else { return nil }
        if let strings = raw as? [String] { return Array(strings.prefix(Self.maxSeriesPoints)) }
        if let items = raw as? [Any] { return items.prefix(Self.maxSeriesPoints).map { stringify($0) ?? "" } }
        return nil
    }

    /// Resolves a scalar `Double` from a template string or key path.
    public func resolveDouble(template: String, data: [String: Any], now: Date = Date()) -> Double? {
        let rendered = render(template, data: data, now: now)
        guard let value = Double(rendered.trimmingCharacters(in: .whitespacesAndNewlines)), value.isFinite else {
            return nil
        }
        return value
    }

    /// Resolves a `Date` from an ISO-8601 string, `yyyy-MM-dd`, epoch timestamp, or `{{template}}`.
    public func resolveDate(_ raw: String, data: [String: Any] = [:], now: Date = Date()) -> Date? {
        let rendered = render(raw, data: data, now: now).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rendered.isEmpty, rendered != "—" else { return nil }

        if let numeric = Double(rendered) {
            guard numeric.isFinite else { return nil }
            // Treat values larger than 1e12 as milliseconds since epoch.
            let seconds = numeric > 1_000_000_000_000 ? numeric / 1000.0 : numeric
            return Date(timeIntervalSince1970: seconds)
        }

        if rendered.hasPrefix("today ") {
            return FormatterCache.shared.todayAt(rendered.dropFirst("today ".count), now: now)
        }
        // `"in 25m"`: that many minutes from `now`, for sample timers.
        if rendered.hasPrefix("in "), rendered.hasSuffix("m"), let minutes = Int(rendered.dropFirst(3).dropLast()) {
            return now.addingTimeInterval(TimeInterval(minutes * 60))
        }
        return FormatterCache.shared.parseDate(rendered)
    }

    /// Builds multi-entry timeline items when `document.entriesPath` points to an array in `data`.
    public func resolveTimelineEntries(
        for document: WidgetDocument,
        data: [String: Any],
        now: Date = Date()
    ) -> [(date: Date, data: [String: Any])] {
        guard let entriesPath = document.entriesPath?.trimmingCharacters(in: .whitespacesAndNewlines),
              !entriesPath.isEmpty,
              let rawArray = lookup(keyPath: Substring(entriesPath), in: data) as? [[String: Any]],
              !rawArray.isEmpty else {
            return [(date: now, data: data)]
        }

        let stepSeconds = TimeInterval(max(5, document.refreshMinutes) * 60)
        let cappedCount = min(rawArray.count, Self.maxTimelineEntries)
        var entries: [(date: Date, data: [String: Any])] = []
        entries.reserveCapacity(cappedCount + 1)
        var isAlreadySorted = true

        for (index, item) in rawArray.prefix(Self.maxTimelineEntries).enumerated() {
            var merged = data
            for (key, value) in item {
                merged[key] = value
            }

            let entryDate: Date
            if let rawDate = item["date"] as? String,
               let parsed = resolveDate(rawDate, data: merged, now: now) {
                entryDate = parsed
            } else if let epoch = (item["date"] as? NSNumber)?.doubleValue, epoch.isFinite {
                let seconds = epoch > 1_000_000_000_000 ? epoch / 1000.0 : epoch
                entryDate = Date(timeIntervalSince1970: seconds)
            } else {
                entryDate = now.addingTimeInterval(TimeInterval(index) * stepSeconds)
            }

            if let previousDate = entries.last?.date, entryDate < previousDate {
                isAlreadySorted = false
            }
            entries.append((date: entryDate, data: merged))
        }

        // Stable sort only when out of chronological order; common pre-sorted payloads skip O(N log N).
        var sorted: [(date: Date, data: [String: Any])]
        if isAlreadySorted {
            sorted = entries
        } else {
            sorted = entries.enumerated()
                .sorted { lhs, rhs in
                    lhs.element.date == rhs.element.date ? lhs.offset < rhs.offset : lhs.element.date < rhs.element.date
                }
                .map(\.element)
        }

        // WidgetKit needs an entry that is valid *now*; if every entry is in the future the widget would
        // render blank until the first one, so show the first entry's data immediately.
        if let first = sorted.first, first.date > now {
            sorted.insert((date: now, data: first.data), at: 0)
        }
        return sorted
    }

    private func resolveToken(_ rawToken: Substring, data: [String: Any], now: Date) -> String {
        let keySlice: Substring
        let fallbackSlice: Substring?
        if let pipeIndex = rawToken.firstIndex(of: "|") {
            keySlice = Self.trimWhitespace(rawToken[..<pipeIndex])
            fallbackSlice = Self.trimWhitespace(rawToken[rawToken.index(after: pipeIndex)...])
        } else {
            keySlice = Self.trimWhitespace(rawToken)
            fallbackSlice = nil
        }

        if let builtIn = resolveBuiltIn(keySlice, now: now) {
            return builtIn
        }

        if let value = lookup(keyPath: keySlice, in: data), let text = stringify(value) {
            return resolvingBuiltIns(in: text, now: now)
        }

        return fallbackSlice.map(String.init) ?? "—"
    }

    /// A data value may itself name built-in tokens (`"{{time.Asia/Tokyo}} JST"`), so that sample data can show
    /// today's date and live clocks. Only built-ins are resolved, and only one level deep.
    private func resolvingBuiltIns(in value: String, now: Date) -> String {
        guard value.contains("{{") else { return value }
        var result = ""
        var rest = Substring(value)
        while let open = rest.range(of: "{{"), let close = rest[open.upperBound...].range(of: "}}") {
            let name = rest[open.upperBound..<close.lowerBound]
            result += rest[..<open.lowerBound]
            result += resolveBuiltIn(Substring(name.trimmingCharacters(in: .whitespaces)), now: now)
                ?? String(rest[open.lowerBound..<close.upperBound])
            rest = rest[close.upperBound...]
        }
        return result + rest
    }

    private func resolveBuiltIn(_ keyPath: Substring, now: Date) -> String? {
        // `time.<IANA zone>` and `weekday.<IANA zone>`: the clock and day somewhere else.
        for (prefix, format) in [("time.", "HH:mm"), ("weekday.", "EEE")] where keyPath.hasPrefix(prefix) {
            guard let zone = TimeZone(identifier: String(keyPath.dropFirst(prefix.count))) else { return nil }
            return Self.formatDate(now, format: format, timeZone: zone)
        }
        if keyPath.hasPrefix("date.") {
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
            case "date.dayProgress":
                return Self.formatProgress(FormatterCache.shared.dayProgress(for: now))
            case "date.monthProgress":
                return Self.formatProgress(FormatterCache.shared.monthProgress(for: now))
            case "date.yearProgress":
                return Self.formatProgress(FormatterCache.shared.yearProgress(for: now))
            case "date.dayPercent":
                return "\(Int((FormatterCache.shared.dayProgress(for: now) * 100).rounded()))%"
            case "date.monthPercent":
                return "\(Int((FormatterCache.shared.monthProgress(for: now) * 100).rounded()))%"
            case "date.yearPercent":
                return "\(Int((FormatterCache.shared.yearProgress(for: now) * 100).rounded()))%"
            case "date.greeting":
                return FormatterCache.shared.greeting(for: now)
            case "date.quarter":
                return "Q\(FormatterCache.shared.quarter(for: now))"
            case "date.quarterProgress":
                return Self.formatProgress(FormatterCache.shared.quarterProgress(for: now))
            case "date.week":
                return String(FormatterCache.shared.isoWeek(for: now))
            case "date.timezone":
                return TimeZone.current.abbreviation(for: now) ?? TimeZone.current.identifier
            default:
                return nil
            }
        }
        if keyPath.hasPrefix("countdown.") {
            let targetString = String(keyPath.dropFirst("countdown.".count))
            return resolveCountdownDays(to: targetString, from: now)
        }
        return nil
    }

    /// Formats a 0...1 progress as a compact locale-independent decimal (e.g. `0.5`, `0.4063`, `1`).
    private static func formatProgress(_ value: Double) -> String {
        guard value.isFinite else { return "0" }
        let clamped = min(max(value, 0), 1)
        var text = String(format: "%.4f", locale: posixLocale, clamped)
        while text.hasSuffix("0") {
            text.removeLast()
        }
        if text.hasSuffix(".") {
            text.removeLast()
        }
        return text.isEmpty ? "0" : text
    }

    private func resolveCountdownDays(to isoDate: String, from now: Date) -> String? {
        guard let target = FormatterCache.shared.parseGregorianDate(isoDate, format: "yyyy-MM-dd") else { return nil }
        let startOfNow = Calendar.current.startOfDay(for: now)
        let startOfTarget = Calendar.current.startOfDay(for: target)
        let days = Calendar.current.dateComponents([.day], from: startOfNow, to: startOfTarget).day ?? 0
        return "\(days)"
    }

    private func lookup(keyPath: Substring, in root: Any) -> Any? {
        guard !keyPath.isEmpty else { return root }

        // Fast path for flat single-segment keys (e.g. `price`, `temp`, `city`).
        var hasDelimiter = false
        for byte in keyPath.utf8 {
            if byte == 0x2E || byte == 0x5B || byte == 0x5D { // '.', '[', ']'
                hasDelimiter = true
                break
            }
        }
        if !hasDelimiter {
            if let dict = root as? [String: Any] {
                return dict[String(keyPath)]
            }
            if let array = root as? [Any], let arrayIndex = Int(keyPath), array.indices.contains(arrayIndex) {
                return array[arrayIndex]
            }
            return nil
        }

        var current: Any = root
        var index = keyPath.startIndex

        while index < keyPath.endIndex {
            while index < keyPath.endIndex && (keyPath[index] == "." || keyPath[index] == "[" || keyPath[index] == "]") {
                index = keyPath.index(after: index)
            }
            guard index < keyPath.endIndex else { break }

            var end = index
            while end < keyPath.endIndex && keyPath[end] != "." && keyPath[end] != "[" && keyPath[end] != "]" {
                end = keyPath.index(after: end)
            }
            let segmentSlice = keyPath[index..<end]
            index = end

            if let dict = current as? [String: Any], let next = dict[String(segmentSlice)] {
                current = next
            } else if let array = current as? [Any], let arrayIndex = Int(segmentSlice), array.indices.contains(arrayIndex) {
                current = array[arrayIndex]
            } else {
                return nil
            }
        }
        return current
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

    /// Converts a scalar JSON value to display text. Returns `nil` for `null`, arrays and objects
    /// so templates fall back instead of leaking `<null>` or Swift debug descriptions.
    private func stringify(_ value: Any) -> String? {
        switch value {
        case is NSNull:
            return nil
        case let str as String:
            return str
        case let num as NSNumber:
            if Self.isBoolean(num) {
                return num.boolValue ? "true" : "false"
            }
            guard num.doubleValue.isFinite else { return nil }
            return num.stringValue
        case is [Any], is [String: Any]:
            return nil
        default:
            return String(describing: value)
        }
    }

    private static func isBoolean(_ number: NSNumber) -> Bool {
        CFGetTypeID(number) == CFBooleanGetTypeID()
    }

    private static func formatDate(_ date: Date, format: String, timeZone: TimeZone? = nil) -> String {
        FormatterCache.shared.formatDisplayDate(date, format: format, timeZone: timeZone)
    }
}

/// Thread-safe cache of `ISO8601DateFormatter`, `DateFormatter`, and `Calendar` instances so
/// repeated template rendering and timeline evaluation avoid costly formatter/calendar allocations.
private final class FormatterCache: @unchecked Sendable {
    static let shared = FormatterCache()

    private static let fallbackFormats = ["yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd HH:mm", "yyyy-MM-dd"]

    private let lock = NSLock()
    private let posixLocale = Locale(identifier: "en_US_POSIX")
    private let gregorianCalendar = Calendar(identifier: .gregorian)
    private var localGregorianCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        return calendar
    }()

    private lazy var isoFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private lazy var isoStandard: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private var gregorianParseFormatters: [String: DateFormatter] = [:]
    private var displayFormatters: [String: DateFormatter] = [:]

    func parseDate(_ raw: String) -> Date? {
        lock.lock()
        defer { lock.unlock() }

        let utf8 = raw.utf8
        // Fast path for plain `yyyy-MM-dd` strings without time components.
        if utf8.count == 10, !utf8.contains(0x54), !utf8.contains(0x74), !utf8.contains(0x20) {
            if let date = gregorianFormatterLocked(for: "yyyy-MM-dd").date(from: raw) {
                return date
            }
        }

        let hasTimeSeparator = utf8.contains(0x54) || utf8.contains(0x74) // 'T' or 't'
        if hasTimeSeparator {
            if utf8.contains(0x2E), let date = isoFractional.date(from: raw) {
                return date
            }
            if let date = isoStandard.date(from: raw) {
                return date
            }
        }

        for format in Self.fallbackFormats {
            if let date = gregorianFormatterLocked(for: format).date(from: raw) {
                return date
            }
        }
        return nil
    }

    func parseGregorianDate(_ raw: String, format: String) -> Date? {
        lock.lock()
        defer { lock.unlock() }
        return gregorianFormatterLocked(for: format).date(from: raw)
    }

    func formatDisplayDate(_ date: Date, format: String, timeZone: TimeZone? = nil) -> String {
        lock.lock()
        defer { lock.unlock() }
        let formatter: DateFormatter
        if let cached = displayFormatters[format] {
            formatter = cached
        } else {
            let created = DateFormatter()
            created.locale = posixLocale
            created.dateFormat = format
            displayFormatters[format] = created
            formatter = created
        }
        formatter.timeZone = timeZone ?? TimeZone.current
        return formatter.string(from: date)
    }

    func dayProgress(for now: Date) -> Double {
        lock.lock()
        defer { lock.unlock() }
        return fractionOfDayLocked(for: now, calendar: progressCalendarLocked())
    }

    func monthProgress(for now: Date) -> Double {
        lock.lock()
        defer { lock.unlock() }
        let calendar = progressCalendarLocked()
        let day = calendar.component(.day, from: now)
        let daysInMonth = calendar.range(of: .day, in: .month, for: now)?.count ?? 31
        let elapsed = (Double(day - 1) + fractionOfDayLocked(for: now, calendar: calendar)) / Double(daysInMonth)
        return min(max(elapsed, 0), 1)
    }

    func quarter(for now: Date) -> Int {
        lock.lock()
        defer { lock.unlock() }
        return (progressCalendarLocked().component(.month, from: now) - 1) / 3 + 1
    }

    func quarterProgress(for now: Date) -> Double {
        lock.lock()
        defer { lock.unlock() }
        let calendar = progressCalendarLocked()
        let parts = calendar.dateComponents([.year, .month], from: now)
        let firstMonth = ((parts.month ?? 1) - 1) / 3 * 3 + 1
        guard let start = calendar.date(from: DateComponents(year: parts.year, month: firstMonth, day: 1)),
              let end = calendar.date(byAdding: .month, value: 3, to: start) else { return 0 }
        return min(max(now.timeIntervalSince(start) / end.timeIntervalSince(start), 0), 1)
    }

    func isoWeek(for now: Date) -> Int {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = TimeZone.current
        return calendar.component(.weekOfYear, from: now)
    }

    /// `"today 18:30"`: that time on the day of `now`, for samples that must not drift into the past.
    func todayAt(_ clock: Substring, now: Date) -> Date? {
        let parts = clock.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        lock.lock()
        defer { lock.unlock() }
        return progressCalendarLocked().date(bySettingHour: parts[0], minute: parts[1], second: 0, of: now)
    }

    func yearProgress(for now: Date) -> Double {
        lock.lock()
        defer { lock.unlock() }
        let calendar = progressCalendarLocked()
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: now) ?? 1
        let daysInYear = calendar.range(of: .day, in: .year, for: now)?.count ?? 365
        let elapsed = (Double(dayOfYear - 1) + fractionOfDayLocked(for: now, calendar: calendar)) / Double(daysInYear)
        return min(max(elapsed, 0), 1)
    }

    func greeting(for now: Date) -> String {
        lock.lock()
        defer { lock.unlock() }
        let hour = progressCalendarLocked().component(.hour, from: now)
        switch hour {
        case 5..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        default:
            return "Good Evening"
        }
    }

    private func progressCalendarLocked() -> Calendar {
        let currentTZ = TimeZone.current
        if localGregorianCalendar.timeZone != currentTZ {
            localGregorianCalendar.timeZone = currentTZ
        }
        return localGregorianCalendar
    }

    private func fractionOfDayLocked(for now: Date, calendar: Calendar) -> Double {
        let components = calendar.dateComponents([.hour, .minute, .second, .nanosecond], from: now)
        let seconds = Double((components.hour ?? 0) * 3600 + (components.minute ?? 0) * 60 + (components.second ?? 0))
        let nanos = Double(components.nanosecond ?? 0) / 1_000_000_000
        return min(max((seconds + nanos) / 86_400, 0), 1)
    }

    private func gregorianFormatterLocked(for format: String) -> DateFormatter {
        if let cached = gregorianParseFormatters[format] {
            return cached
        }
        let created = DateFormatter()
        created.calendar = gregorianCalendar
        created.locale = posixLocale
        created.dateFormat = format
        gregorianParseFormatters[format] = created
        return created
    }
}
