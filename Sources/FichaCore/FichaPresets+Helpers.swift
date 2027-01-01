import Foundation

/// Shared node-builder helpers for `FichaPresets`.
extension FichaPresets {
    // MARK: - Shared Helpers

    static func agendaRow(time: String, title: String, color: String) -> WidgetNode {
        hstackNode(
            [
                shapeNode(kind: .capsule, color: color, width: 3, height: 18, cornerRadius: 2),
                textNode(time, size: 11, weight: .bold, color: "#94A3B8", lineLimit: 1, monospacedDigit: true),
                textNode(title, size: 12, weight: .semibold, color: "#F8FAFC", lineLimit: 1),
                WidgetNode(type: .spacer)
            ],
            spacing: 7
        )
    }

    static func countdownMilestoneRow(
        title: String,
        days: String,
        subtitle: String,
        progressTemplate: String,
        color: String
    ) -> WidgetNode {
        vstackNode(
            [
                hstackNode(
                    [
                        vstackNode(
                            [
                                textNode(title, size: 14, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                                textNode(subtitle, size: 11, weight: .medium, color: "#94A3B8", lineLimit: 1)
                            ],
                            spacing: 1,
                            alignment: .leading
                        ),
                        WidgetNode(type: .spacer),
                        textNode("\(days)d", size: 24, weight: .black, color: color, design: .rounded, lineLimit: 1, monospacedDigit: true)
                    ],
                    spacing: 8
                ),
                gaugeNode(label: "Progress", valueTemplate: progressTemplate, style: .linear, color: color, frame: WidgetFrame(maxWidth: "infinity"))
            ],
            spacing: 6,
            alignment: .leading,
            padding: 12,
            background: "#FFFFFF0A",
            cornerRadius: 12
        )
    }

    static func noteLine(_ value: String, checked: Bool) -> WidgetNode {
        hstackNode(
            [
                symbolNode(checked ? "checkmark.circle.fill" : "circle", size: 14, color: checked ? "#FACC15" : "#71717A"),
                textNode(value, size: 14, weight: checked ? .medium : .regular, color: checked ? "#FEFCE8" : "#D4D4D8", lineLimit: 1),
                WidgetNode(type: .spacer)
            ],
            spacing: 8
        )
    }

    static func metricColumn(label: String, value: String, color: String) -> WidgetNode {
        vstackNode(
            [
                textNode(label, size: 9, weight: .bold, color: color),
                textNode(value, size: 14, weight: .semibold, color: "#F0F9FF", monospacedDigit: true)
            ],
            spacing: 2,
            alignment: .leading
        )
    }

    static func actionTile(symbol: String, title: String, color: String, url: String, compact: Bool = false) -> WidgetNode {
        vstackNode(
            [
                symbolNode(symbol, size: compact ? 15 : 18, weight: .semibold, color: color),
                textNode(title, size: compact ? 11 : 12, weight: .semibold, color: "#F8FAFC", lineLimit: 1)
            ],
            spacing: compact ? 3 : 5,
            alignment: .center,
            padding: compact ? 7 : 10,
            background: "#1E293B",
            cornerRadius: 12,
            frame: WidgetFrame(maxWidth: "infinity"),
            url: url
        )
    }

    static func worldCityColumn(city: String, time: String, day: String, symbol: String, accent: String) -> WidgetNode {
        vstackNode(
            [
                hstackNode(
                    [
                        symbolNode(symbol, size: 10, color: accent),
                        textNode(city, size: 10, weight: .semibold, color: "#94A3B8", lineLimit: 1)
                    ],
                    spacing: 3
                ),
                textNode(time, size: 20, weight: .bold, color: "#F8FAFC", design: .rounded, lineLimit: 1, monospacedDigit: true),
                textNode(day, size: 10, weight: .medium, color: accent)
            ],
            spacing: 2,
            alignment: .leading
        )
    }

    static func tallyTile(
        symbol: String,
        title: String,
        countTemplate: String,
        stateKey: String,
        symbolColor: String,
        background: String
    ) -> WidgetNode {
        WidgetNode(
            type: .button,
            spacing: 4,
            alignment: .center,
            children: [
                vstackNode(
                    [
                        hstackNode(
                            [
                                symbolNode(symbol, size: 13, weight: .semibold, color: symbolColor),
                                WidgetNode(type: .spacer),
                                symbolNode("plus", size: 10, weight: .bold, color: "#FFFFFF")
                            ],
                            spacing: 4
                        ),
                        textNode(countTemplate, size: 18, weight: .bold, color: "#FFFFFF", design: .rounded, lineLimit: 1, monospacedDigit: true),
                        textNode(title, size: 11, weight: .semibold, color: symbolColor, lineLimit: 1)
                    ],
                    spacing: 1,
                    alignment: .leading
                )
            ],
            action: WidgetNodeAction(type: .incrementState, stateKey: stateKey, delta: 1),
            modifiers: makeModifiers(
                padding: 7,
                background: background,
                cornerRadius: 12,
                frame: WidgetFrame(maxWidth: "infinity")
            )
        )
    }

    static func moodButton(
        symbol: String,
        label: String,
        color: String,
        background: String,
        size: Double
    ) -> WidgetNode {
        buttonNode(
            symbol: symbol,
            label: label,
            action: WidgetNodeAction(type: .setState, stateKey: "mood", value: label),
            color: color,
            background: background,
            padding: size <= 10 ? 6 : 8,
            cornerRadius: 10,
            size: size
        )
    }

    static func buttonTile(
        symbol: String,
        title: String,
        action: WidgetNodeAction,
        symbolColor: String,
        background: String,
        height: Double? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .button,
            spacing: 4,
            alignment: .center,
            children: [
                vstackNode(
                    [
                        symbolNode(symbol, size: 18, weight: .semibold, color: symbolColor),
                        textNode(title, size: 12, weight: .semibold, color: "#F8FAFC")
                    ],
                    spacing: 3,
                    alignment: .center
                )
            ],
            action: action,
            modifiers: makeModifiers(
                padding: 10,
                background: background,
                cornerRadius: 12,
                frame: WidgetFrame(height: height, maxWidth: "infinity")
            )
        )
    }

    static func linkSymbolNode(_ symbol: String, url: String, color: String) -> WidgetNode {
        WidgetNode(
            type: .symbol,
            systemName: symbol,
            url: url,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(11),
                weight: .semibold
            )
        )
    }

    static func contactCard(name: String, phone: String, email: String, symbol: String, color: String) -> WidgetNode {
        hstackNode(
            [
                symbolNode(symbol, size: 18, weight: .semibold, color: color),
                vstackNode(
                    [
                        textNode(name, size: 12, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                        hstackNode(
                            [
                                linkSymbolNode("phone.fill", url: "tel://\(phone)", color: "#34D399"),
                                linkSymbolNode("message.fill", url: "sms://\(phone)", color: "#38BDF8"),
                                linkSymbolNode("video.fill", url: "facetime://\(email)", color: "#A78BFA"),
                                linkSymbolNode("envelope.fill", url: "mailto:\(email)", color: "#FBBF24")
                            ],
                            spacing: 8
                        )
                    ],
                    spacing: 4,
                    alignment: .leading
                ),
                WidgetNode(type: .spacer)
            ],
            spacing: 8,
            alignment: .center,
            padding: 8,
            background: "#1E293B",
            cornerRadius: 12,
            frame: WidgetFrame(maxWidth: "infinity")
        )
    }

    static func statusRow(
        name: String,
        stateTemplate: String,
        badgeColor: String,
        badgeBackground: String
    ) -> WidgetNode {
        hstackNode(
            [
                shapeNode(kind: .circle, color: badgeBackground, width: 8, height: 8),
                textNode(name, size: 13, weight: .semibold, color: "#F8FAFC"),
                WidgetNode(type: .spacer),
                badgeNode(stateTemplate, color: badgeColor, background: badgeBackground, size: 10, padding: 4, cornerRadius: 6)
            ],
            spacing: 8,
            padding: 8,
            background: "#FFFFFF08",
            cornerRadius: 10
        )
    }

    static func watchlistTile(asset: String, price: String, change: String, color: String) -> WidgetNode {
        vstackNode(
            [
                hstackNode(
                    [
                        textNode(asset, size: 11, weight: .bold, color: "#F8FAFC", lineLimit: 1),
                        WidgetNode(type: .spacer),
                        textNode(change, size: 10, weight: .bold, color: color, lineLimit: 1, monospacedDigit: true)
                    ],
                    spacing: 4
                ),
                textNode(price, size: 16, weight: .bold, color: "#F8FAFC", design: .rounded, lineLimit: 1, monospacedDigit: true)
            ],
            spacing: 2,
            alignment: .leading,
            padding: 8,
            background: "#1E293B",
            cornerRadius: 12,
            frame: WidgetFrame(maxWidth: "infinity")
        )
    }

    static func allocationTile(label: String, value: String, color: String, background: String) -> WidgetNode {
        vstackNode(
            [
                textNode(label, size: 10, weight: .bold, color: color),
                textNode(value, size: 18, weight: .bold, color: "#F8FAFC", monospacedDigit: true)
            ],
            spacing: 2,
            alignment: .leading,
            padding: 8,
            background: background,
            cornerRadius: 10,
            frame: WidgetFrame(maxWidth: "infinity")
        )
    }

    static func makeModifiers(
        padding: Double? = nil,
        background: String? = nil,
        foregroundHex: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        font: WidgetFont? = nil,
        weight: WidgetFontWeight? = nil,
        design: WidgetFontDesign? = nil,
        lineLimit: Int? = nil,
        opacity: Double? = nil,
        border: WidgetBorder? = nil,
        accentable: Bool? = nil,
        monospacedDigit: Bool? = nil
    ) -> WidgetNodeModifiers? {
        let hasValue = padding != nil || background != nil || foregroundHex != nil || cornerRadius != nil || frame != nil || font != nil || weight != nil || design != nil || lineLimit != nil || opacity != nil || border != nil || accentable != nil || monospacedDigit != nil
        guard hasValue else { return nil }
        return WidgetNodeModifiers(
            padding: padding,
            background: background,
            foregroundHex: foregroundHex,
            cornerRadius: cornerRadius,
            frame: frame,
            font: font,
            weight: weight,
            design: design,
            lineLimit: lineLimit,
            opacity: opacity,
            border: border,
            accentable: accentable,
            monospacedDigit: monospacedDigit
        )
    }

    static func textNode(
        _ value: String,
        size: Double = 14,
        weight: WidgetFontWeight = .regular,
        color: String? = nil,
        design: WidgetFontDesign = .default,
        lineLimit: Int? = nil,
        monospacedDigit: Bool? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .text,
            text: value,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(size),
                weight: weight,
                design: design,
                lineLimit: lineLimit,
                accentable: accentable,
                monospacedDigit: monospacedDigit
            )
        )
    }

    static func symbolNode(
        _ name: String,
        size: Double = 14,
        weight: WidgetFontWeight = .regular,
        color: String? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .symbol,
            systemName: name,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(size),
                weight: weight,
                accentable: accentable
            )
        )
    }

    static func badgeNode(
        _ value: String,
        systemName: String? = nil,
        color: String,
        background: String,
        size: Double = 11,
        weight: WidgetFontWeight = .semibold,
        padding: Double = 5,
        cornerRadius: Double = 7
    ) -> WidgetNode {
        WidgetNode(
            type: .badge,
            text: value,
            systemName: systemName,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                foregroundHex: color,
                cornerRadius: cornerRadius,
                font: .size(size),
                weight: weight
            )
        )
    }

    static func vstackNode(
        _ children: [WidgetNode],
        spacing: Double = 8,
        alignment: WidgetAlignment = .leading,
        padding: Double? = nil,
        background: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        border: WidgetBorder? = nil,
        accentable: Bool? = nil,
        url: String? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: spacing,
            alignment: alignment,
            children: children,
            url: url,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                cornerRadius: cornerRadius,
                frame: frame,
                border: border,
                accentable: accentable
            )
        )
    }

    static func hstackNode(
        _ children: [WidgetNode],
        spacing: Double = 8,
        alignment: WidgetAlignment = .center,
        padding: Double? = nil,
        background: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        border: WidgetBorder? = nil,
        accentable: Bool? = nil,
        url: String? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .hstack,
            spacing: spacing,
            alignment: alignment,
            children: children,
            url: url,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                cornerRadius: cornerRadius,
                frame: frame,
                border: border,
                accentable: accentable
            )
        )
    }

    static func gridNode(
        _ children: [WidgetNode],
        columns: Int,
        spacing: Double = 8,
        alignment: WidgetAlignment = .leading,
        padding: Double? = nil,
        background: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .grid,
            spacing: spacing,
            alignment: alignment,
            children: children,
            columns: columns,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                cornerRadius: cornerRadius,
                frame: frame,
                accentable: accentable
            )
        )
    }

    static func zstackNode(
        _ children: [WidgetNode],
        alignment: WidgetAlignment = .center,
        padding: Double? = nil,
        background: String? = nil,
        cornerRadius: Double? = nil,
        frame: WidgetFrame? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .zstack,
            alignment: alignment,
            children: children,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                cornerRadius: cornerRadius,
                frame: frame,
                accentable: accentable
            )
        )
    }

    static func gaugeNode(
        label: String,
        value: Double? = nil,
        valueTemplate: String? = nil,
        minValue: Double = 0,
        maxValue: Double = 1,
        style: WidgetGaugeStyle = .linear,
        color: String? = nil,
        frame: WidgetFrame? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .gauge,
            label: label,
            value: value,
            valueTemplate: valueTemplate,
            minValue: minValue,
            maxValue: maxValue,
            gaugeStyle: style,
            modifiers: makeModifiers(
                foregroundHex: color,
                frame: frame,
                accentable: accentable
            )
        )
    }

    static func sparklineNode(
        valuesKey: String,
        color: String,
        height: Double = 60,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .sparkline,
            valuesKey: valuesKey,
            modifiers: makeModifiers(
                foregroundHex: color,
                frame: WidgetFrame(height: height, maxWidth: "infinity"),
                accentable: accentable
            )
        )
    }

    static func chartNode(
        valuesKey: String,
        chartType: WidgetChartType = .bar,
        labelsKey: String? = nil,
        showAxes: Bool = false,
        color: String,
        height: Double = 120,
        frameMaxWidth: String? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .chart,
            valuesKey: valuesKey,
            chartType: chartType,
            labelsKey: labelsKey,
            showAxes: showAxes,
            modifiers: makeModifiers(
                foregroundHex: color,
                frame: WidgetFrame(height: height, maxWidth: frameMaxWidth),
                accentable: accentable
            )
        )
    }

    static func liveDateNode(
        target: String? = nil,
        style: WidgetLiveDateStyle,
        size: Double,
        weight: WidgetFontWeight = .bold,
        color: String? = nil,
        design: WidgetFontDesign = .rounded,
        lineLimit: Int? = nil,
        monospacedDigit: Bool? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .liveDate,
            targetDate: target,
            dateStyle: style,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(size),
                weight: weight,
                design: design,
                lineLimit: lineLimit,
                accentable: accentable,
                monospacedDigit: monospacedDigit
            )
        )
    }

    static func buttonNode(
        symbol: String,
        label: String,
        action: WidgetNodeAction,
        color: String? = nil,
        background: String? = nil,
        padding: Double = 8,
        cornerRadius: Double = 10,
        size: Double = 13,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .button,
            systemName: symbol,
            label: label,
            action: action,
            modifiers: makeModifiers(
                padding: padding,
                background: background,
                foregroundHex: color,
                cornerRadius: cornerRadius,
                font: .size(size),
                weight: .semibold,
                lineLimit: 1,
                accentable: accentable
            )
        )
    }

    static func toggleNode(
        symbol: String,
        label: String,
        stateKey: String,
        defaultValue: Bool = false,
        color: String? = nil,
        size: Double = 12,
        accentable: Bool? = nil
    ) -> WidgetNode {
        WidgetNode(
            type: .toggle,
            systemName: symbol,
            label: label,
            value: defaultValue ? 1 : 0,
            stateKey: stateKey,
            modifiers: makeModifiers(
                foregroundHex: color,
                font: .size(size),
                accentable: accentable
            )
        )
    }

    static func shapeNode(
        kind: WidgetShapeKind,
        color: String,
        width: Double? = nil,
        height: Double? = nil,
        maxWidth: String? = nil,
        cornerRadius: Double? = nil,
        opacity: Double? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        let frame: WidgetFrame? = (width != nil || height != nil || maxWidth != nil)
            ? WidgetFrame(width: width, height: height, maxWidth: maxWidth)
            : nil
        return WidgetNode(
            type: .shape,
            shapeKind: kind,
            cornerRadius: cornerRadius,
            modifiers: makeModifiers(
                foregroundHex: color,
                frame: frame,
                opacity: opacity,
                accentable: accentable
            )
        )
    }

    static func imageNode(
        url: String,
        systemName: String,
        label: String? = nil,
        contentMode: WidgetImageContentMode = .fill,
        height: Double? = nil,
        maxWidth: String? = nil,
        cornerRadius: Double? = nil,
        color: String? = nil,
        accentable: Bool? = nil
    ) -> WidgetNode {
        let frame: WidgetFrame? = (height != nil || maxWidth != nil) ? WidgetFrame(height: height, maxWidth: maxWidth) : nil
        return WidgetNode(
            type: .image,
            systemName: systemName,
            label: label,
            imageURL: url,
            contentMode: contentMode,
            modifiers: makeModifiers(
                foregroundHex: color,
                cornerRadius: cornerRadius,
                frame: frame,
                accentable: accentable
            )
        )
    }

    /// The large layout of the StandBy-style presets: a clock, the date, and two cards.
    static func standByLargeRoot(
        badge: String, symbol: String, accentHex: String, headline: String, detail: String
    ) -> WidgetNode {
        WidgetNode(
            type: .vstack,
            spacing: 10,
            alignment: .leading,
            children: [
                glassBadge(badge, systemName: symbol, accentHex: accentHex),
                WidgetNode(type: .spacer),
                WidgetNode(type: .text, text: "{{date.time}}", modifiers: WidgetNodeModifiers(font: .size(64), weight: .bold, design: .rounded, lineLimit: 1, accentable: true, monospacedDigit: true)),
                WidgetNode(type: .text, text: "{{date.weekday}}, {{date.short}}", modifiers: WidgetNodeModifiers(font: .style("title3"), weight: .semibold, lineLimit: 1)),
                WidgetNode(type: .spacer),
                glassCard(
                    [
                        WidgetNode(type: .text, text: headline, modifiers: WidgetNodeModifiers(font: .style("headline"), weight: .semibold, lineLimit: 2)),
                        WidgetNode(type: .text, text: detail, modifiers: WidgetNodeModifiers(font: .style("subheadline"), lineLimit: 1))
                    ],
                    spacing: 4,
                    padding: 12
                ),
                glassCard(
                    [
                        WidgetNode(type: .gauge, label: "Day Progress", valueTemplate: "{{date.dayProgress}}", minValue: 0, maxValue: 1, gaugeStyle: .linear, modifiers: WidgetNodeModifiers(foregroundHex: accentHex))
                    ],
                    padding: 12
                )
            ],
            modifiers: WidgetNodeModifiers(padding: 16)
        )
    }
}
