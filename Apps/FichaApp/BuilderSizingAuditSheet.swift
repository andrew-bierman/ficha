import SwiftUI
import FichaCore

/// Sheet presenting the active `FichaFamilySizingPolicy` geometry limits alongside every
/// live `FichaLayoutAuditor` finding and deterministic `FichaLayoutAutofixer` preview.
struct BuilderSizingAuditSheet: View {
    let document: WidgetDocument
    let activeFamily: WidgetFamilyKind
    let allFindings: [FichaLayoutFinding]
    let onApplyAutofix: ((WidgetDocument) -> Void)?
    @Environment(\.dismiss) private var dismiss
    @State private var cachedAutofix: FichaLayoutAutofixResult

    init(
        document: WidgetDocument,
        activeFamily: WidgetFamilyKind,
        allFindings: [FichaLayoutFinding],
        onApplyAutofix: ((WidgetDocument) -> Void)?
    ) {
        self.document = document
        self.activeFamily = activeFamily
        self.allFindings = allFindings
        self.onApplyAutofix = onApplyAutofix
        self._cachedAutofix = State(initialValue: FichaLayoutAutofixer.fix(document))
    }

    private var partitionedFindings: (active: [FichaLayoutFinding], other: [FichaLayoutFinding]) {
        var active: [FichaLayoutFinding] = []
        var other: [FichaLayoutFinding] = []
        active.reserveCapacity(allFindings.count)
        for finding in allFindings {
            if finding.family == activeFamily {
                active.append(finding)
            } else {
                other.append(finding)
            }
        }
        return (active, other)
    }

    var body: some View {
        let policy = FichaFamilySizingPolicy.policy(for: activeFamily)
        let autofixResult = cachedAutofix
        let findings = partitionedFindings
        NavigationStack {
            List {
                if !autofixResult.appliedFixes.isEmpty {
                    let fixCount = autofixResult.appliedFixes.count
                    Section("Auto-Fix Available") {
                        if let onApplyAutofix {
                            Button(
                                "Auto-Fix \(fixCount) Sizing \(fixCount == 1 ? "Issue" : "Issues")",
                                systemImage: "wand.and.stars"
                            ) {
                                onApplyAutofix(autofixResult.document)
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        ForEach(Array(autofixResult.appliedFixes.prefix(6).enumerated()), id: \.offset) { _, action in
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(action.family.displayName) · \(ruleDisplayName(action.rule))")
                                    .font(.caption.weight(.semibold))
                                Text(action.description)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 1)
                        }
                        if fixCount > 6 {
                            Text("+\(fixCount - 6) additional auto-fixes")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("\(activeFamily.displayName) Sizing Policy") {
                    LabeledContent("Canvas Size") {
                        Text("\(Int(policy.previewSize.width)) × \(Int(policy.previewSize.height)) pt")
                            .monospacedDigit()
                    }
                    LabeledContent("Root Padding") {
                        Text("\(Int(policy.minRootPadding))–\(Int(policy.maxRootPadding)) pt")
                            .monospacedDigit()
                    }
                    LabeledContent("Max Font Size") {
                        Text("\(Int(policy.maxFontSize)) pt")
                            .monospacedDigit()
                    }
                    LabeledContent("Max Grid Columns") {
                        Text("\(policy.maxGridColumns)")
                            .monospacedDigit()
                    }
                }

                Section("\(activeFamily.displayName) Findings") {
                    if findings.active.isEmpty {
                        Label("All sizing and layout checks passed for \(activeFamily.displayName).", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    } else {
                        ForEach(Array(findings.active.enumerated()), id: \.offset) { _, finding in
                            findingRow(finding)
                        }
                    }
                }

                if !findings.other.isEmpty {
                    Section("Other Family Overrides") {
                        ForEach(Array(findings.other.enumerated()), id: \.offset) { _, finding in
                            findingRow(finding, showFamily: true)
                        }
                    }
                }
            }
            .navigationTitle("Sizing Audit")
            .duoDisableVerticalToolbar()
            .onChange(of: document) { _, updated in
                cachedAutofix = FichaLayoutAutofixer.fix(updated)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func findingRow(_ finding: FichaLayoutFinding, showFamily: Bool = false) -> some View {
        let isError = finding.severity == .error
        let pathText = finding.nodePath.isEmpty
            ? "root"
            : "root." + finding.nodePath.map(String.init).joined(separator: ".")
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: isError ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                    .foregroundStyle(isError ? .red : .orange)
                Text(ruleDisplayName(finding.rule))
                    .font(.subheadline.weight(.semibold))
                Spacer(minLength: 0)
                Text(showFamily ? "\(finding.family.displayName) · \(pathText)" : pathText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .monospaced()
            }
            Text(finding.message)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private func ruleDisplayName(_ rule: FichaLayoutRule) -> String {
        switch rule {
        case .edgePadding: "Edge Padding"
        case .doubleRootPadding: "Double Root Padding"
        case .frameOverflow: "Frame Overflow"
        case .fontTooLarge: "Font Ceiling"
        case .gridTooDense: "Grid Density"
        case .badgeMissingText: "Badge Text"
        case .gaugeInvalid: "Gauge Contract"
        case .buttonAccidentalActionLabel: "Button Label"
        case .liquidGlassUnpaddedSurface: "Liquid Glass Padding"
        case .unresolvedSampleToken: "Unresolved Token"
        case .chartInvalid: "Chart Series"
        case .imageMissingURL: "Image URL"
        case .actionMissingURL: "Webhook URL"
        }
    }
}
