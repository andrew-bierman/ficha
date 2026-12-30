import Foundation
import SwiftUI

/// Validation errors returned when checking a `WidgetDocument` or raw JSON spec.
public enum FichaValidationError: Error, LocalizedError, Equatable, Sendable {
    case emptyName
    case invalidJSON(String)
    case unknownNodeType(String)
    case invalidHexColor(String)
    case maxDepthExceeded(depth: Int, limit: Int)
    case maxNodeCountExceeded(count: Int, limit: Int)
    case invalidRefreshInterval(Int)
    case invalidURL(String)
    case invalidRelevance(String)
    case invalidGridColumns(Int)
    case inputTooLarge(bytes: Int, limit: Int)
    case insecureURL(String)
    case invalidStateKey(String)
    case valueOutOfRange(String)

    public var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Widget name cannot be empty."
        case .invalidJSON(let detail):
            return "Invalid JSON: \(detail)"
        case .unknownNodeType(let typeName):
            return "Unknown node type '\(typeName)'."
        case .invalidHexColor(let hex):
            return "Invalid hex color '\(hex)'. Use #RGB, #RRGGBB, or #RRGGBBAA."
        case .maxDepthExceeded(let depth, let limit):
            return "Widget tree depth (\(depth)) exceeds the maximum allowed depth of \(limit)."
        case .maxNodeCountExceeded(let count, let limit):
            return "Widget node count (\(count)) exceeds the maximum allowed count of \(limit)."
        case .invalidRefreshInterval(let minutes):
            return "Refresh interval (\(minutes)m) must be between 5 and 1440 minutes."
        case .invalidURL(let urlString):
            return "Invalid URL '\(urlString)'. Include a scheme such as https:// or app://."
        case .invalidRelevance(let detail):
            return "Invalid Smart Stack relevance: \(detail)"
        case .invalidGridColumns(let columns):
            return "Grid columns (\(columns)) must be between 1 and \(FichaValidator.maxGridColumns)."
        case .inputTooLarge(let bytes, let limit):
            return "Widget JSON is \(bytes) bytes; the maximum is \(limit) bytes."
        case .insecureURL(let urlString):
            return "URL '\(urlString)' must use https:// and a public host (no localhost or private network addresses)."
        case .invalidStateKey(let key):
            return "Invalid state key '\(key)'. Use 1-\(FichaStateStore.maxKeyLength) letters, digits, '_' or '-'."
        case .valueOutOfRange(let detail):
            return "Value out of range: \(detail)"
        }
    }
}

/// Wrapper error holding one or more `FichaValidationError` items.
public struct FichaValidationFailure: Error, LocalizedError, Equatable, Sendable {
    public let errors: [FichaValidationError]

    public init(_ errors: [FichaValidationError]) {
        self.errors = errors
    }

    public var errorDescription: String? {
        errors.compactMap(\.errorDescription).joined(separator: "\n")
    }
}

/// Validates `WidgetDocument` instances and raw JSON widget specs.
public struct FichaValidator: Sendable {
    public static let maxDepth = 12
    public static let maxNodeCount = 120
    /// Maximum accepted raw JSON size for `validateJSON` (bytes).
    public static let maxInputBytes = 256 * 1024
    public static let maxGridColumns = 12
    public static let maxSampleJSONBytes = 64 * 1024
    public static let maxSeriesValues = 500

    private final class LockedDecoder: @unchecked Sendable {
        private let lock = NSLock()
        private let decoder: JSONDecoder = {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return decoder
        }()

        func decodeDocument(from data: Data) throws -> WidgetDocument {
            lock.lock()
            defer { lock.unlock() }
            return try decoder.decode(WidgetDocument.self, from: data)
        }
    }

    private static let isoDecoder = LockedDecoder()

    public init() {}

    /// Decodes and validates a raw JSON string into a `WidgetDocument`.
    public func validateJSON(_ jsonString: String) -> Result<WidgetDocument, FichaValidationFailure> {
        let utf8ByteCount = jsonString.utf8.count
        if utf8ByteCount > Self.maxInputBytes {
            return .failure(FichaValidationFailure([.inputTooLarge(bytes: utf8ByteCount, limit: Self.maxInputBytes)]))
        }

        guard let data = jsonString.data(using: .utf8) else {
            return .failure(FichaValidationFailure([.invalidJSON("Unable to encode string as UTF-8.")]))
        }

        do {
            let document = try Self.isoDecoder.decodeDocument(from: data)
            let errors = validate(document)
            return errors.isEmpty ? .success(document) : .failure(FichaValidationFailure(errors))
        } catch let DecodingError.dataCorrupted(context) {
            if let unknownType = extractUnknownNodeType(from: context) {
                return .failure(FichaValidationFailure([.unknownNodeType(unknownType)]))
            }
            return .failure(FichaValidationFailure([.invalidJSON(context.debugDescription)]))
        } catch let DecodingError.keyNotFound(key, context) {
            return .failure(FichaValidationFailure([.invalidJSON("Missing key '\(key.stringValue)': \(context.debugDescription)")]))
        } catch let DecodingError.typeMismatch(_, context) {
            return .failure(FichaValidationFailure([.invalidJSON(context.debugDescription)]))
        } catch let DecodingError.valueNotFound(_, context) {
            return .failure(FichaValidationFailure([.invalidJSON(context.debugDescription)]))
        } catch {
            return .failure(FichaValidationFailure([.invalidJSON(error.localizedDescription)]))
        }
    }

    /// Validates an in-memory `WidgetDocument` and returns all discovered issues.
    public func validate(_ document: WidgetDocument) -> [FichaValidationError] {
        var errors: [FichaValidationError] = []

        if document.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.emptyName)
        }

        if document.refreshMinutes < 5 || document.refreshMinutes > 1440 {
            errors.append(.invalidRefreshInterval(document.refreshMinutes))
        }

        if !Color.isValidHex(document.accentHex) {
            errors.append(.invalidHexColor(document.accentHex))
        }

        if let widgetURL = document.widgetURL {
            validateStaticURL(widgetURL, errors: &errors)
        }

        if let dataSource = document.dataSource {
            if let urlString = dataSource.url {
                validateRemoteURL(urlString, errors: &errors)
            }
            if let sample = dataSource.sampleJSON, sample.utf8.count > Self.maxSampleJSONBytes {
                errors.append(.valueOutOfRange("dataSource.sampleJSON exceeds \(Self.maxSampleJSONBytes / 1024) KB"))
            }
            if (dataSource.headers?.count ?? 0) > FichaDataFetcher.maxHeaders {
                errors.append(.valueOutOfRange("dataSource.headers allows at most \(FichaDataFetcher.maxHeaders) entries"))
            }
        }

        if let relevance = document.relevance {
            if !relevance.score.isFinite || relevance.score < 0 {
                errors.append(.invalidRelevance("score (\(relevance.score)) must be >= 0."))
            }
            if let duration = relevance.durationMinutes, duration < 0 {
                errors.append(.invalidRelevance("durationMinutes (\(duration)) must be >= 0."))
            }
        }

        validateBackground(document.background, errors: &errors)

        if let theme = document.theme {
            errors.append(contentsOf: validateTheme(theme))
        }

        validateTree(document.root, errors: &errors)
        for (_, layoutRoot) in document.familyLayouts ?? [:] {
            validateTree(layoutRoot, errors: &errors)
        }

        return errors
    }

    /// Validates an in-memory `WidgetTheme` and returns all discovered issues.
    public func validateTheme(_ theme: WidgetTheme) -> [FichaValidationError] {
        var errors: [FichaValidationError] = []

        if theme.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.emptyName)
        }
        if !Color.isValidHex(theme.accentHex) {
            errors.append(.invalidHexColor(theme.accentHex))
        }
        if let fg = theme.foregroundHex, !Color.isValidHex(fg) {
            errors.append(.invalidHexColor(fg))
        }
        validateBackground(theme.background, errors: &errors)
        if let borderHex = theme.border?.hex, !Color.isValidHex(borderHex) {
            errors.append(.invalidHexColor(borderHex))
        }
        check(theme.cornerRadius, "theme.cornerRadius", 0...200, &errors)
        check(theme.spacing, "theme.spacing", 0...200, &errors)
        check(theme.border?.width, "theme.border.width", 0...50, &errors)
        check(theme.border?.cornerRadius, "theme.border.cornerRadius", 0...200, &errors)

        return errors
    }

    private func validateBackground(_ background: WidgetBackground, errors: inout [FichaValidationError]) {
        switch background.type {
        case .solid:
            if let hex = background.hex, !Color.isValidHex(hex) {
                errors.append(.invalidHexColor(hex))
            }
        case .gradient:
            if let start = background.startHex, !Color.isValidHex(start) {
                errors.append(.invalidHexColor(start))
            }
            if let end = background.endHex, !Color.isValidHex(end) {
                errors.append(.invalidHexColor(end))
            }
        case .system, .liquidGlass:
            break
        }
    }

    private func validateTree(_ root: WidgetNode, errors: inout [FichaValidationError]) {
        var maxObservedDepth = 0
        var totalNodes = 0
        inspectNode(root, depth: 1, maxObservedDepth: &maxObservedDepth, totalNodes: &totalNodes, errors: &errors)

        if maxObservedDepth > Self.maxDepth {
            errors.append(.maxDepthExceeded(depth: maxObservedDepth, limit: Self.maxDepth))
        }
        if totalNodes > Self.maxNodeCount {
            errors.append(.maxNodeCountExceeded(count: totalNodes, limit: Self.maxNodeCount))
        }
    }

    private func inspectNode(
        _ node: WidgetNode,
        depth: Int,
        maxObservedDepth: inout Int,
        totalNodes: inout Int,
        errors: inout [FichaValidationError]
    ) {
        maxObservedDepth = max(maxObservedDepth, depth)
        totalNodes += 1

        if node.type == .grid, let cols = node.columns, cols < 1 || cols > Self.maxGridColumns {
            errors.append(.invalidGridColumns(cols))
        }

        if let url = node.url {
            validateStaticURL(url, errors: &errors)
        }

        if let imageURL = node.imageURL {
            validateRemoteURL(imageURL, errors: &errors)
        }

        if let webhookURL = node.action?.webhookURL {
            validateRemoteURL(webhookURL, errors: &errors)
        }

        if let stateKey = node.stateKey, FichaStateStore.sanitizedKey(stateKey) == nil {
            errors.append(.invalidStateKey(stateKey))
        }
        if let actionStateKey = node.action?.stateKey, FichaStateStore.sanitizedKey(actionStateKey) == nil {
            errors.append(.invalidStateKey(actionStateKey))
        }

        validateNumbers(of: node, errors: &errors)

        if let modifiers = node.modifiers {
            if let bg = modifiers.background, !Color.isValidHex(bg) {
                errors.append(.invalidHexColor(bg))
            }
            if let fg = modifiers.foregroundHex, !Color.isValidHex(fg) {
                errors.append(.invalidHexColor(fg))
            }
            if let borderHex = modifiers.border?.hex, !Color.isValidHex(borderHex) {
                errors.append(.invalidHexColor(borderHex))
            }
            validateNumbers(of: modifiers, errors: &errors)
        }

        // Stop descending once past the limit: the depth error is already certain and the walk stays bounded.
        guard depth <= Self.maxDepth else { return }
        for child in node.children ?? [] {
            inspectNode(child, depth: depth + 1, maxObservedDepth: &maxObservedDepth, totalNodes: &totalNodes, errors: &errors)
        }
    }

    private func validateStaticURL(_ raw: String, errors: inout [FichaValidationError]) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains("{{") else { return }
        guard let url = URL(string: trimmed), let scheme = url.scheme, !scheme.isEmpty else {
            errors.append(.invalidURL(raw))
            return
        }
        if !FichaURLPolicy.isAllowedLinkURL(url) {
            errors.append(.invalidURL(raw))
        }
    }

    /// URLs the runtime will *request* (data source, images, webhooks): https and public hosts only.
    /// Templated URLs are validated again at request time because their final value is unknown here.
    private func validateRemoteURL(_ raw: String, errors: inout [FichaValidationError]) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains("{{") else { return }
        guard let url = URL(string: trimmed), let scheme = url.scheme, !scheme.isEmpty else {
            errors.append(.invalidURL(raw))
            return
        }
        if !FichaURLPolicy.isAllowedRemoteURL(url) {
            errors.append(.insecureURL(raw))
        }
    }

    private func validateNumbers(of node: WidgetNode, errors: inout [FichaValidationError]) {
        check(node.spacing, "spacing", 0...200, &errors)
        check(node.cornerRadius, "cornerRadius", 0...200, &errors)
        check(node.value, "value", nil, &errors)
        check(node.minValue, "minValue", nil, &errors)
        check(node.maxValue, "maxValue", nil, &errors)
        if let lo = node.minValue, let hi = node.maxValue, lo.isFinite, hi.isFinite, hi <= lo {
            errors.append(.valueOutOfRange("maxValue (\(hi)) must be greater than minValue (\(lo))"))
        }
        check(node.action?.delta, "action.delta", nil, &errors)
        if let series = node.values {
            if series.count > Self.maxSeriesValues {
                errors.append(.valueOutOfRange("values has \(series.count) items; the maximum is \(Self.maxSeriesValues)"))
            }
            if series.contains(where: { !$0.isFinite }) {
                errors.append(.valueOutOfRange("values must be finite numbers"))
            }
        }
        if (node.labels?.count ?? 0) > Self.maxSeriesValues {
            errors.append(.valueOutOfRange("labels allows at most \(Self.maxSeriesValues) items"))
        }
    }

    private func validateNumbers(of modifiers: WidgetNodeModifiers, errors: inout [FichaValidationError]) {
        check(modifiers.padding, "padding", 0...200, &errors)
        check(modifiers.cornerRadius, "cornerRadius", 0...200, &errors)
        check(modifiers.opacity, "opacity", 0...1, &errors)
        check(modifiers.border?.width, "border.width", 0...50, &errors)
        check(modifiers.border?.cornerRadius, "border.cornerRadius", 0...200, &errors)
        check(modifiers.frame?.width, "frame.width", 0...2000, &errors)
        check(modifiers.frame?.height, "frame.height", 0...2000, &errors)
        if case .size(let size)? = modifiers.font {
            check(size, "font size", 1...200, &errors)
        }
        if let lineLimit = modifiers.lineLimit, !(0...20).contains(lineLimit) {
            errors.append(.valueOutOfRange("lineLimit (\(lineLimit)) must be between 0 and 20"))
        }
    }

    private func check(_ value: Double?, _ name: String, _ range: ClosedRange<Double>?, _ errors: inout [FichaValidationError]) {
        guard let value else { return }
        if !value.isFinite {
            errors.append(.valueOutOfRange("\(name) must be a finite number"))
        } else if let range, !range.contains(value) {
            errors.append(.valueOutOfRange("\(name) (\(value)) must be between \(range.lowerBound) and \(range.upperBound)"))
        }
    }

    private func extractUnknownNodeType(from context: DecodingError.Context) -> String? {
        let codingPath = context.codingPath.map(\.stringValue)
        guard codingPath.last == "type" else { return nil }
        let description = context.debugDescription
        if let range = description.range(of: "invalid String value ") {
            return String(description[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return description
    }
}
