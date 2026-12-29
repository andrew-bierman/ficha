import SwiftUI
import FichaCore
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Monospaced JSON editor for the builder's JSON mode: live `FichaValidator` diagnostics,
/// Format/Copy/Share actions, and an inline sample-data tester.
struct BuilderJSONEditor: View {
    @Binding var jsonText: String
    let validationErrors: [FichaValidationError]
    @Binding var sampleJSONText: String
    let documentName: String
    let onJSONChange: (String) -> Void
    let onSampleJSONChange: (String) -> Void
    let onFormat: () -> Void

    @State private var copied = false

    private enum SampleStatus {
        case empty
        case valid
        case invalid
    }

    private var sampleStatus: SampleStatus {
        let trimmed = sampleJSONText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .empty }
        guard let data = trimmed.data(using: .utf8),
              (try? JSONSerialization.jsonObject(with: data)) is [String: Any] else {
            return .invalid
        }
        return .valid
    }

    var body: some View {
        Group {
            Section("Declarative JSON Spec") {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        actionButtons
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        actionButtons
                    }
                }
                .task(id: copied) {
                    guard copied else { return }
                    try? await Task.sleep(for: .seconds(2))
                    if !Task.isCancelled { copied = false }
                }

                TextEditor(text: $jsonText)
                    .font(.system(.caption, design: .monospaced))
                    .frame(minHeight: 280)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityLabel("Widget JSON spec")
                    .onChange(of: jsonText) { _, newJSON in
                        onJSONChange(newJSON)
                    }

                if validationErrors.isEmpty {
                    Label("Valid Ficha JSON spec", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                } else {
                    ForEach(validationErrors.indices, id: \.self) { index in
                        Label(validationErrors[index].localizedDescription, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }

            Section("Sample Data Tester") {
                TextEditor(text: $sampleJSONText)
                    .font(.system(.caption, design: .monospaced))
                    .frame(minHeight: 100)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityLabel("Sample data JSON")
                    .onChange(of: sampleJSONText) { _, newText in
                        onSampleJSONChange(newText)
                    }

                switch sampleStatus {
                case .empty:
                    Label("Leave empty to preview defaults", systemImage: "info.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                case .valid:
                    Label("Valid sample JSON", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                case .invalid:
                    Label("Sample data is not valid JSON", systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
    }

    @ViewBuilder
    private var actionButtons: some View {
        Button("Format", systemImage: "text.alignleft", action: onFormat)
            .buttonStyle(.bordered)
            .controlSize(.small)

        Button {
            copyJSON()
        } label: {
            Label(copied ? "Copied" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .disabled(jsonText.isEmpty)

        ShareLink(item: jsonText, subject: Text(documentName)) {
            Label("Share", systemImage: "square.and.arrow.up")
                .font(.caption.weight(.semibold))
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private func copyJSON() {
        #if canImport(UIKit)
        UIPasteboard.general.string = jsonText
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(jsonText, forType: .string)
        #endif
        copied = true
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            if !Task.isCancelled {
                copied = false
            }
        }
    }
}
