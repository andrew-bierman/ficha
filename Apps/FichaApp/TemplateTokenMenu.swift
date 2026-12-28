import SwiftUI
import Foundation
import FichaCore

/// Quick-insert menu for Ficha template tokens: built-in `{{date.*}}` tokens, `{{state.*}}` keys,
/// and dot-path keys parsed from the document's sample JSON payload.
struct TemplateTokenMenu: View {
    let sampleJSON: String?
    let onInsert: (String) -> Void

    /// Built-in tokens resolved by `FichaTemplateEngine` (see `resolveBuiltIn`).
    static let dateTokens: [String] = [
        "date.time",
        "date.time12",
        "date.day",
        "date.weekday",
        "date.weekdayShort",
        "date.short",
        "date.month",
        "date.year",
        "date.iso",
        "date.dayProgress",
        "date.monthProgress",
        "date.yearProgress",
        "countdown.2026-12-31"
    ]

    private var declaredKeys: [String] {
        Self.flattenedKeys(from: sampleJSON)
    }

    private var stateKeys: [String] {
        var keys = Set(FichaStateStore.shared.allValues().keys)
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

    var body: some View {
        Menu {
            Section("Date & Time") {
                ForEach(Self.dateTokens, id: \.self) { token in
                    Button("{{\(token)}}") {
                        onInsert("{{\(token)}}")
                    }
                }
            }

            Section("State") {
                ForEach(stateKeys, id: \.self) { key in
                    Button("{{state.\(key)}}") {
                        onInsert("{{state.\(key)}}")
                    }
                }
            }

            if !declaredKeys.isEmpty {
                Section("Sample Data") {
                    ForEach(declaredKeys, id: \.self) { key in
                        Button("{{\(key)}}") {
                            onInsert("{{\(key)}}")
                        }
                    }
                }
            }
        } label: {
            Label("Insert Token", systemImage: "curlybraces")
        }
        .accessibilityLabel(Text("Insert template token"))
        .accessibilityHint(Text("Insert a date, state, or sample data token"))
    }

    /// Flattens a JSON payload into dot-separated scalar key paths understood by `FichaTemplateEngine`.
    /// Bounded to keep the menu compact even for large sample payloads.
    static func flattenedKeys(from sampleJSON: String?) -> [String] {
        guard let sampleJSON,
              let data = sampleJSON.data(using: .utf8),
              let root = try? JSONSerialization.jsonObject(with: data) else {
            return []
        }

        var keys: [String] = []
        let maxKeys = 200
        let maxArrayItems = 10
        let maxDepth = 8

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
}
