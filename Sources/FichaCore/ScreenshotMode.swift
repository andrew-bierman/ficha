import Foundation

/// Deterministic launch configuration for automated App Store / README screenshot captures.
///
/// Activated only when `--ficha-screenshot-mode` is passed in process arguments; normal app
/// launches see `isEnabled == false` and behave identically to stock.
public struct FichaScreenshotConfig: Equatable, Sendable {
    public enum InitialTab: String, Equatable, Sendable {
        case gallery
        case widgets
        case builder
    }

    public enum Appearance: String, Equatable, Sendable {
        case light
        case dark
    }

    /// Fixed Apple-style 09:41 local reference timestamp (`2026-12-28 09:41`) for crisp, reproducible clocks & countdowns.
    public static let fixedReferenceDate: Date = {
        var components = DateComponents()
        components.calendar = Calendar(identifier: .gregorian)
        components.timeZone = TimeZone.current
        components.year = 2026
        components.month = 12
        components.day = 28
        components.hour = 9
        components.minute = 41
        components.second = 0
        return components.date ?? Date(timeIntervalSince1970: 1_798_450_860)
    }()

    /// Realistic interactive widget state merged into screenshot previews (never persisted to user storage).
    public static let seededPreviewState: [String: String] = [
        "water_cups": "6",
        "water_reminder": "true",
        "coffee": "2",
        "steps": "8420",
        "pages": "34",
        "todo_1": "true",
        "todo_2": "true",
        "todo_3": "false",
        "todo_4": "false",
        "todo_5": "true",
        "todo_6": "false",
        "mood": "Focused",
        "sessions": "4",
        "cups": "6"
    ]

    public let isEnabled: Bool
    public let initialTab: InitialTab?
    public let presetQuery: String?
    public let selectedNodePath: [Int]?
    public let appearance: Appearance?

    /// `--ficha-tab widgets` without a preset shows the widget list instead of opening an editor.
    public var showsWidgetList: Bool {
        initialTab == .widgets && presetQuery == nil
    }

    public var referenceDate: Date {
        isEnabled ? Self.fixedReferenceDate : Date()
    }

    public init(
        isEnabled: Bool = false,
        initialTab: InitialTab? = nil,
        presetQuery: String? = nil,
        selectedNodePath: [Int]? = nil,
        appearance: Appearance? = nil
    ) {
        self.isEnabled = isEnabled
        self.initialTab = initialTab
        self.presetQuery = presetQuery
        self.selectedNodePath = selectedNodePath
        self.appearance = appearance
    }

    /// Parses screenshot configuration from `ProcessInfo.processInfo.arguments`.
    public static var current: FichaScreenshotConfig {
        parse(arguments: ProcessInfo.processInfo.arguments)
    }

    public static func parse(arguments: [String]) -> FichaScreenshotConfig {
        let enabled = arguments.contains("--ficha-screenshot-mode")
        guard enabled else {
            return FichaScreenshotConfig()
        }

        func value(after flag: String) -> String? {
            guard let index = arguments.firstIndex(of: flag), index + 1 < arguments.count else {
                return nil
            }
            return arguments[index + 1]
        }

        let tab = value(after: "--ficha-tab").flatMap { InitialTab(rawValue: $0.lowercased()) }
        let preset = value(after: "--ficha-preset")
        let appearance = value(after: "--ficha-appearance").flatMap { Appearance(rawValue: $0.lowercased()) }
        let selectedPath: [Int]?
        if let rawPath = value(after: "--ficha-select-node") {
            if rawPath == "root" || rawPath.isEmpty {
                selectedPath = []
            } else {
                let parts = rawPath.split(separator: ".").compactMap { Int($0) }
                selectedPath = parts.isEmpty ? nil : parts
            }
        } else {
            selectedPath = nil
        }

        return FichaScreenshotConfig(
            isEnabled: true,
            initialTab: tab,
            presetQuery: preset,
            selectedNodePath: selectedPath,
            appearance: appearance
        )
    }

    /// Resolves `presetQuery` against a document list by UUID, exact name, or slugified name.
    public func matchingDocument(in documents: [WidgetDocument]) -> WidgetDocument? {
        guard let raw = presetQuery?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return nil
        }
        if let uuid = UUID(uuidString: raw), let exactID = documents.first(where: { $0.id == uuid }) {
            return exactID
        }
        let targetSlug = Self.slugify(raw)
        if let exactName = documents.first(where: { $0.name.caseInsensitiveCompare(raw) == .orderedSame }) {
            return exactName
        }
        if let slugMatch = documents.first(where: { Self.slugify($0.name) == targetSlug }) {
            return slugMatch
        }
        return documents.first(where: { Self.slugify($0.name).contains(targetSlug) })
    }

    /// Merges seeded state values into a preview data dictionary without overwriting explicit keys.
    public static func mergingSeededState(into base: [String: Any]) -> [String: Any] {
        var merged = base
        var stateDict = (merged["state"] as? [String: Any]) ?? [:]
        for (key, value) in seededPreviewState where stateDict[key] == nil {
            stateDict[key] = value
        }
        merged["state"] = stateDict
        return merged
    }

    static func slugify(_ text: String) -> String {
        text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: "-")
    }
}
