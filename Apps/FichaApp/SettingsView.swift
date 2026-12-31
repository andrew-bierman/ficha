import SwiftUI
import FichaCore
import WidgetKit
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct SettingsView: View {
    @Bindable var store: FichaStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var themeStore = FichaThemeStore()
    @State private var showingThemeLibrary = false
    @State private var restoredBanner = false
    @State private var restoreAnnouncementCount = 0
    @State private var packExportStatus: String?
    @State private var packExportError: String?

    var body: some View {
        let auditReport = FichaLayoutAuditor().auditReport(store.documents)
        let smartStackSummary = FichaSmartStackAdvisor.analyzeCatalog(store.documents)
        let contrastReport = FichaThemeContrastAuditor.auditAll(themeStore.allThemes)
        let glassPresetCount = FichaCatalogIndex.shared.liquidGlassIDs.count
        NavigationStack {
            Form {
                Section("Presets & Storage") {
                    LabeledContent("Saved Widgets", value: "\(store.documents.count)")
                    LabeledContent("Built-in Presets", value: "\(FichaPresets.all.count) (\(glassPresetCount) Liquid Glass)")
                    LabeledContent("Curated Themes", value: "\(FichaThemes.all.count) premade · \(themeStore.customThemes.count) custom")
                    LabeledContent("Theme Readability", value: "\(contrastReport.aaCompliantStaticThemes) WCAG AA+ · \(contrastReport.dynamicThemes) Adaptive")
                    if auditReport.totalDocuments > 0 {
                        // A `Label` as the value stretches the whole row on iOS 27, so compose it by hand.
                        LabeledContent("Sizing Health") {
                            let isClean = auditReport.errorCount == 0 && auditReport.warningCount == 0
                            HStack(spacing: 4) {
                                Image(systemName: isClean ? "checkmark.shield.fill" : "exclamationmark.triangle.fill")
                                    .accessibilityHidden(true)
                                Text(isClean
                                    ? "All \(auditReport.totalDocuments) clean"
                                    : "\(auditReport.cleanDocuments)/\(auditReport.totalDocuments) clean · \(auditReport.errorCount)E \(auditReport.warningCount)W")
                            }
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(isClean ? .green : auditReport.errorCount > 0 ? .red : .orange)
                            .monospacedDigit()
                        }
                        LabeledContent("Reload Budget", value: "\(smartStackSummary.optimalBudgetCount)/\(smartStackSummary.totalDocuments) optimal · avg \(Int(smartStackSummary.averageEstimatedDailyReloads.rounded()))/day")
                    }
                    if !FichaStore.isAppGroupAvailable {
                        Label(
                            "The App Group container is unavailable, so widgets cannot see widgets saved in the app. Check the App Groups entitlement and signing.",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.footnote)
                        .foregroundStyle(.orange)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(
                            Text("Warning: The App Group container is unavailable, so widgets cannot see widgets saved in the app. Check the App Groups entitlement and signing.")
                        )
                    }

                    Button("Restore Default Presets", systemImage: "arrow.counterclockwise") {
                        store.restorePresets()
                        WidgetCenter.shared.reloadAllTimelines()
                        restoredBanner = true
                        restoreAnnouncementCount += 1
                    }
                    .accessibilityHint(Text("Adds any missing starter presets without removing existing widgets."))

                    if restoredBanner {
                        Label("Default presets restored.", systemImage: "checkmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(.green)
                            .accessibilityElement(children: .combine)
                            .accessibilityAddTraits(.isStaticText)
                    }

                    Button("Manage Themes", systemImage: "paintpalette") {
                        showingThemeLibrary = true
                    }
                    .accessibilityHint(Text("Browse curated themes, check WCAG contrast, and manage custom themes."))

                    Button("Copy Widget Pack JSON", systemImage: "square.and.arrow.up") {
                        copyLibraryPackToPasteboard()
                    }
                    .disabled(store.documents.isEmpty && themeStore.customThemes.isEmpty)
                    .accessibilityHint(Text("Exports saved widgets and custom themes as a portable .ficha-pack.json bundle to the clipboard."))

                    if let packExportStatus {
                        Label(packExportStatus, systemImage: "checkmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(.green)
                    }
                    if let packExportError {
                        Label(packExportError, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }

                Section("Add a Widget to Your Device") {
                    #if os(macOS)
                    Text("Control-click the desktop, choose Edit Widgets, search for Ficha, and drag a size onto the desktop. Control-click the widget and choose Edit to pick a saved design.")
                    #else
                    Text("Touch and hold the Home Screen, choose to add a widget, search for Ficha, and pick a size. Touch and hold the new widget and choose Edit Widget to pick a saved design.")
                    #endif
                }

                Section("Template Tokens") {
                    SettingsTokenRow(
                        token: "{{date.time}}",
                        description: "24h time (HH:mm)",
                        spokenDescription: "24-hour time, hours and minutes"
                    )
                    SettingsTokenRow(
                        token: "{{date.time12}}",
                        description: "12h time (h:mm a)",
                        spokenDescription: "12-hour time with AM or PM"
                    )
                    SettingsTokenRow(
                        token: "{{date.short}}",
                        description: "Short date (Dec 26)",
                        spokenDescription: "Short date, such as December 26"
                    )
                    SettingsTokenRow(
                        token: "{{date.weekday}}",
                        description: "Full weekday",
                        spokenDescription: "Full weekday name"
                    )
                    SettingsTokenRow(
                        token: "{{date.greeting}}",
                        description: "Time-of-day greeting",
                        spokenDescription: "Greeting based on current time of day"
                    )
                    SettingsTokenRow(
                        token: "{{date.dayPercent}}",
                        description: "Elapsed day percent",
                        spokenDescription: "Percentage of the current day elapsed"
                    )
                    SettingsTokenRow(
                        token: "{{date.yearPercent}}",
                        description: "Elapsed year percent",
                        spokenDescription: "Percentage of the current year elapsed"
                    )
                    SettingsTokenRow(
                        token: "{{key.path|fallback}}",
                        description: "JSON key + fallback",
                        spokenDescription: "JSON key path with fallback value"
                    )
                    SettingsTokenRow(
                        token: "{{countdown.2026-12-31}}",
                        description: "Days until a date",
                        spokenDescription: "Days remaining until a date"
                    )
                    SettingsTokenRow(
                        token: "{{state.myKey}}",
                        description: "Interactive widget state",
                        spokenDescription: "Interactive widget state value"
                    )
                }

                Section("About Ficha") {
                    LabeledContent("License", value: "GPL-3.0-or-later (Free & Open Source)")
                    LabeledContent("Renderer", value: "Native SwiftUI + WidgetKit")
                    if let privacy = URL(string: "https://biermancollective.com/privacy-policy") {
                        Link(destination: privacy) {
                            Label("Privacy Policy", systemImage: "hand.raised")
                        }
                    }
                    if let support = URL(string: "https://github.com/andrew-bierman/ficha/issues") {
                        Link(destination: support) {
                            Label("Support", systemImage: "questionmark.circle")
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .navigationTitle("Settings")
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: restoredBanner)
            .task(id: restoreAnnouncementCount) {
                guard restoreAnnouncementCount > 0 else { return }
                AccessibilityNotification.Announcement("Default presets restored.").post()
                try? await Task.sleep(for: .seconds(3))
                if !Task.isCancelled {
                    restoredBanner = false
                }
            }
            .sheet(isPresented: $showingThemeLibrary) {
                ThemeLibrarySheet(themeStore: themeStore)
                    .formPresentationSizing()
            }
            .onAppear {
                themeStore = FichaThemeStore()
            }
        }
    }

    private func copyLibraryPackToPasteboard() {
        let pack = FichaCatalogPack(
            name: "My Ficha Widgets",
            summary: "Exported from Ficha Settings",
            documents: store.documents,
            themes: themeStore.customThemes
        )
        do {
            let json = try FichaCatalogPackCodec().encode(pack)
            #if canImport(UIKit)
            UIPasteboard.general.string = json
            #elseif canImport(AppKit)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(json, forType: .string)
            #endif
            packExportError = nil
            packExportStatus = "Copied \(pack.documents.count) widgets and \(pack.themes.count) custom themes."
            AccessibilityNotification.Announcement(packExportStatus ?? "Widget pack copied.").post()
        } catch {
            packExportStatus = nil
            packExportError = error.localizedDescription
        }
    }
}

private struct SettingsTokenRow: View {
    let token: String
    let description: String
    let spokenDescription: String
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) {
                Text(token)
                    .font(.body.monospaced())
                    .textSelection(.enabled)
                Text(description)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 2)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text("\(token): \(spokenDescription)"))
        } else {
            LabeledContent {
                Text(description)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
            } label: {
                Text(token)
                    .font(.callout.monospaced())
                    .textSelection(.enabled)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text("\(token): \(spokenDescription)"))
        }
    }
}
