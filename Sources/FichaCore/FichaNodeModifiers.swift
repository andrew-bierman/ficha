import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif

struct FichaNodeModifierApplier: ViewModifier {
    let modifiers: WidgetNodeModifiers?
    let defaultAccentable: Bool
    /// The system circular gauge strokes slightly outside its bounds, so a square clip would shave its ring.
    var overdraws = false

    #if canImport(WidgetKit)
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode
    #endif

    private var isAccentedRenderingMode: Bool {
        #if canImport(WidgetKit)
        widgetRenderingMode != .fullColor
        #else
        false
        #endif
    }

    /// Clamps untrusted numeric input so a hostile or mistyped spec cannot produce negative/NaN geometry.
    private static func clamp(_ value: Double?, _ range: ClosedRange<Double>) -> CGFloat? {
        guard let value, value.isFinite else { return nil }
        return CGFloat(min(max(value, range.lowerBound), range.upperBound))
    }

    func body(content: Content) -> some View {
        if let modifiers {
            let cornerRadius = Self.clamp(modifiers.cornerRadius, 0...200) ?? 0
            let styled = content
                .font(resolvedFont(modifiers))
                .ficha_monospacedDigit(modifiers.monospacedDigit)
                .ficha_foreground(modifiers.foregroundHex.flatMap { Color(hex: $0) })
                .lineLimit(modifiers.lineLimit.flatMap { $0 > 0 ? min($0, 20) : nil })
                .padding(Self.clamp(modifiers.padding, 0...200) ?? 0)
                .frame(
                    width: Self.clamp(modifiers.frame?.width, 0...2000),
                    height: Self.clamp(modifiers.frame?.height, 0...2000)
                )
                .frame(
                    maxWidth: modifiers.frame?.resolvedMaxWidth,
                    maxHeight: modifiers.frame?.resolvedMaxHeight
                )
                .background(resolvedBackground(modifiers))
                .modifier(FichaNodeSurfaceModifier(surface: modifiers.surface, cornerRadius: cornerRadius))
                .clipShape(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .inset(by: overdraws && cornerRadius == 0 ? -16 : 0)
                )
                .overlay {
                    if let border = modifiers.border, let borderColor = Color(hex: border.hex) {
                        RoundedRectangle(
                            cornerRadius: Self.clamp(border.cornerRadius ?? modifiers.cornerRadius, 0...200) ?? 8,
                            style: .continuous
                        )
                        .stroke(borderColor, lineWidth: Self.clamp(border.width, 0...50) ?? 1)
                    }
                }
                .opacity(Double(Self.clamp(modifiers.opacity, 0...1) ?? 1))

            #if canImport(WidgetKit)
            if modifiers.accentable ?? defaultAccentable {
                styled.widgetAccentable()
            } else {
                styled
            }
            #else
            styled
            #endif
        } else {
            #if canImport(WidgetKit)
            if defaultAccentable {
                content.widgetAccentable()
            } else {
                content
            }
            #else
            content
            #endif
        }
    }

    private func resolvedFont(_ modifiers: WidgetNodeModifiers) -> Font? {
        let weight = modifiers.weight?.swiftUIWeight
        let design = modifiers.design?.swiftUIDesign ?? .default

        switch modifiers.font {
        case .size(let size):
            let safeSize = size.isFinite ? min(max(size, 1), 200) : 14
            return .system(size: CGFloat(safeSize), weight: weight ?? .regular, design: design)
        case .style(let name):
            let textStyle = Self.resolveTextStyle(name)
            var font = Font.system(textStyle, design: design)
            if let weight {
                font = font.weight(weight)
            }
            return font
        case nil:
            if weight != nil || modifiers.design != nil {
                return .system(size: 14, weight: weight ?? .regular, design: design)
            }
            return nil
        }
    }

    /// Matches canonical SwiftUI text style names directly without allocating `.lowercased()`,
    /// falling back to case-insensitive matching only for non-canonical casing.
    private static func resolveTextStyle(_ name: String) -> Font.TextStyle {
        switch name {
        case "largeTitle", "largetitle": .largeTitle
        case "title": .title
        case "title2": .title2
        case "title3": .title3
        case "headline": .headline
        case "subheadline": .subheadline
        case "callout": .callout
        case "footnote": .footnote
        case "caption": .caption
        case "caption2": .caption2
        case "body": .body
        default:
            switch name.lowercased() {
            case "largetitle": .largeTitle
            case "title": .title
            case "title2": .title2
            case "title3": .title3
            case "headline": .headline
            case "subheadline": .subheadline
            case "callout": .callout
            case "footnote": .footnote
            case "caption": .caption
            case "caption2": .caption2
            default: .body
            }
        }
    }

    @ViewBuilder
    private func resolvedBackground(_ modifiers: WidgetNodeModifiers) -> some View {
        if modifiers.surface == nil, let hex = modifiers.background, let color = Color(hex: hex) {
            isAccentedRenderingMode ? color.opacity(0.18) : color
        }
    }
}

private struct FichaNodeSurfaceModifier: ViewModifier {
    let surface: WidgetNodeSurface?
    let cornerRadius: CGFloat

    @ViewBuilder
    func body(content: Content) -> some View {
        switch surface {
        case .liquidGlass:
            let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            // No `glassEffect`: it blanks the whole widget. See `FichaDocumentBackgroundView`.
            content
                .background(Color.primary.opacity(0.08), in: shape)
                .overlay(shape.strokeBorder(Color.primary.opacity(0.14), lineWidth: 1))
        case nil:
            content
        }
    }
}

/// Native SwiftUI circular gauge rendering for the `circular` and `circularCapacity` styles.
struct FichaCircularGaugeView: View, Equatable {
    let style: WidgetGaugeStyle
    let value: Double
    let bounds: ClosedRange<Double>
    let label: String
    var symbol: String? = nil
    let percent: Int
    let tint: Color

    var body: some View {
        if style == .circularCapacity {
            gauge
                .gaugeStyle(.accessoryCircularCapacity)
                .tint(tint)
        } else {
            gauge
                .gaugeStyle(.accessoryCircular)
                .tint(tint)
        }
    }

    private var gauge: some View {
        Gauge(value: value, in: bounds) {
            // The opening at the bottom of the ring holds only a few characters; longer names would read "Boardi…".
            if let symbol {
                Image(systemName: symbol)
                    .accessibilityLabel(label)
            } else {
                Text(label.count <= 6 ? label : "")
            }
        } currentValueLabel: {
            Text("\(percent)%")
        }
    }
}

/// Draws a builder selection ring/fill around the matched node without changing layout.
struct FichaNodeSelectionOverlay: ViewModifier {
    let isSelected: Bool
    let tint: Color

    @ViewBuilder
    func body(content: Content) -> some View {
        if isSelected {
            content
                .overlay {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(tint.opacity(0.12))
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(tint, lineWidth: 2.5)
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.9), lineWidth: 1)
                            .padding(1.5)
                    }
                    .allowsHitTesting(false)
                    .shadow(color: tint.opacity(0.5), radius: 4)
                }
        } else {
            content
        }
    }
}

private extension View {
    /// Applies `color` only when provided so nodes without an explicit color keep inheriting the
    /// foreground style of their parent (e.g. a container's `foregroundHex`).
    @ViewBuilder
    func ficha_foreground(_ color: Color?) -> some View {
        if let color {
            self.foregroundStyle(color)
        } else {
            self
        }
    }

    /// Applies monospaced digits only when explicitly enabled so default typography is unchanged.
    @ViewBuilder
    func ficha_monospacedDigit(_ enabled: Bool?) -> some View {
        if enabled == true {
            self.monospacedDigit()
        } else {
            self
        }
    }
}
