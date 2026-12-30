import SwiftUI
import Observation
import FichaCore
import WidgetKit

/// Dedicated modal sheet for importing either a single Ficha widget JSON document or a
/// `.ficha-pack.json` catalog bundle.
///
/// Decoding and layout-audit preflight run asynchronously on a debounced `.task(id:)` instead of
/// synchronously inside SwiftUI `body`, keeping text entry responsive even for large catalog packs.
struct WidgetImportSheet: View {
    @Bindable var store: FichaStore
    let onImported: (UUID) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var importJSONText = ""
    @State private var importOverwriteExisting = true
    @State private var importError: String?
    @State private var inspection = ImportInspection.empty

    private var trimmedInputIsEmpty: Bool {
        importJSONText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        let isPackPayload = inspection.isPackPayload
        NavigationStack {
            Form {
                Section("Paste Widget or Pack JSON") {
                    TextEditor(text: $importJSONText)
                        .font(.system(.caption, design: .monospaced))
                        .frame(minHeight: 220)
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                        .accessibilityLabel(Text("Widget or pack JSON"))
                        .accessibilityHint(Text("Paste a Ficha widget JSON document or a .ficha-pack.json catalog pack"))

                    HStack {
                        PasteButton(payloadType: String.self) { strings in
                            if let pasted = strings.first {
                                importJSONText = pasted
                                importError = nil
                            }
                        }
                        .accessibilityHint(Text("Pastes widget or pack JSON from the clipboard"))

                        Spacer()

                        if !importJSONText.isEmpty {
                            Button("Clear", systemImage: "xmark.circle") {
                                importJSONText = ""
                                importError = nil
                                inspection = .empty
                            }
                            .buttonStyle(.borderless)
                            .foregroundStyle(.secondary)
                        }
                    }
                }

                if isPackPayload {
                    Section("Catalog Pack") {
                        if let pack = inspection.packSummary {
                            LabeledContent("Pack", value: pack.name)
                            LabeledContent(
                                "Contents",
                                value: "\(pack.documentCount) widgets · \(pack.themeCount) themes"
                            )
                            LabeledContent("Sizing Health") {
                                if pack.isProductionReady {
                                    Label("Production Ready", systemImage: "checkmark.seal.fill")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(.green)
                                } else {
                                    Label(
                                        "\(pack.errorCount)E · \(pack.warningCount)W",
                                        systemImage: "exclamationmark.triangle.fill"
                                    )
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(pack.errorCount > 0 ? .red : .orange)
                                    .monospacedDigit()
                                }
                            }
                        } else {
                            Text("Detected .ficha-pack.json bundle. Tap Import Pack to validate.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Toggle("Overwrite Existing Widgets", isOn: $importOverwriteExisting)
                    }
                } else if let widget = inspection.widgetSummary {
                    Section("Widget Preview") {
                        LabeledContent("Name", value: widget.name)
                        LabeledContent("Sizes", value: widget.sizeSummary)
                        if widget.isLiquidGlass {
                            LabeledContent("Style") {
                                Label("Liquid Glass", systemImage: "sparkles")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                if let importError {
                    Section {
                        Label(importError, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                            .font(.footnote)
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(Text("Import error: \(importError)"))
                    }
                }
            }
            .formStyle(.grouped)
            #if os(iOS)
            .scrollDismissesKeyboard(.interactively)
            #endif
            .navigationTitle(isPackPayload ? "Import Pack" : "Import JSON")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(
                        isPackPayload ? "Import Pack" : "Import",
                        systemImage: "square.and.arrow.down",
                        action: importJSON
                    )
                    .disabled(trimmedInputIsEmpty)
                    .keyboardShortcut(.defaultAction)
                }
            }
            .duoDisableVerticalToolbar()
            .task(id: importJSONText) {
                let candidate = importJSONText
                if candidate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    inspection = .empty
                    return
                }
                try? await Task.sleep(for: .milliseconds(150))
                guard !Task.isCancelled else { return }
                let result = await Task.detached(priority: .userInitiated) {
                    Self.inspect(candidate)
                }.value
                guard !Task.isCancelled else { return }
                inspection = result
            }
            .task(id: importError) {
                guard let importError else { return }
                AccessibilityNotification.Announcement("Import error: \(importError)").post()
            }
        }
        .formPresentationSizing()
    }

    private func importJSON() {
        do {
            if FichaCatalogPackCodec.looksLikePackJSON(importJSONText) {
                let summary = try FichaCatalogPackCodec().importPack(
                    importJSONText,
                    into: store,
                    themeStore: FichaThemeStore(),
                    overwriteExisting: importOverwriteExisting
                )
                WidgetCenter.shared.reloadAllTimelines()
                if let firstID = summary.importedDocumentIDs.first {
                    onImported(firstID)
                }
                let importedCount = summary.importedDocumentIDs.count
                AccessibilityNotification.Announcement(
                    "Imported \(importedCount) \(importedCount == 1 ? "widget" : "widgets") from \(summary.packName)."
                ).post()
                dismiss()
            } else {
                let document = try store.importJSON(importJSONText)
                WidgetCenter.shared.reloadAllTimelines()
                onImported(document.id)
                dismiss()
            }
        } catch {
            importError = error.localizedDescription
        }
    }

    private nonisolated static func inspect(_ rawText: String) -> ImportInspection {
        let isPack = FichaCatalogPackCodec.looksLikePackJSON(rawText)
        if isPack {
            let codec = FichaCatalogPackCodec()
            guard let decoded = try? codec.decode(rawText) else {
                return ImportInspection(isPackPayload: true, packSummary: nil, widgetSummary: nil)
            }
            let preflight = codec.preflight(decoded)
            return ImportInspection(
                isPackPayload: true,
                packSummary: PackSummary(
                    name: decoded.name,
                    documentCount: decoded.documents.count,
                    themeCount: decoded.themes.count,
                    isProductionReady: preflight.isProductionReady,
                    errorCount: preflight.layoutReport.errorCount,
                    warningCount: preflight.layoutReport.warningCount
                ),
                widgetSummary: nil
            )
        }

        if case .success(let document) = FichaValidator().validateJSON(rawText) {
            let extraSizes = document.familyLayouts?.keys.reduce(into: 0) { count, family in
                if family != document.family { count += 1 }
            } ?? 0
            let sizeSummary = extraSizes > 0
                ? "\(document.family.displayName) +\(extraSizes)"
                : document.family.displayName
            return ImportInspection(
                isPackPayload: false,
                packSummary: nil,
                widgetSummary: WidgetSummary(
                    name: document.name,
                    sizeSummary: sizeSummary,
                    isLiquidGlass: document.resolvedBackground.type == .liquidGlass
                )
            )
        }

        return .empty
    }
}

private struct ImportInspection: Equatable, Sendable {
    let isPackPayload: Bool
    let packSummary: PackSummary?
    let widgetSummary: WidgetSummary?

    static let empty = ImportInspection(isPackPayload: false, packSummary: nil, widgetSummary: nil)
}

private struct PackSummary: Equatable, Sendable {
    let name: String
    let documentCount: Int
    let themeCount: Int
    let isProductionReady: Bool
    let errorCount: Int
    let warningCount: Int
}

private struct WidgetSummary: Equatable, Sendable {
    let name: String
    let sizeSummary: String
    let isLiquidGlass: Bool
}
