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

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .wallpaper: "Wallpaper"
        case .dark: "Dark"
        case .light: "Light"
        }
    }

    var systemImage: String {
        switch self {
        case .wallpaper: "photo.on.rectangle"
        case .dark: "moon"
        case .light: "sun.max"
        }
    }
}

/// Pinned live-preview header for the Visual|JSON studio: family switcher, family override
/// fork/remove controls, Light/Dark preview scheme toggle, backdrop swatch toggle, and the
/// scaled live widget canvas itself.
struct BuilderPreviewCanvas<PreviewContent: View>: View {
    let document: WidgetDocument
    @Binding var previewFamily: WidgetFamilyKind
    @Binding var colorScheme: BuilderPreviewColorScheme
    @Binding var backdrop: BuilderPreviewBackdrop
    let maxPreviewWidth: CGFloat
    let onAddOverride: (WidgetFamilyKind) -> Void
    let onRemoveOverride: (WidgetFamilyKind) -> Void
    private let previewContent: (WidgetFamilyKind) -> PreviewContent
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(
        document: WidgetDocument,
        previewFamily: Binding<WidgetFamilyKind>,
        colorScheme: Binding<BuilderPreviewColorScheme>,
        backdrop: Binding<BuilderPreviewBackdrop>,
        maxPreviewWidth: CGFloat = 190,
        onAddOverride: @escaping (WidgetFamilyKind) -> Void,
        onRemoveOverride: @escaping (WidgetFamilyKind) -> Void,
        @ViewBuilder previewContent: @escaping (WidgetFamilyKind) -> PreviewContent
    ) {
        self.document = document
        self._previewFamily = previewFamily
        self._colorScheme = colorScheme
        self._backdrop = backdrop
        self.maxPreviewWidth = maxPreviewWidth
        self.onAddOverride = onAddOverride
        self.onRemoveOverride = onRemoveOverride
        self.previewContent = previewContent
    }

    private var overrideFamily: WidgetFamilyKind { previewFamily }

    private var hasOverride: Bool {
        document.familyLayouts?[overrideFamily] != nil
    }

    private var canAddOverride: Bool {
        overrideFamily != document.family && !hasOverride
    }

    var body: some View {
        VStack(spacing: 8) {
            controls
            previewSurface
            Divider()
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(.regularMaterial)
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

            if #available(iOS 26.0, macOS 26.0, *) {
                GlassEffectContainer(spacing: 6) {
                    backdropChipRow
                }
                .accessibilityLabel(Text("Preview backdrop"))
            } else {
                backdropChipRow
                    .accessibilityLabel(Text("Preview backdrop"))
            }
        }
    }

    private var backdropChipRow: some View {
        HStack(spacing: 6) {
            ForEach(BuilderPreviewBackdrop.allCases) { option in
                backdropChip(option)
            }
        }
    }

    private func backdropChip(_ option: BuilderPreviewBackdrop) -> some View {
        let isSelected = backdrop == option
        return Button {
            backdrop = option
        } label: {
            Label(option.displayName, systemImage: option.systemImage)
                .font(.caption2.weight(isSelected ? .semibold : .regular))
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .frame(maxWidth: .infinity)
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
            .environment(\.colorScheme, colorScheme.swiftScheme)
            .padding(12)
            .frame(maxWidth: .infinity)
            .background {
                backdropBackground
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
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
        }
    }
}
