import SwiftUI
import FichaCore
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Monospaced JSON editor for the builder's JSON mode: live `FichaValidator` diagnostics,
/// Format/Minify/Copy/Paste/Share actions, byte-budget readout, and an inline sample-data tester.
struct BuilderJSONEditor: View {
    @Binding var jsonText: String
    let validationErrors: [FichaValidationError]
    @Binding var sampleJSONText: String
    let documentName: String
    let onJSONChange: (String) -> Void
    let onSampleJSONChange: (String) -> Void
    let onFormat: () -> Void

    @State private var copiedKind: CopyKind? = nil
    @State private var copyFeedbackToken = 0
    @State private var cachedSampleStatus: SampleStatus = .empty

    private enum CopyKind: Equatable {
        case spec
        case errors
    }

    private enum SampleStatus: Equatable {
        case empty
        case valid
        case invalid
    }

    private var jsonByteCount: Int { jsonText.utf8.count }

    private var jsonLineCount: Int {
        guard !jsonText.isEmpty else { return 0 }
        var lines = 1
        for byte in jsonText.utf8 where byte == 0x0A {
            lines += 1
        }
        return lines
    }

    private var budgetFraction: Double {
        Double(jsonByteCount) / Double(FichaValidator.maxInputBytes)
    }

    private var budgetTint: Color {
        if budgetFraction > 1.0 { return .red }
        if budgetFraction > 0.8 { return .orange }
        return .secondary
    }

    private var budgetSummary: String {
        let kb = Double(jsonByteCount) / 1024.0
        let maxKB = FichaValidator.maxInputBytes / 1024
        let sizeText = kb < 10 ? String(format: "%.1f KB", kb) : "\(Int(kb.rounded())) KB"
        return "\(jsonLineCount) lines · \(sizeText) / \(maxKB) KB"
    }

    var body: some View {
        Group {
            Section {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        actionButtons
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        actionButtons
                    }
                }
                .task(id: copyFeedbackToken) {
                    guard copiedKind != nil else { return }
                    try? await Task.sleep(for: .seconds(1.8))
                    if !Task.isCancelled { copiedKind = nil }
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

                HStack {
                    if validationErrors.isEmpty {
                        Label("Valid Ficha JSON spec", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    } else {
                        Label(
                            "\(validationErrors.count) validation \(validationErrors.count == 1 ? "issue" : "issues")",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.red)
                    }
                    Spacer()
                    if !validationErrors.isEmpty {
                        Button(
                            copiedKind == .errors ? "Copied" : "Copy Issues",
                            systemImage: copiedKind == .errors ? "checkmark" : "doc.on.doc"
                        ) {
                            let report = validationErrors
                                .map(\.localizedDescription)
                                .joined(separator: "\n")
                            copyToPasteboard(report, kind: .errors)
                        }
                        .font(.caption)
                        .buttonStyle(.borderless)
                    }
                }

                if !validationErrors.isEmpty {
                    ForEach(validationErrors.indices, id: \.self) { index in
                        Label(validationErrors[index].localizedDescription, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            } header: {
                HStack {
                    Text("Declarative JSON Spec")
                    Spacer()
                    Text(budgetSummary)
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(budgetTint)
                }
            }

            Section {
                TextEditor(text: $sampleJSONText)
                    .font(.system(.caption, design: .monospaced))
                    .frame(minHeight: 100)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityLabel("Sample data JSON")
                    .onAppear { cachedSampleStatus = Self.evaluateSampleStatus(sampleJSONText) }
                    .onChange(of: sampleJSONText) { _, newText in
                        cachedSampleStatus = Self.evaluateSampleStatus(newText)
                        onSampleJSONChange(newText)
                    }

                HStack {
                    switch cachedSampleStatus {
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
                    Spacer()
                    if cachedSampleStatus == .valid {
                        Button("Format", systemImage: "text.alignleft") {
                            formatSampleJSON()
                        }
                        .font(.caption)
                        .buttonStyle(.borderless)
                    }
                }
            } header: {
                Text("Sample Data Tester")
            }
        }
    }

    @ViewBuilder
    private var actionButtons: some View {
        Button("Format", systemImage: "text.alignleft", action: onFormat)
            .buttonStyle(.bordered)
            .controlSize(.small)

        Button("Minify", systemImage: "arrow.down.right.and.arrow.up.left") {
            minifyJSON()
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .disabled(jsonText.isEmpty)

        Button {
            copyToPasteboard(jsonText, kind: .spec)
        } label: {
            Label(copiedKind == .spec ? "Copied" : "Copy", systemImage: copiedKind == .spec ? "checkmark" : "doc.on.doc")
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .disabled(jsonText.isEmpty)

        Button("Paste", systemImage: "doc.on.clipboard") {
            pasteJSON()
        }
        .buttonStyle(.bordered)
        .controlSize(.small)

        ShareLink(item: jsonText, subject: Text(documentName)) {
            Label("Share", systemImage: "square.and.arrow.up")
                .font(.caption.weight(.semibold))
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private static func evaluateSampleStatus(_ text: String) -> SampleStatus {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .empty }
        guard let data = trimmed.data(using: .utf8),
              (try? JSONSerialization.jsonObject(with: data)) is [String: Any] else {
            return .invalid
        }
        return .valid
    }

    private func minifyJSON() {
        guard let data = jsonText.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data),
              let compact = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]) else {
            return
        }
        let minified = String(decoding: compact, as: UTF8.self)
        jsonText = minified
        onJSONChange(minified)
    }

    private func formatSampleJSON() {
        guard let data = sampleJSONText.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data),
              let pretty = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]) else {
            return
        }
        let formatted = String(decoding: pretty, as: UTF8.self)
        sampleJSONText = formatted
        cachedSampleStatus = .valid
        onSampleJSONChange(formatted)
    }

    private func pasteJSON() {
        let pasted: String?
        #if canImport(UIKit)
        pasted = UIPasteboard.general.string
        #elseif canImport(AppKit)
        pasted = NSPasteboard.general.string(forType: .string)
        #else
        pasted = nil
        #endif
        guard let pasted, !pasted.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        jsonText = pasted
        onJSONChange(pasted)
    }

    private func copyToPasteboard(_ text: String, kind: CopyKind) {
        #if canImport(UIKit)
        UIPasteboard.general.string = text
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
        copiedKind = kind
        copyFeedbackToken += 1
    }
}
