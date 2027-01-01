import Foundation

/// A circular Lock Screen slot is about 58 points across: a word is cut to "Good Mor…" there. It shows an icon
/// with a short value, or the icon alone.
enum FichaCircularLayout {
    static let maxCharacters = 6
    private static let fallbackSymbol = "square.grid.2x2.fill"

    /// The part of `text` that fits in the slot: all of it, or else the figure in it ("3.42%" of "Yield 3.42%",
    /// with its unit when that fits too). `nil` when only an icon will do.
    static func shortValue(_ text: String) -> String? {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.count <= maxCharacters { return text.isEmpty ? nil : text }
        // "Fri · Jan 1" leads with what matters.
        let lead = text.prefix { $0 != "·" }.trimmingCharacters(in: .whitespaces)
        if lead != text, !lead.isEmpty, lead.count <= maxCharacters { return lead }
        let words = text.split { $0 == " " || $0 == "·" }.map(String.init)
        // A year on its own ("January 2027") says nothing.
        func isFigure(_ word: String) -> Bool {
            word.count <= maxCharacters && word.contains(where: \.isNumber) && !(word.count == 4 && word.hasPrefix("20"))
        }
        guard let index = words.firstIndex(where: isFigure) else {
            return nil
        }
        if index + 1 < words.count, words[index + 1].allSatisfy(\.isLetter) {
            let withUnit = "\(words[index]) \(words[index + 1])"
            if withUnit.count <= maxCharacters { return withUnit }
        }
        return words[index]
    }

    static func fitted(
        _ root: WidgetNode,
        document: WidgetDocument,
        data: [String: Any],
        now: Date,
        engine: FichaTemplateEngine = FichaTemplateEngine()
    ) -> WidgetNode {
        let symbol = firstSymbol(in: document.root) ?? fallbackSymbol

        func fit(_ node: WidgetNode) -> WidgetNode? {
            var node = node
            switch node.type {
            case .text, .badge:
                guard let value = shortValue(engine.render(node.text ?? "", data: data, now: now)) else { return nil }
                node.text = value
            case .liveDate:
                // A countdown under an hour reads "24:59"; anything longer, or a relative date, does not fit.
                let target = node.targetDate.flatMap { engine.resolveDate($0, data: data, now: now) }
                guard (node.dateStyle ?? .timer) == .timer, let target, abs(target.timeIntervalSince(now)) < 3600 else {
                    return nil
                }
            case .gauge:
                // Under the ring there is room for a figure such as "64°", not for a name.
                let label = engine.render(node.label ?? "", data: data, now: now)
                if !(label.count <= 4 && label.contains(where: \.isNumber)) {
                    node.systemName = symbol
                }
            default:
                break
            }
            node.children = node.children?.compactMap(fit)
            return node
        }

        var fitted = fit(root) ?? WidgetNode(type: .vstack, children: [])
        if !hasContent(fitted) {
            fitted = WidgetNode(type: .symbol, systemName: symbol)
        }
        return enlargingLoneSymbol(fitted)
    }

    private static func firstSymbol(in node: WidgetNode) -> String? {
        if node.type == .symbol || node.type == .badge, let name = node.systemName, !name.isEmpty { return name }
        return node.children?.lazy.compactMap(firstSymbol).first
    }

    private static func hasContent(_ node: WidgetNode) -> Bool {
        switch node.type {
        case .vstack, .hstack, .zstack, .grid: node.children?.contains(where: hasContent) ?? false
        case .spacer: false
        default: true
        }
    }

    /// An icon on its own fills the slot.
    private static func enlargingLoneSymbol(_ root: WidgetNode) -> WidgetNode {
        func leaves(_ node: WidgetNode) -> [WidgetNode] {
            if let children = node.children { return children.flatMap(leaves) }
            return node.type == .spacer ? [] : [node]
        }
        let all = leaves(root)
        guard all.count == 1, all[0].type == .symbol else { return root }
        var symbol = all[0]
        var modifiers = symbol.modifiers ?? WidgetNodeModifiers()
        modifiers.font = .size(26)
        symbol.modifiers = modifiers
        return symbol
    }
}
