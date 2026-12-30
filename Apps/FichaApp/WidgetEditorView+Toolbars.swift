import SwiftUI
import FichaCore
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

extension WidgetEditorView {
    @ToolbarContentBuilder
    var editorToolbarContent: some ToolbarContent {
        #if os(iOS) && compiler(>=6.4)
        if #available(iOS 27.0, *) {
            ToolbarItemGroup(placement: .bottomBar) {
                Button("Undo", systemImage: "arrow.uturn.backward") {
                    builder.undo()
                }
                .keyboardShortcut("z", modifiers: .command)
                .disabled(!builder.canUndo)
                Button("Redo", systemImage: "arrow.uturn.forward") {
                    builder.redo()
                }
                .keyboardShortcut("z", modifiers: [.command, .shift])
                .disabled(!builder.canRedo)
            }
            ToolbarItem(placement: .topBarPinnedTrailing) {
                Button(
                    "Save",
                    systemImage: hasUnsavedChanges ? "checkmark.circle.fill" : "checkmark",
                    action: saveChanges
                )
                .keyboardShortcut("s", modifiers: .command)
                .disabled(!builder.jsonErrors.isEmpty)
                .accessibilityValue(hasUnsavedChanges ? "Unsaved changes" : "Saved")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Export JSON", systemImage: "square.and.arrow.up") {
                    showingExportSheet = true
                }
                .keyboardShortcut("e", modifiers: .command)
            }
            ToolbarOverflowMenu {
                Button("Add Component", systemImage: "plus.rectangle.on.rectangle") {
                    showingAddComponentSheet = true
                }
                .keyboardShortcut("a", modifiers: [.command, .shift])
                Button("Document Inspector", systemImage: "slider.horizontal.3") {
                    showingDocumentInspector = true
                }
                .keyboardShortcut("i", modifiers: .command)
                Button("Refresh Preview", systemImage: "arrow.clockwise") {
                    Task { await refreshPreviewDataAndImages() }
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                Button("Revert Changes", systemImage: "arrow.uturn.backward.circle", role: .destructive) {
                    revertChanges()
                }
                .disabled(!hasUnsavedChanges)
                Button("Visual Mode", systemImage: "rectangle.3.group") {
                    studioMode = .visual
                }
                .keyboardShortcut("1", modifiers: .command)
                Button("JSON Mode", systemImage: "curlybraces") {
                    studioMode = .json
                }
                .keyboardShortcut("2", modifiers: .command)
                Button("JSON Schema", systemImage: "doc.text.magnifyingglass") {
                    showingSchemaHelp = true
                }
            }
        } else {
            editorFallbackToolbar
        }
        #else
        editorFallbackToolbar
        #endif
    }

    @ViewBuilder
    var nodeInspectorSheet: some View {
        if let path = builder.selectedPath, let node = builder.node(at: path) {
            NodeInspectorView(
                node: nodeBinding(at: path, fallback: node),
                accentHex: builder.document.resolvedAccentHex,
                sampleJSON: sampleJSONText,
                onChange: {}
            )
            .formPresentationSizing()
        } else {
            NavigationStack {
                ContentUnavailableView(
                    "No Layer Selected",
                    systemImage: "square.stack.3d.up",
                    description: Text("Select a layer in Visual mode to edit its properties.")
                )
                .navigationTitle("Node Inspector")
                #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
                #endif
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark") { showingNodeInspector = false }
                            .keyboardShortcut(.defaultAction)
                    }
                }
                .duoDisableVerticalToolbar()
            }
            .formPresentationSizing()
        }
    }

    var exportSheet: some View {
        NavigationStack {
            ScrollView {
                Text(builder.jsonText)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .navigationTitle("Export JSON")
            .task(id: copyExportFeedbackToken) {
                guard copiedExportJSON else { return }
                try? await Task.sleep(for: .seconds(1.8))
                if !Task.isCancelled { copiedExportJSON = false }
            }
            .toolbar {
                #if os(iOS) && compiler(>=6.4)
                if #available(iOS 27.0, *) {
                    ToolbarItemGroup(placement: .topBarLeading) {
                        exportShareLink
                        exportCopyButton
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark") { showingExportSheet = false }
                            .keyboardShortcut(.defaultAction)
                    }
                } else {
                    exportSheetFallbackToolbar
                }
                #else
                exportSheetFallbackToolbar
                #endif
            }
            .onDisappear { copiedExportJSON = false }
        }
        .formPresentationSizing()
    }

    @ToolbarContentBuilder
    private var editorFallbackToolbar: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button(
                "Save",
                systemImage: hasUnsavedChanges ? "checkmark.circle.fill" : "checkmark",
                action: saveChanges
            )
            .keyboardShortcut("s", modifiers: .command)
            .disabled(!builder.jsonErrors.isEmpty)
            .accessibilityValue(hasUnsavedChanges ? "Unsaved changes" : "Saved")
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Undo", systemImage: "arrow.uturn.backward") {
                builder.undo()
            }
            .keyboardShortcut("z", modifiers: .command)
            .disabled(!builder.canUndo)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Redo", systemImage: "arrow.uturn.forward") {
                builder.redo()
            }
            .keyboardShortcut("z", modifiers: [.command, .shift])
            .disabled(!builder.canRedo)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Add Component", systemImage: "plus.rectangle.on.rectangle") {
                showingAddComponentSheet = true
            }
            .keyboardShortcut("a", modifiers: [.command, .shift])
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Export JSON", systemImage: "square.and.arrow.up") {
                showingExportSheet = true
            }
            .keyboardShortcut("e", modifiers: .command)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Document Inspector", systemImage: "slider.horizontal.3") {
                showingDocumentInspector = true
            }
            .keyboardShortcut("i", modifiers: .command)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Refresh Preview", systemImage: "arrow.clockwise") {
                Task { await refreshPreviewDataAndImages() }
            }
            .keyboardShortcut("r", modifiers: [.command, .shift])
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Revert Changes", systemImage: "arrow.uturn.backward.circle", role: .destructive) {
                revertChanges()
            }
            .disabled(!hasUnsavedChanges)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Visual Mode", systemImage: "rectangle.3.group") {
                studioMode = .visual
            }
            .keyboardShortcut("1", modifiers: .command)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("JSON Mode", systemImage: "curlybraces") {
                studioMode = .json
            }
            .keyboardShortcut("2", modifiers: .command)
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("JSON Schema", systemImage: "doc.text.magnifyingglass") {
                showingSchemaHelp = true
            }
        }
    }

    @ToolbarContentBuilder
    private var exportSheetFallbackToolbar: some ToolbarContent {
        #if os(iOS)
        ToolbarItemGroup(placement: .topBarLeading) {
            exportShareLink
            exportCopyButton
        }
        #else
        ToolbarItemGroup(placement: .cancellationAction) {
            exportShareLink
            exportCopyButton
        }
        #endif
        ToolbarItem(placement: .confirmationAction) {
            Button("Done", systemImage: "checkmark") { showingExportSheet = false }
                .keyboardShortcut(.defaultAction)
        }
    }

    private var exportShareLink: some View {
        ShareLink(item: builder.jsonText, subject: Text(builder.document.name)) {
            Label("Share", systemImage: "square.and.arrow.up")
        }
    }

    private var exportCopyButton: some View {
        Button(
            copiedExportJSON ? "Copied" : "Copy",
            systemImage: copiedExportJSON ? "checkmark" : "doc.on.doc"
        ) {
            copyExportJSONToPasteboard()
        }
    }

    private func copyExportJSONToPasteboard() {
        #if canImport(UIKit)
        UIPasteboard.general.string = builder.jsonText
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(builder.jsonText, forType: .string)
        #endif
        copiedExportJSON = true
        copyExportFeedbackToken += 1
    }
}
