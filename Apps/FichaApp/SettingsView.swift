import SwiftUI
import FichaCore
import WidgetKit

struct SettingsView: View {
    @Bindable var store: FichaStore
    @State private var restoredBanner = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Presets & Storage") {
                    LabeledContent("Saved Widgets", value: "\(store.documents.count)")
                    LabeledContent("App Group", value: FichaStore.appGroupID)

                    Button("Restore Default Presets") {
                        store.restorePresets()
                        WidgetCenter.shared.reloadAllTimelines()
                        restoredBanner = true
                    }

                    if restoredBanner {
                        Text("Default presets restored.")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                }

                Section("Template Tokens") {
                    LabeledContent("{{date.time}}", value: "24h time (HH:mm)")
                    LabeledContent("{{date.short}}", value: "Short date (Dec 26)")
                    LabeledContent("{{date.weekday}}", value: "Full weekday")
                    LabeledContent("{{key.path|fallback}}", value: "JSON key + fallback")
                }

                Section("About Ficha") {
                    LabeledContent("License", value: "MIT (100% Free & Open Source)")
                    LabeledContent("Renderer", value: "Native SwiftUI + WidgetKit")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
