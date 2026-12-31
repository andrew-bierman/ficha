import SwiftUI

/// Applies native Liquid Glass on iOS/macOS 26+ with an ultra-thin material fallback for floating capsules,
/// honoring Reduce Transparency with an accessible high-contrast surface.
struct LiquidGlassCapsuleModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(Color.secondary.opacity(0.24), in: Capsule())
                .overlay(Capsule().strokeBorder(Color.secondary.opacity(0.45), lineWidth: 1))
        } else if #available(iOS 26.0, macOS 26.0, *) {
            content.glassEffect(.regular, in: Capsule())
        } else {
            content.background(.ultraThinMaterial, in: Capsule())
        }
    }
}

/// Applies native Liquid Glass to gallery filter chips on iOS/macOS 26+ with a tinted capsule fallback,
/// honoring Reduce Transparency with solid high-contrast fills.
struct LiquidGlassChipModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let isSelected: Bool

    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(
                    isSelected ? Color.accentColor : Color.secondary.opacity(0.24),
                    in: Capsule()
                )
                .overlay(
                    Capsule()
                        .strokeBorder(isSelected ? Color.accentColor : Color.secondary.opacity(0.45), lineWidth: 1)
                )
        } else if #available(iOS 26.0, macOS 26.0, *) {
            content
                .glassEffect(
                    (isSelected ? Glass.regular.tint(Color.accentColor) : Glass.regular).interactive(),
                    in: Capsule()
                )
        } else {
            content
                .background(
                    isSelected ? Color.accentColor : Color.secondary.opacity(0.14),
                    in: Capsule()
                )
        }
    }
}

/// Applies native Liquid Glass to builder backdrop chips on iOS/macOS 26+ with a bordered capsule fallback,
/// honoring Reduce Transparency with high-contrast opaque borders.
struct LiquidGlassBackdropChipModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let isSelected: Bool

    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(
                    isSelected ? Color.accentColor.opacity(0.32) : Color.secondary.opacity(0.22),
                    in: Capsule()
                )
                .overlay(
                    Capsule()
                        .strokeBorder(isSelected ? Color.accentColor : Color.secondary.opacity(0.45), lineWidth: 1)
                )
        } else if #available(iOS 26.0, macOS 26.0, *) {
            content
                .glassEffect(
                    (isSelected ? Glass.regular.tint(Color.accentColor.opacity(0.45)) : Glass.regular).interactive(),
                    in: Capsule()
                )
                .overlay(
                    Capsule()
                        .strokeBorder(isSelected ? Color.accentColor.opacity(0.7) : Color.clear, lineWidth: 1)
                )
        } else {
            content
                .background(
                    isSelected ? Color.accentColor.opacity(0.22) : Color.secondary.opacity(0.12),
                    in: Capsule()
                )
                .overlay(
                    Capsule()
                        .strokeBorder(isSelected ? Color.accentColor.opacity(0.7) : Color.clear, lineWidth: 1)
                )
        }
    }
}

/// Icon and title side by side, for a label used as a row's value: a plain `Label` there stretches the whole
/// row on iOS 27.
struct InlineValueLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
                .accessibilityHidden(true)
            configuration.title
        }
    }
}
