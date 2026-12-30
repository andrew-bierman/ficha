import SwiftUI

/// Applies native Liquid Glass on iOS/macOS 26+ with an ultra-thin material fallback for floating capsules.
struct LiquidGlassCapsuleModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            content.glassEffect(.regular, in: Capsule())
        } else {
            content.background(.ultraThinMaterial, in: Capsule())
        }
    }
}

/// Applies native Liquid Glass to gallery filter chips on iOS/macOS 26+ with a tinted capsule fallback.
struct LiquidGlassChipModifier: ViewModifier {
    let isSelected: Bool

    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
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

/// Applies native Liquid Glass to builder backdrop chips on iOS/macOS 26+ with a bordered capsule fallback.
struct LiquidGlassBackdropChipModifier: ViewModifier {
    let isSelected: Bool

    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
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
