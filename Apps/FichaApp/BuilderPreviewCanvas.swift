import SwiftUI
import FichaCore

/// Preview color-scheme override for the builder canvas (does not change the saved document).
enum BuilderPreviewColorScheme: String, CaseIterable, Identifiable {
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var swiftScheme: ColorScheme {
        switch self {
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Preview backdrop swatch shown behind the widget canvas.
enum BuilderPreviewBackdrop: String, CaseIterable, Identifiable {
    case wallpaper
    case dark
    case light
    case standBy

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .wallpaper: "Wallpaper"
        case .dark: "Dark"
        case .light: "Light"
        case .standBy: "StandBy"
        }
    }

    var systemImage: String {
        switch self {
        case .wallpaper: "photo.on.rectangle"
        case .dark: "moon"
        case .light: "sun.max"
        case .standBy: "bed.double.fill"
        }
    }
}

/// Pinned live-preview header for the Visual|JSON studio: family switcher, family override
/// fork/remove controls, live `FichaLayoutAuditor` sizing health indicator, Light/Dark preview
/// scheme toggle, backdrop swatch toggle (including StandBy), and the scaled live widget canvas.
struct BuilderPreviewCanvas<PreviewContent: View>: View {
    let document: WidgetDocument
    @Binding var previewFamily: WidgetFamilyKind
    @Binding var colorScheme: BuilderPreviewColorScheme
    @Binding var backdrop: BuilderPreviewBackdrop
    let maxPreviewWidth: CGFloat
    let onAddOverride: (WidgetFamilyKind) -> Void
    let onRemoveOverride: (WidgetFamilyKind) -> Void
    let onApplyAutofix: ((WidgetDocument) -> Void)?
    private let previewContent: (WidgetFamilyKind) -> PreviewContent
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showingSizingAuditSheet = false

    init(
        document: WidgetDocument,
        previewFamily: Binding<WidgetFamilyKind>,
        colorScheme: Binding<BuilderPreviewColorScheme>,
        backdrop: Binding<BuilderPreviewBackdrop>,
        maxPreviewWidth: CGFloat = 190,
        onAddOverride: @escaping (WidgetFamilyKind) -> Void,
        onRemoveOverride: @escaping (WidgetFamilyKind) -> Void,
        onApplyAutofix: ((WidgetDocument) -> Void)? = nil,
        @ViewBuilder previewContent: @escaping (WidgetFamilyKind) -> PreviewContent
    ) {
        self.document = document
        self._previewFamily = previewFamily
        self._colorScheme = colorScheme
        self._backdrop = backdrop
        self.maxPreviewWidth = maxPreviewWidth
        self.onAddOverride = onAddOverride
        self.onRemoveOverride = onRemoveOverride
        self.onApplyAutofix = onApplyAutofix
        self.previewContent = previewContent
    }

    private var overrideFamily: WidgetFamilyKind { previewFamily }

    private var hasOverride: Bool {
        document.familyLayouts?[overrideFamily] != nil
    }

    private var canAddOverride: Bool {
        overrideFamily != document.family && !hasOverride
    }

    private func auditDocumentForPreview() -> [FichaLayoutFinding] {
        var target = document
        if previewFamily != document.family && document.familyLayouts?[previewFamily] == nil {
            var layouts = document.familyLayouts ?? [:]
            layouts[previewFamily] = document.root
            target.familyLayouts = layouts
        }
        return FichaLayoutAuditor().audit(target)
    }

    var body: some View {
        let auditFindings = auditDocumentForPreview()
        VStack(spacing: 8) {
            controls
            previewSurface
            sizingHealthRow(allFindings: auditFindings)
            Divider()
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(.regularMaterial)
        .sheet(isPresented: $showingSizingAuditSheet) {
            BuilderSizingAuditSheet(
                document: document,
                activeFamily: previewFamily,
                allFindings: auditFindings,
                onApplyAutofix: onApplyAutofix
            )
            .formPresentationSizing()
        }
    }

    private var controls: some View {
        VStack(spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    familyPicker
                    Spacer(minLength: 0)
                    overrideButton
                }
                VStack(alignment: .leading, spacing: 6) {
                    familyPicker
                    overrideButton
                }
            }

            Picker("Color Scheme", selection: $colorScheme) {
                ForEach(BuilderPreviewColorScheme.allCases) { scheme in
                    Text(scheme.displayName).tag(scheme)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .accessibilityLabel(Text("Preview color scheme"))

            ViewThatFits(in: .horizontal) {
                backdropContainer(scrollable: false)
                backdropContainer(scrollable: true)
            }
        }
    }

    @ViewBuilder
    private func backdropContainer(scrollable: Bool) -> some View {
        if scrollable {
            ScrollView(.horizontal, showsIndicators: false) {
                backdropGlassRow(expandEqually: false)
                    .padding(.horizontal, 1)
            }
            .accessibilityLabel(Text("Preview backdrop"))
        } else {
            backdropGlassRow(expandEqually: true)
                .accessibilityLabel(Text("Preview backdrop"))
        }
    }

    @ViewBuilder
    private func backdropGlassRow(expandEqually: Bool) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            GlassEffectContainer(spacing: 6) {
                backdropChipRow(expandEqually: expandEqually)
            }
        } else {
            backdropChipRow(expandEqually: expandEqually)
        }
    }

    private func backdropChipRow(expandEqually: Bool) -> some View {
        HStack(spacing: 6) {
            ForEach(BuilderPreviewBackdrop.allCases) { option in
                backdropChip(option, expandEqually: expandEqually)
            }
        }
    }

    private func backdropChip(_ option: BuilderPreviewBackdrop, expandEqually: Bool) -> some View {
        let isSelected = backdrop == option
        return Button {
            backdrop = option
        } label: {
            Label(option.displayName, systemImage: option.systemImage)
                .font(.caption2.weight(isSelected ? .semibold : .regular))
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .frame(maxWidth: expandEqually ? .infinity : nil)
                .foregroundStyle(isSelected ? Color.primary : Color.secondary)
                .modifier(LiquidGlassBackdropChipModifier(isSelected: isSelected))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("\(option.displayName) backdrop"))
        .accessibilityAddTraits(isSelected ? .isSelected : AccessibilityTraits())
    }

    private var familyPicker: some View {
        Picker("Preview Family", selection: $previewFamily) {
            ForEach(WidgetFamilyKind.allCases) { family in
                Text(family.displayName).tag(family)
            }
        }
        .pickerStyle(.menu)
        .accessibilityLabel(Text("Preview family"))
    }

    @ViewBuilder
    private var overrideButton: some View {
        if hasOverride {
            Button("Remove Override", systemImage: "trash") {
                onRemoveOverride(overrideFamily)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .accessibilityLabel(Text("Remove \(overrideFamily.displayName) override"))
        } else if canAddOverride {
            Button("Override Family", systemImage: "plus") {
                onAddOverride(overrideFamily)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .accessibilityLabel(Text("Add \(overrideFamily.displayName) override"))
        }
    }

    private func sizingHealthRow(allFindings: [FichaLayoutFinding]) -> some View {
        let policy = FichaFamilySizingPolicy.policy(for: previewFamily)
        let findings = allFindings.filter { $0.family == previewFamily }
        let errorCount = findings.filter { $0.severity == .error }.count
        let warningCount = findings.filter { $0.severity == .warning }.count
        let otherCount = allFindings.count - findings.count

        let badgeTitle: String
        let badgeSymbol: String
        let badgeTint: Color
        if errorCount > 0 {
            badgeTitle = "\(errorCount) Sizing \(errorCount == 1 ? "Error" : "Errors")"
            badgeSymbol = "xmark.octagon.fill"
            badgeTint = .red
        } else if warningCount > 0 {
            badgeTitle = "\(warningCount) Sizing \(warningCount == 1 ? "Warning" : "Warnings")"
            badgeSymbol = "exclamationmark.triangle.fill"
            badgeTint = .orange
        } else if otherCount > 0 {
            badgeTitle = "Sizing OK (+\(otherCount) other)"
            badgeSymbol = "checkmark.shield"
            badgeTint = .orange
        } else {
            badgeTitle = "Sizing OK"
            badgeSymbol = "checkmark.shield.fill"
            badgeTint = .green
        }

        return HStack(spacing: 8) {
            Text("\(Int(policy.previewSize.width))×\(Int(policy.previewSize.height)) pt · max \(Int(policy.maxFontSize))pt · ≤\(policy.maxGridColumns) cols")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)

            Spacer(minLength: 0)

            Button {
                showingSizingAuditSheet = true
            } label: {
                Label(badgeTitle, systemImage: badgeSymbol)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(badgeTint)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(badgeTint.opacity(0.14), in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Sizing audit status: \(badgeTitle)"))
            .accessibilityHint(Text("Inspect layout sizing bounds and audit findings"))
        }
    }

    private var previewSurface: some View {
        let family = previewFamily
        let base = family.previewSize
        let scale = min(1, maxPreviewWidth / base.width)
        return previewContent(family)
            .frame(width: base.width, height: base.height)
            .background(family.isAccessory ? Color.black.opacity(0.5) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: family.previewCornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
            .scaleEffect(scale)
            .frame(width: base.width * scale, height: base.height * scale)
            .environment(\.colorScheme, backdrop == .standBy ? .dark : colorScheme.swiftScheme)
            .padding(12)
            .frame(maxWidth: .infinity)
            .background {
                backdropBackground
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        backdrop == .standBy ? Color.red.opacity(0.22) : Color.primary.opacity(0.08),
                        lineWidth: 1
                    )
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(Text("Live preview of \(document.name), \(family.displayName) widget"))
    }

    @ViewBuilder
    private var backdropBackground: some View {
        switch backdrop {
        case .wallpaper:
            LinearGradient(
                colors: [
                    Color(red: 0.18, green: 0.35, blue: 0.72),
                    Color(red: 0.52, green: 0.30, blue: 0.70),
                    Color(red: 0.13, green: 0.54, blue: 0.62)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .dark:
            Color(red: 0.05, green: 0.07, blue: 0.11)
        case .light:
            Color(red: 0.93, green: 0.95, blue: 0.98)
        case .standBy:
            LinearGradient(
                colors: [
                    Color(red: 0.01, green: 0.01, blue: 0.02),
                    Color(red: 0.09, green: 0.02, blue: 0.03),
                    Color(red: 0.01, green: 0.01, blue: 0.02)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

/// Sheet presenting the active `FichaFamilySizingPolicy` geometry limits alongside every
/// live `FichaLayoutAuditor` finding for the edited widget document.
private struct BuilderSizingAuditSheet: View {
    let document: WidgetDocument
    let activeFamily: WidgetFamilyKind
    let allFindings: [FichaLayoutFinding]
    let onApplyAutofix: ((WidgetDocument) -> Void)?
    @Environment(\.dismiss) private var dismiss

    private var activeFindings: [FichaLayoutFinding] {
        allFindings.filter { $0.family == activeFamily }
    }

    private var otherFindings: [FichaLayoutFinding] {
        allFindings.filter { $0.family != activeFamily }
    }

    var body: some View {
        let policy = FichaFamilySizingPolicy.policy(for: activeFamily)
        let autofixResult = FichaLayoutAutofixer.fix(document)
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
                    if activeFindings.isEmpty {
                        Label("All sizing and layout checks passed for \(activeFamily.displayName).", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    } else {
                        ForEach(Array(activeFindings.enumerated()), id: \.offset) { _, finding in
                            findingRow(finding)
                        }
                    }
                }

                if !otherFindings.isEmpty {
                    Section("Other Family Overrides") {
                        ForEach(Array(otherFindings.enumerated()), id: \.offset) { _, finding in
                            findingRow(finding, showFamily: true)
                        }
                    }
                }
            }
            .navigationTitle("Sizing Audit")
            .duoDisableVerticalToolbar()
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
