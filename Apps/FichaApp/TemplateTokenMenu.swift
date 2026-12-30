import SwiftUI
import Foundation
import FichaCore

/// Quick-insert menu for Ficha template tokens: built-in `{{date.*}}` / `{{countdown.*}}` tokens,
/// `{{state.*}}` keys, and dot-path keys parsed from the document's sample JSON payload.
struct TemplateTokenMenu: View {
    let sampleJSON: String?
    let onInsert: (String) -> Void

    @State private var cachedDeclaredKeys: [String]
    @State private var cachedStateKeys: [String]

    init(sampleJSON: String?, onInsert: @escaping (String) -> Void) {
        self.sampleJSON = sampleJSON
        self.onInsert = onInsert
        self._cachedDeclaredKeys = State(initialValue: Self.flattenedKeys(from: sampleJSON))
        self._cachedStateKeys = State(initialValue: Self.computeStateKeys(from: sampleJSON))
    }

    /// Built-in tokens resolved by `FichaTemplateEngine` (backed by `FichaTemplateTokens`).
    static var dateTokens: [String] {
        FichaTemplateTokens.builtInTokenNames
    }

    private static func computeStateKeys(from sampleJSON: String?) -> [String] {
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
                ForEach(cachedStateKeys, id: \.self) { key in
                    Button("{{state.\(key)}}") {
                        onInsert("{{state.\(key)}}")
                    }
                }
            }

            if !cachedDeclaredKeys.isEmpty {
                Section("Sample Data") {
                    ForEach(cachedDeclaredKeys, id: \.self) { key in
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
        .onChange(of: sampleJSON) { _, updated in
            cachedDeclaredKeys = Self.flattenedKeys(from: updated)
            cachedStateKeys = Self.computeStateKeys(from: updated)
        }
    }

    /// Flattens a JSON payload into dot-separated scalar key paths understood by `FichaTemplateEngine`.
    static func flattenedKeys(from sampleJSON: String?) -> [String] {
        FichaTemplateTokens.flattenedKeys(from: sampleJSON)
    }
}
