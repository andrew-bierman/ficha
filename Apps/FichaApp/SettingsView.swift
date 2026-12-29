import SwiftUI
import FichaCore
import WidgetKit

struct SettingsView: View {
    @Bindable var store: FichaStore
    @State private var themeStore = FichaThemeStore()
    @State private var restoredBanner = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Presets & Storage") {
                    LabeledContent("Saved Widgets", value: "\(store.documents.count)")
                    LabeledContent("Custom Themes", value: "\(themeStore.customThemes.count)")
                    LabeledContent("App Group", value: FichaStore.appGroupID)
                        .textSelection(.enabled)

                    if !FichaStore.isAppGroupAvailable {
                        Label(
                            "The App Group container is unavailable, so widgets cannot see widgets saved in the app. Check the App Groups entitlement and signing.",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.caption)
                        .foregroundStyle(.orange)
                    }

                    Button("Restore Default Presets") {
                        store.restorePresets()
                        WidgetCenter.shared.reloadAllTimelines()
                        restoredBanner = true
                    }

                    if restoredBanner {
                        Label("Default presets restored.", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                            .task {
                                try? await Task.sleep(for: .seconds(3))
                                restoredBanner = false
                            }
                    }
                }

                Section("Template Tokens") {
                    LabeledContent("{{date.time}}", value: "24h time (HH:mm)")
                    LabeledContent("{{date.time12}}", value: "12h time (h:mm a)")
                    LabeledContent("{{date.short}}", value: "Short date (Dec 26)")
                    LabeledContent("{{date.weekday}}", value: "Full weekday")
                    LabeledContent("{{key.path|fallback}}", value: "JSON key + fallback")
                    LabeledContent("{{countdown.2026-12-31}}", value: "Days until a date")
                    LabeledContent("{{state.myKey}}", value: "Interactive widget state")
                }

                Section("About Ficha") {
                    LabeledContent("License", value: "GPL-3.0-or-later (Free & Open Source)")
                    LabeledContent("Renderer", value: "Native SwiftUI + WidgetKit")
                }
            }
            .formStyle(.grouped)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .navigationTitle("Settings")
        }
    }
}
