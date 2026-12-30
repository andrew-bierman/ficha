import Foundation
import SwiftUI
import FichaCore
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Interactive Theme Studio for browsing all curated themes, auditing WCAG 2.1 contrast grades,
/// and creating, duplicating, importing, exporting, or deleting custom themes in `FichaThemeStore`.
struct ThemeLibrarySheet: View {
    @Bindable var themeStore: FichaThemeStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var searchText = ""
    @State private var liquidGlassOnly = false
    @State private var statusBanner: String?
    @State private var editingTheme: WidgetTheme?
    @State private var showingImportSheet = false
    @State private var importJSONText = ""
    @State private var importError: String?

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func matches(_ theme: WidgetTheme) -> Bool {
        if liquidGlassOnly && theme.background.type != .liquidGlass {
            return false
        }
        guard !trimmedQuery.isEmpty else { return true }
        return theme.name.localizedCaseInsensitiveContains(trimmedQuery)
            || theme.background.type.rawValue.localizedCaseInsensitiveContains(trimmedQuery)
            || (theme.fontDesign?.rawValue.localizedCaseInsensitiveContains(trimmedQuery) ?? false)
    }

    private var filteredCustomThemes: [WidgetTheme] {
        themeStore.customThemes.filter(matches)
    }

    private var filteredCuratedThemes: [WidgetTheme] {
        FichaThemes.all.filter(matches)
    }

    var body: some View {
        NavigationStack {
            List {
                if let statusBanner {
                    Section {
                        Label(statusBanner, systemImage: "checkmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(.green)
                    }
                }

                Section {
                    Toggle("Liquid Glass Only", systemImage: "sparkles", isOn: $liquidGlassOnly)
                }

                if !filteredCustomThemes.isEmpty {
                    Section("Custom Themes (\(filteredCustomThemes.count))") {
                        ForEach(filteredCustomThemes) { theme in
                            themeRow(theme, isCustom: true)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                themeStore.delete(id: filteredCustomThemes[index].id)
                            }
                        }
                    }
                } else if !themeStore.customThemes.isEmpty && !trimmedQuery.isEmpty {
                    Section("Custom Themes") {
                        Text("No custom themes match \"\(trimmedQuery)\".")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Curated Themes (\(filteredCuratedThemes.count))") {
                    if filteredCuratedThemes.isEmpty {
                        Text("No curated themes match the active filter.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(filteredCuratedThemes) { theme in
                            themeRow(theme, isCustom: false)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search themes")
            .navigationTitle("Theme Library")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .duoDisableVerticalToolbar()
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Menu {
                        Button("New Liquid Glass Theme", systemImage: "sparkles") {
                            createTheme(liquidGlass: true)
                        }
                        Button("New Dark Theme", systemImage: "moon.stars") {
                            createTheme(liquidGlass: false)
                        }
                        Divider()
                        Button("Import Theme JSON", systemImage: "square.and.arrow.down") {
                            importJSONText = ""
                            importError = nil
                            showingImportSheet = true
                        }
                    } label: {
                        Label("Add Theme", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        dismiss()
                    }
                    .keyboardShortcut(.defaultAction)
                }
            }
            .sheet(item: $editingTheme) { theme in
                ThemeEditorSheet(theme: theme) { updated in
                    themeStore.upsert(updated)
                    statusBanner = "Saved \"\(updated.name)\""
                }
                .formPresentationSizing()
            }
            .sheet(isPresented: $showingImportSheet) {
                importThemeSheet
            }
            .task(id: statusBanner) {
                guard statusBanner != nil else { return }
                try? await Task.sleep(for: .seconds(2.5))
                if !Task.isCancelled { statusBanner = nil }
            }
        }
    }

    private func themeRow(_ theme: WidgetTheme, isCustom: Bool) -> some View {
        let contrast = FichaThemeContrastAuditor.audit(theme)
        let rowContent = HStack(spacing: 12) {
            themeSwatch(theme)
            VStack(alignment: .leading, spacing: 3) {
                Text(theme.name)
                    .font(.headline)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                HStack(spacing: 6) {
                    Text(surfaceTitle(theme.background.type))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("·")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    contrastBadge(contrast)
                }
            }
            Spacer(minLength: 0)
            if isCustom {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 3)

        return Group {
            if isCustom {
                Button {
                    editingTheme = theme
                } label: {
                    rowContent
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                rowContent
            }
        }
        .contextMenu {
            if isCustom {
                Button("Edit Theme", systemImage: "slider.horizontal.3") {
                    editingTheme = theme
                }
            }
            Button("Copy Theme JSON", systemImage: "doc.on.doc") {
                copyThemeJSON(theme)
            }
            Button(isCustom ? "Duplicate" : "Duplicate to Custom", systemImage: "plus.square.on.square") {
                duplicateTheme(theme)
            }
            if isCustom {
                Button("Delete", systemImage: "trash", role: .destructive) {
                    themeStore.delete(id: theme.id)
                    statusBanner = "Deleted \"\(theme.name)\""
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func themeSwatch(_ theme: WidgetTheme) -> some View {
        ZStack {
            swatchBackground(theme.background)
            VStack(spacing: 3) {
                Circle()
                    .fill(Color(hex: theme.accentHex) ?? .accentColor)
                    .frame(width: 12, height: 12)
                if let fg = theme.foregroundHex {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Color(hex: fg) ?? .white)
                        .frame(width: 20, height: 3)
                }
            }
        }
        .frame(width: 42, height: 42)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.16), lineWidth: 0.75)
        )
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func swatchBackground(_ background: WidgetBackground) -> some View {
        switch background.type {
        case .solid:
            Color(hex: background.hex ?? "#0F172A") ?? Color(red: 0.06, green: 0.09, blue: 0.16)
        case .gradient:
            LinearGradient(
                colors: [
                    Color(hex: background.startHex ?? "#0F172A") ?? Color(red: 0.06, green: 0.09, blue: 0.16),
                    Color(hex: background.endHex ?? "#1E293B") ?? Color(red: 0.12, green: 0.16, blue: 0.23)
                ],
                startPoint: (background.direction ?? .topLeadingToBottomTrailing).startPoint,
                endPoint: (background.direction ?? .topLeadingToBottomTrailing).endPoint
            )
        case .liquidGlass:
            LinearGradient(
                colors: [
                    Color(red: 0.22, green: 0.45, blue: 0.80).opacity(0.7),
                    Color(red: 0.56, green: 0.34, blue: 0.78).opacity(0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay(.ultraThinMaterial)
        case .system:
            Color.secondary.opacity(0.2)
        }
    }

    @ViewBuilder
    private func contrastBadge(_ result: FichaThemeContrastResult) -> some View {
        let ratioText = result.minimumForegroundContrast.map { String(format: "%.1f:1", $0) }
        switch result.foregroundGrade {
        case .aaa:
            Label(ratioText.map { "AAA \($0)" } ?? "AAA", systemImage: "checkmark.seal.fill")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.green)
                .monospacedDigit()
        case .aa:
            Label(ratioText.map { "AA \($0)" } ?? "AA", systemImage: "checkmark.circle.fill")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.green)
                .monospacedDigit()
        case .aaLarge:
            Label(ratioText.map { "Large \($0)" } ?? "Large", systemImage: "exclamationmark.circle.fill")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.orange)
                .monospacedDigit()
        case .low:
            Label(ratioText.map { "Low \($0)" } ?? "Low", systemImage: "exclamationmark.triangle.fill")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.red)
                .monospacedDigit()
        case .dynamic:
            Label("Adaptive", systemImage: "sparkles")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    private var importThemeSheet: some View {
        NavigationStack {
            Form {
                Section("Paste Theme JSON") {
                    TextEditor(text: $importJSONText)
                        .font(.system(.caption, design: .monospaced))
                        .frame(minHeight: 180)
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                        .accessibilityLabel(Text("Theme JSON"))

                    PasteButton(payloadType: String.self) { strings in
                        if let pasted = strings.first {
                            importJSONText = pasted
                            importError = nil
                        }
                    }
                }
                if let importError {
                    Section {
                        Label(importError, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Import Theme")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .duoDisableVerticalToolbar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { showingImportSheet = false }
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Import", systemImage: "square.and.arrow.down") {
                        importThemeJSON()
                    }
                    .disabled(importJSONText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .keyboardShortcut(.defaultAction)
                }
            }
        }
        .formPresentationSizing()
    }

    // MARK: Actions

    private func createTheme(liquidGlass: Bool) {
        let index = themeStore.customThemes.count + 1
        let theme = WidgetTheme(
            name: liquidGlass ? "Custom Glass \(index)" : "Custom Midnight \(index)",
            background: liquidGlass ? .liquidGlass : .solid("#0B1120"),
            accentHex: liquidGlass ? "#38BDF8" : "#60A5FA",
            foregroundHex: "#F8FAFC",
            fontDesign: .rounded,
            fontWeight: .semibold,
            cornerRadius: liquidGlass ? 20 : 16
        )
        themeStore.upsert(theme)
        editingTheme = theme
    }

    private func duplicateTheme(_ theme: WidgetTheme) {
        var copy = theme
        copy.id = UUID()
        copy.name = "\(theme.name) Copy"
        themeStore.upsert(copy)
        statusBanner = "Saved \"\(copy.name)\""
    }

    private func copyThemeJSON(_ theme: WidgetTheme) {
        do {
            let json = try themeStore.exportJSON(theme)
            #if canImport(UIKit)
            UIPasteboard.general.string = json
            #elseif canImport(AppKit)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(json, forType: .string)
            #endif
            statusBanner = "Copied JSON for \"\(theme.name)\""
        } catch {
            statusBanner = error.localizedDescription
        }
    }

    private func importThemeJSON() {
        do {
            let imported = try themeStore.importJSON(importJSONText)
            statusBanner = "Imported \"\(imported.name)\""
            showingImportSheet = false
        } catch {
            importError = error.localizedDescription
        }
    }

    private func surfaceTitle(_ kind: WidgetBackground.Kind) -> String {
        switch kind {
        case .solid: "Solid"
        case .gradient: "Gradient"
        case .system: "System"
        case .liquidGlass: "Liquid Glass"
        }
    }
}
