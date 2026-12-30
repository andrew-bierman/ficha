import SwiftUI
import FichaCore

/// A single flattened row in the builder's layer tree, addressed by child-index path.
struct BuilderLayerRow: Identifiable {
    let id: String
    let path: [Int]
    let node: WidgetNode
    let depth: Int
    let siblingIndex: Int
    let siblingCount: Int
    let previewText: String

    init(
        path: [Int],
        node: WidgetNode,
        depth: Int,
        siblingIndex: Int,
        siblingCount: Int
    ) {
        self.id = path.isEmpty ? "root" : path.map(String.init).joined(separator: ".")
        self.path = path
        self.node = node
        self.depth = depth
        self.siblingIndex = siblingIndex
        self.siblingCount = siblingCount
        self.previewText = BuilderLayerTree.previewText(for: node)
    }

    var isRoot: Bool { path.isEmpty }

    var hasChildren: Bool {
        !(node.children ?? []).isEmpty
    }
}

extension WidgetNodeType {
    var layerDisplayName: String {
        switch self {
        case .vstack: "VStack"
        case .hstack: "HStack"
        case .zstack: "ZStack"
        case .grid: "Grid"
        case .spacer: "Spacer"
        case .divider: "Divider"
        case .text: "Text"
        case .liveDate: "Live Date"
        case .symbol: "Symbol"
        case .image: "Image"
        case .gauge: "Gauge"
        case .badge: "Badge"
        case .sparkline: "Sparkline"
        case .chart: "Chart"
        case .shape: "Shape"
        case .button: "Button"
        case .toggle: "Toggle"
        }
    }

    var layerSystemImage: String {
        switch self {
        case .vstack: "arrow.up.and.down"
        case .hstack: "arrow.left.and.right"
        case .zstack: "square.on.square"
        case .grid: "square.grid.2x2"
        case .spacer: "arrow.up.and.down.and.arrow.left.and.right"
        case .divider: "minus"
        case .text: "textformat"
        case .liveDate: "clock"
        case .symbol: "star"
        case .image: "photo"
        case .gauge: "gauge.medium"
        case .badge: "tag"
        case .sparkline: "chart.xyaxis.line"
        case .chart: "chart.bar"
        case .shape: "circle"
        case .button: "hand.tap"
        case .toggle: "switch.2"
        }
    }
}

/// Hierarchical outline of a widget's node tree with tap-to-select and structural editing actions.
/// Operates purely on `WidgetNode` child-index paths (`[Int]`) so it can be driven by any builder state.
struct BuilderLayerTree: View {
    let root: WidgetNode
    @Binding var selectedPath: [Int]?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let onMoveUp: ([Int]) -> Void
    let onMoveDown: ([Int]) -> Void
    let onDuplicate: ([Int]) -> Void
    let onWrap: ([Int], WidgetNodeType) -> Void
    let onDelete: ([Int]) -> Void
    var onAddComponent: () -> Void = {}
    /// Optional per-node-path `FichaLayoutAuditor` findings surfaced inline on matching layer rows.
    var findingsByPath: [[Int]: [FichaLayoutFinding]] = [:]

    /// Child-index paths whose descendants are currently hidden in the outline.
    @State private var collapsedPaths: Set<[Int]> = []

    private var selectedRow: BuilderLayerRow? {
        guard let selectedPath else { return nil }
        return Self.selectedRow(in: root, at: selectedPath)
    }

    var body: some View {
        let visibleRows = Self.flatten(root: root, collapsedPaths: collapsedPaths)
        let collapsible = Self.collapsiblePaths(in: root)
        Section {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(visibleRows) { row in
                    rowView(row)
                }
            }
            .padding(.vertical, 4)

            Button("Add Component", systemImage: "plus", action: onAddComponent)
        } header: {
            HStack {
                Text("Layers")
                Text("\(visibleRows.count)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 1)
                    .background(.quaternary, in: Capsule())
                Spacer()
                if !collapsible.isEmpty {
                    let allCollapsed = collapsedPaths.count >= collapsible.count
                    Button(allCollapsed ? "Expand All" : "Collapse All") {
                        if allCollapsed {
                            collapsedPaths.removeAll()
                        } else {
                            collapsedPaths = Set(collapsible)
                        }
                    }
                    .font(.caption)
                    .buttonStyle(.borderless)
                }
            }
        }

        if let selectedRow {
            Section {
                nodeActions(for: selectedRow)
            } header: {
                Text("Selected Layer")
            }
        }
    }

    /// Collects all container paths with children in a single pass without building `BuilderLayerRow` values.
    static func collapsiblePaths(in root: WidgetNode) -> [[Int]] {
        var paths: [[Int]] = []
        var stack: [Int] = []
        stack.reserveCapacity(8)
        func visit(_ node: WidgetNode) {
            guard let children = node.children, !children.isEmpty else { return }
            paths.append(stack)
            for (index, child) in children.enumerated() {
                stack.append(index)
                visit(child)
                stack.removeLast()
            }
        }
        visit(root)
        return paths
    }

    /// Resolves `selectedPath` in O(depth) without flattening the entire tree.
    static func selectedRow(in root: WidgetNode, at path: [Int]) -> BuilderLayerRow? {
        var current = root
        var siblingIndex = 0
        var siblingCount = 1
        for index in path {
            guard let children = current.children, children.indices.contains(index) else {
                return nil
            }
            siblingIndex = index
            siblingCount = children.count
            current = children[index]
        }
        return BuilderLayerRow(
            path: path,
            node: current,
            depth: path.count,
            siblingIndex: siblingIndex,
            siblingCount: siblingCount
        )
    }

    /// Depth-first list of nodes with their child-index paths. The root node has path `[]`.
    /// Descendants of any path in `collapsedPaths` are omitted while the collapsed row remains visible.
    static func flatten(root: WidgetNode, collapsedPaths: Set<[Int]> = []) -> [BuilderLayerRow] {
        var rows: [BuilderLayerRow] = []
        var pathStack: [Int] = []
        pathStack.reserveCapacity(8)
        func append(_ node: WidgetNode, index: Int, count: Int) {
            let currentPath = pathStack
            rows.append(
                BuilderLayerRow(
                    path: currentPath,
                    node: node,
                    depth: currentPath.count,
                    siblingIndex: index,
                    siblingCount: count
                )
            )
            guard !collapsedPaths.contains(currentPath),
                  let children = node.children, !children.isEmpty else { return }
            for (childIndex, child) in children.enumerated() {
                pathStack.append(childIndex)
                append(child, index: childIndex, count: children.count)
                pathStack.removeLast()
            }
        }
        append(root, index: 0, count: 1)
        return rows
    }

    private func toggleCollapsed(_ path: [Int]) {
        if collapsedPaths.contains(path) {
            collapsedPaths.remove(path)
        } else {
            collapsedPaths.insert(path)
        }
    }

    @ViewBuilder
    private func rowView(_ row: BuilderLayerRow) -> some View {
        let isSelected = selectedPath == row.path
        let isCollapsed = collapsedPaths.contains(row.path)
        HStack(spacing: 2) {
            if row.depth > 0 {
                Color.clear.frame(width: CGFloat(row.depth) * 14, height: 1)
            }
            if row.hasChildren {
                Button {
                    toggleCollapsed(row.path)
                } label: {
                    Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 20, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    Text(isCollapsed ? "Expand \(row.node.type.layerDisplayName)" : "Collapse \(row.node.type.layerDisplayName)")
                )
                .accessibilityValue(Text(isCollapsed ? "Collapsed" : "Expanded"))
            } else {
                Color.clear.frame(width: 20, height: 28)
            }
            Button {
                selectedPath = row.path
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: row.node.type.layerSystemImage)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                        .frame(width: 18)
                    Text(row.node.type.layerDisplayName)
                        .font(.caption.weight(isSelected ? .semibold : .regular))
                        .foregroundStyle(.primary)
                    if !row.previewText.isEmpty {
                        Text(row.previewText)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                    }
                    Spacer(minLength: 0)
                    if isCollapsed, let childCount = row.node.children?.count, childCount > 0 {
                        Text("+\(childCount)")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(.quaternary, in: Capsule())
                    }
                    if row.node.modifiers?.surface == .liquidGlass {
                        Image(systemName: "sparkles")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }
                    let rowFindings = findingsByPath[row.path]
                    if let rowFindings, !rowFindings.isEmpty {
                        let hasError = rowFindings.contains { $0.severity == .error }
                        Image(systemName: hasError ? "exclamationmark.circle.fill" : "exclamationmark.triangle.fill")
                            .font(.caption2)
                            .foregroundStyle(hasError ? .red : .orange)
                            .accessibilityHidden(true)
                    }
                }
                .padding(.vertical, 5)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(isSelected ? Color.accentColor.opacity(0.16) : Color.clear)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(isSelected ? Color.accentColor.opacity(0.65) : Color.clear, lineWidth: 1)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .contextMenu {
                if !row.isRoot {
                    Button("Move Up", systemImage: "arrow.up") {
                        onMoveUp(row.path)
                    }
                    .disabled(row.siblingIndex == 0)

                    Button("Move Down", systemImage: "arrow.down") {
                        onMoveDown(row.path)
                    }
                    .disabled(row.siblingIndex >= row.siblingCount - 1)

                    Button("Duplicate", systemImage: "plus.square.on.square") {
                        onDuplicate(row.path)
                    }

                    Menu("Wrap In", systemImage: "square.stack.3d.down.right") {
                        Button("VStack", systemImage: "arrow.up.and.down") {
                            onWrap(row.path, .vstack)
                        }
                        Button("HStack", systemImage: "arrow.left.and.right") {
                            onWrap(row.path, .hstack)
                        }
                        Button("ZStack", systemImage: "square.on.square") {
                            onWrap(row.path, .zstack)
                        }
                    }

                    Divider()

                    Button("Delete", systemImage: "trash", role: .destructive) {
                        onDelete(row.path)
                    }
                } else if row.hasChildren {
                    Button(isCollapsed ? "Expand" : "Collapse", systemImage: isCollapsed ? "chevron.down" : "chevron.right") {
                        toggleCollapsed(row.path)
                    }
                }
            }
            .accessibilityLabel(Text(Self.accessibilityLabel(
                for: row,
                isSelected: isSelected,
                findingCount: findingsByPath[row.path]?.count ?? 0
            )))
            .accessibilityAddTraits(isSelected ? .isSelected : AccessibilityTraits())
        }
    }

    @ViewBuilder
    private func nodeActions(for row: BuilderLayerRow) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(row.previewText.isEmpty ? row.node.type.layerDisplayName : "\(row.node.type.layerDisplayName) · \(row.previewText)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 130), spacing: 8, alignment: .leading)],
                alignment: .leading,
                spacing: 8
            ) {
                Button("Move Up", systemImage: "arrow.up") {
                    onMoveUp(row.path)
                }
                .disabled(row.isRoot || row.siblingIndex == 0)

                Button("Move Down", systemImage: "arrow.down") {
                    onMoveDown(row.path)
                }
                .disabled(row.isRoot || row.siblingIndex >= row.siblingCount - 1)

                Button("Duplicate", systemImage: "plus.square.on.square") {
                    onDuplicate(row.path)
                }
                .disabled(row.isRoot)

                Menu {
                    Button("VStack", systemImage: "arrow.up.and.down") {
                        onWrap(row.path, .vstack)
                    }
                    Button("HStack", systemImage: "arrow.left.and.right") {
                        onWrap(row.path, .hstack)
                    }
                    Button("ZStack", systemImage: "square.on.square") {
                        onWrap(row.path, .zstack)
                    }
                } label: {
                    Label("Wrap In", systemImage: "square.stack.3d.down.right")
                }
                .disabled(row.isRoot)

                Button(role: .destructive) {
                    onDelete(row.path)
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .disabled(row.isRoot)
            }
        }
    }

    nonisolated static func previewText(for node: WidgetNode) -> String {
        func clean(_ raw: String?) -> String {
            guard let raw else { return "" }
            return raw
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\n", with: " ")
        }

        switch node.type {
        case .text:
            return clean(node.text)
        case .liveDate:
            return clean(node.dateStyle?.rawValue ?? "live date")
        case .symbol:
            return clean(node.systemName ?? node.label)
        case .image:
            return clean(node.label ?? node.imageURL)
        case .badge:
            return clean(node.text ?? node.label ?? node.systemName)
        case .gauge:
            return clean(node.label ?? node.valueTemplate ?? node.value.map { String($0) })
        case .sparkline:
            if let key = node.valuesKey { return clean(key) }
            return clean(node.values.map { "\($0.count) values" })
        case .chart:
            return clean(node.valuesKey ?? node.chartType?.rawValue)
        case .shape:
            return clean(node.shapeKind?.rawValue)
        case .button:
            return clean(node.label ?? node.text ?? node.action?.type.rawValue)
        case .toggle:
            return clean(node.label ?? node.stateKey ?? node.text)
        case .grid:
            return clean(node.columns.map { "\($0) columns" })
        case .vstack, .hstack, .zstack:
            return clean(node.children.map { "\($0.count) children" })
        case .spacer, .divider:
            return ""
        }
    }

    private static func accessibilityLabel(for row: BuilderLayerRow, isSelected: Bool, findingCount: Int = 0) -> String {
        let summary = row.previewText
        var parts: [String] = [summary.isEmpty ? row.node.type.layerDisplayName : "\(row.node.type.layerDisplayName), \(summary)"]
        if row.node.modifiers?.surface == .liquidGlass {
            parts.append("Liquid Glass")
        }
        if findingCount > 0 {
            parts.append(findingCount == 1 ? "1 layout issue" : "\(findingCount) layout issues")
        }
        if isSelected {
            parts.append("selected")
        }
        return parts.joined(separator: ", ")
    }
}
