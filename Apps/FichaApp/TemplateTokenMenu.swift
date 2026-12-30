import SwiftUI
import Foundation
import FichaCore

/// Quick-insert menu for Ficha template tokens: built-in `{{date.*}}` / `{{countdown.*}}` tokens,
/// `{{state.*}}` keys, and dot-path keys parsed from the document's sample JSON payload.
struct TemplateTokenMenu: View {
    let sampleJSON: String?
    let onInsert: (String) -> Void

    /// Built-in tokens resolved by `FichaTemplateEngine` (backed by `FichaTemplateTokens`).
    static var dateTokens: [String] {
        FichaTemplateTokens.builtInTokenNames
    }

    private var declaredKeys: [String] {
        Self.flattenedKeys(from: sampleJSON)
    }

    private var stateKeys: [String] {
        FichaTemplateTokens.stateKeys(
            from: sampleJSON,
            liveKeys: Array(FichaStateStore.shared.allValues().keys)
        )
    }

    var body: some View {
        Menu {
            ForEach(FichaTemplateTokenCategory.allCases) { category in
                Section(category.title) {
                    ForEach(FichaTemplateTokens.tokens(in: category)) { item in
                        Button(item.syntax) {
                            onInsert(item.syntax)
                        }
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
        .accessibilityHint(Text("Insert a date, progress, greeting, state, or sample data token"))
    }

    /// Flattens a JSON payload into dot-separated scalar key paths understood by `FichaTemplateEngine`.
    static func flattenedKeys(from sampleJSON: String?) -> [String] {
        FichaTemplateTokens.flattenedKeys(from: sampleJSON)
    }
}
