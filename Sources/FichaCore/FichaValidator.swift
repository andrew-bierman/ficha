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
            return "Grid columns (\(columns)) must be at least 1."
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

    public init() {}

    /// Decodes and validates a raw JSON string into a `WidgetDocument`.
    public func validateJSON(_ jsonString: String) -> Result<WidgetDocument, FichaValidationFailure> {
        guard let data = jsonString.data(using: .utf8) else {
            return .failure(FichaValidationFailure([.invalidJSON("Unable to encode string as UTF-8.")]))
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
            let document = try decoder.decode(WidgetDocument.self, from: data)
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

        if let relevance = document.relevance {
            if relevance.score < 0 {
                errors.append(.invalidRelevance("score (\(relevance.score)) must be >= 0."))
            }
            if let duration = relevance.durationMinutes, duration < 0 {
                errors.append(.invalidRelevance("durationMinutes (\(duration)) must be >= 0."))
            }
        }

        switch document.background.type {
        case .solid:
            if let hex = document.background.hex, !Color.isValidHex(hex) {
                errors.append(.invalidHexColor(hex))
            }
        case .gradient:
            if let start = document.background.startHex, !Color.isValidHex(start) {
                errors.append(.invalidHexColor(start))
            }
            if let end = document.background.endHex, !Color.isValidHex(end) {
                errors.append(.invalidHexColor(end))
            }
        case .system:
            break
        }

        validateTree(document.root, errors: &errors)
        for (_, layoutRoot) in document.familyLayouts ?? [:] {
            validateTree(layoutRoot, errors: &errors)
        }

        return errors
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

        if node.type == .grid, let cols = node.columns, cols < 1 {
            errors.append(.invalidGridColumns(cols))
        }

        if let url = node.url {
            validateStaticURL(url, errors: &errors)
        }

        if let imageURL = node.imageURL {
            validateStaticURL(imageURL, errors: &errors)
        }

        if let webhookURL = node.action?.webhookURL {
            validateStaticURL(webhookURL, errors: &errors)
        }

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
        }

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
