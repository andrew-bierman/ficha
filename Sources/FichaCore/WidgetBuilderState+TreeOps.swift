import Foundation

/// Node lookup, selection remapping, and structural tree mutations for `WidgetBuilderState`.
extension WidgetBuilderState {
    // MARK: - Node Lookup & Selection

    /// Resolves a child-index path against a root node. Root is `[]`; children are addressed by index.
    public static func node(at path: [Int], in root: WidgetNode) -> WidgetNode? {
        var current = root
        for index in path {
            guard let children = current.children, children.indices.contains(index) else {
                return nil
            }
            current = children[index]
        }
        return current
    }

    /// Resolves a child-index path against the active layout root.
    public func node(at path: [Int]) -> WidgetNode? {
        Self.node(at: path, in: activeRoot)
    }

    /// Parent path of a node path; `nil` for the root path `[]`.
    public static func parentPath(of path: [Int]) -> [Int]? {
        guard !path.isEmpty else { return nil }
        return Array(path.dropLast())
    }

    /// Node types that can hold child nodes in the editor (renderer supports children on all of these).
    public static func isContainer(_ type: WidgetNodeType) -> Bool {
        switch type {
        case .vstack, .hstack, .zstack, .grid, .button:
            return true
        default:
            return false
        }
    }

    /// Selects a path if it resolves in the active layout; otherwise clears the selection.
    public func setSelection(_ path: [Int]?) {
        guard let path else {
            selectedPath = nil
            return
        }
        selectedPath = Self.node(at: path, in: activeRoot) == nil ? nil : path
    }

    /// Clears `selectedPath` when it no longer resolves against the active layout.
    public func pruneSelection() {
        guard let selectedPath else { return }
        if Self.node(at: selectedPath, in: activeRoot) == nil {
            self.selectedPath = nil
        }
    }

    /// Finds the first child-index path matching a node id in the active layout.
    public func path(ofNodeID id: String) -> [Int]? {
        func search(_ node: WidgetNode, path: [Int]) -> [Int]? {
            if node.id == id { return path }
            for (index, child) in (node.children ?? []).enumerated() {
                if let found = search(child, path: path + [index]) {
                    return found
                }
            }
            return nil
        }
        return search(activeRoot, path: [])
    }

    // MARK: - Structural Node Operations

    /// Inserts a node as a child of `parentPath` at `index` (append when `index` is `nil`).
    /// Returns the new node's path and selects it; parent must be a container type.
    @discardableResult
    public func insert(
        _ newNode: WidgetNode,
        intoParentAt parentPath: [Int],
        at index: Int? = nil
    ) -> [Int]? {
        var root = activeRoot
        var insertedIndex: Int?
        Self.mutateNode(&root, at: parentPath) { parent in
            guard Self.isContainer(parent.type) else { return }
            var children = parent.children ?? []
            let insertionIndex = index ?? children.count
            guard insertionIndex >= 0, insertionIndex <= children.count else { return }
            children.insert(newNode, at: insertionIndex)
            parent.children = children
            insertedIndex = insertionIndex
        }
        guard let insertedIndex else { return nil }
        let newPath = parentPath + [insertedIndex]
        guard commitActiveRoot(root, selecting: newPath) else { return nil }
        return newPath
    }

    /// Appends a node to the selected container (or the root container). If the root is a leaf it is
    /// wrapped in a `VStack` with the new component next to it. Returns the inserted node path.
    @discardableResult
    public func addComponent(_ newNode: WidgetNode) -> [Int]? {
        if let selectedPath, let selected = node(at: selectedPath), Self.isContainer(selected.type) {
            return insert(newNode, intoParentAt: selectedPath, at: nil)
        }
        if Self.isContainer(activeRoot.type) {
            return insert(newNode, intoParentAt: [], at: nil)
        }
        let wrapper = WidgetNode(
            id: UUID().uuidString,
            type: .vstack,
            children: [activeRoot, newNode]
        )
        guard commitActiveRoot(wrapper, selecting: [1]) else { return nil }
        return [1]
    }

    /// Swaps a node with its previous sibling. Returns `false` at the first sibling or invalid path.
    @discardableResult
    public func moveUp(at path: [Int]) -> Bool {
        move(at: path, by: -1)
    }

    /// Swaps a node with its next sibling. Returns `false` at the last sibling or invalid path.
    @discardableResult
    public func moveDown(at path: [Int]) -> Bool {
        move(at: path, by: 1)
    }

    /// Moves a node by `offset` positions among its siblings, remapping selection to follow the node.
    @discardableResult
    public func move(at path: [Int], by offset: Int) -> Bool {
        guard let index = path.last, !path.isEmpty, offset != 0 else { return false }
        let parentPath = Array(path.dropLast())
        let target = index + offset
        var root = activeRoot
        var moved = false
        Self.mutateNode(&root, at: parentPath) { parent in
            guard var children = parent.children,
                  children.indices.contains(index),
                  children.indices.contains(target) else { return }
            let movedNode = children.remove(at: index)
            children.insert(movedNode, at: target)
            parent.children = children
            moved = true
        }
        guard moved else { return false }
        let oldSelection = selectedPath
        guard commitActiveRoot(root, selecting: nil, prune: false) else { return false }
        selectedPath = Self.selectionAfterMove(oldSelection, path: path, target: target)
        pruneSelection()
        return true
    }

    /// Deep-copies a node (regenerating every node id) as its next sibling and selects the copy.
    @discardableResult
    public func duplicate(at path: [Int]) -> [Int]? {
        guard let index = path.last, !path.isEmpty else { return nil }
        let parentPath = Array(path.dropLast())
        var root = activeRoot
        var inserted = false
        Self.mutateNode(&root, at: parentPath) { parent in
            guard var children = parent.children, children.indices.contains(index) else { return }
            children.insert(Self.duplicatedNode(children[index]), at: index + 1)
            parent.children = children
            inserted = true
        }
        guard inserted else { return nil }
        let newPath = parentPath + [index + 1]
        guard commitActiveRoot(root, selecting: newPath) else { return nil }
        return newPath
    }

    /// Wraps a non-root node in a new `vstack`, `hstack`, or `zstack` container at the same position.
    /// Returns the wrapper path, or `nil` for invalid paths/types.
    @discardableResult
    public func wrap(at path: [Int], in type: WidgetNodeType) -> [Int]? {
        guard !path.isEmpty else { return nil }
        guard type == .vstack || type == .hstack || type == .zstack else { return nil }
        var root = activeRoot
        var wrapped = false
        Self.mutateNode(&root, at: path) { node in
            let wrapper = WidgetNode(id: UUID().uuidString, type: type, children: [node])
            node = wrapper
            wrapped = true
        }
        guard wrapped else { return nil }
        let oldSelection = selectedPath
        guard commitActiveRoot(root, selecting: nil, prune: false) else { return nil }
        selectedPath = Self.selectionAfterWrap(oldSelection, wrappedPath: path)
        pruneSelection()
        return path
    }

    /// Deletes a non-root node. Selecting it or a descendant moves selection to its parent.
    @discardableResult
    public func delete(at path: [Int]) -> Bool {
        guard let index = path.last, !path.isEmpty else { return false }
        let parentPath = Array(path.dropLast())
        var root = activeRoot
        var deleted = false
        Self.mutateNode(&root, at: parentPath) { parent in
            guard var children = parent.children, children.indices.contains(index) else { return }
            children.remove(at: index)
            parent.children = children.isEmpty ? nil : children
            deleted = true
        }
        guard deleted else { return false }
        let oldSelection = selectedPath
        guard commitActiveRoot(root, selecting: nil, prune: false) else { return false }
        selectedPath = Self.selectionAfterDelete(oldSelection, deletedPath: path)
        pruneSelection()
        return true
    }

    /// Replaces the node at `path` in the active layout (root path `[]` replaces the layout root).
    @discardableResult
    public func setNode(_ node: WidgetNode, at path: [Int]) -> Bool {
        var root = activeRoot
        var changed = false
        let found = Self.mutateNode(&root, at: path) { current in
            guard current != node else { return }
            current = node
            changed = true
        }
        guard found, changed else { return false }
        return commitActiveRoot(root, selecting: nil, prune: true)
    }

    /// Mutates the node at `path` in place. Returns `false` when the path is invalid or nothing changed.
    @discardableResult
    public func updateNode(at path: [Int], _ transform: (inout WidgetNode) -> Void) -> Bool {
        var root = activeRoot
        var changed = false
        let found = Self.mutateNode(&root, at: path) { current in
            let before = current
            transform(&current)
            if current != before {
                changed = true
            }
        }
        guard found, changed else { return false }
        return commitActiveRoot(root, selecting: nil, prune: true)
    }

    // MARK: - Private Tree Helpers

    /// Deep-copies a node, regenerating ids recursively so duplicated subtrees stay addressable.
    private static func duplicatedNode(_ node: WidgetNode) -> WidgetNode {
        var copy = node
        copy.id = UUID().uuidString
        copy.children = node.children?.map(duplicatedNode)
        return copy
    }

    /// Mutates the node at `path` in place. Returns `true` when the path resolved and transform ran.
    @discardableResult
    private static func mutateNode(
        _ node: inout WidgetNode,
        at path: [Int],
        _ transform: (inout WidgetNode) -> Void
    ) -> Bool {
        guard let first = path.first else {
            transform(&node)
            return true
        }
        guard var children = node.children, children.indices.contains(first) else {
            return false
        }
        var child = children[first]
        let resolved = mutateNode(&child, at: Array(path.dropFirst()), transform)
        children[first] = child
        node.children = children
        return resolved
    }

    /// Remaps selection when a node moves among siblings.
    private static func selectionAfterMove(
        _ selection: [Int]?,
        path: [Int],
        target: Int
    ) -> [Int]? {
        guard let selection else { return nil }
        let parentPath = Array(path.dropLast())
        let newPath = parentPath + [target]

        if selection.starts(with: path) {
            return newPath + Array(selection.dropFirst(path.count))
        }
        if selection.starts(with: parentPath), selection.count == parentPath.count + 1,
           let siblingIndex = selection.last, let originalIndex = path.last {
            var newIndex = siblingIndex
            if siblingIndex == originalIndex {
                newIndex = target
            } else if target > originalIndex, siblingIndex > originalIndex, siblingIndex <= target {
                newIndex = siblingIndex - 1
            } else if target < originalIndex, siblingIndex >= target, siblingIndex < originalIndex {
                newIndex = siblingIndex + 1
            }
            return parentPath + [newIndex]
        }
        return selection
    }

    /// Remaps selection when the node at `wrappedPath` is wrapped in a new container.
    private static func selectionAfterWrap(_ selection: [Int]?, wrappedPath: [Int]) -> [Int]? {
        guard let selection, selection.starts(with: wrappedPath) else { return selection }
        if selection.count == wrappedPath.count {
            return selection
        }
        return wrappedPath + [0] + Array(selection.dropFirst(wrappedPath.count))
    }

    /// Remaps selection when the node at `deletedPath` is removed.
    private static func selectionAfterDelete(_ selection: [Int]?, deletedPath: [Int]) -> [Int]? {
        guard let selection else { return nil }
        let parentPath = Array(deletedPath.dropLast())
        let deletedIndex = deletedPath.last ?? 0

        if selection.starts(with: deletedPath) {
            return parentPath
        }
        if selection.starts(with: parentPath), selection.count == parentPath.count + 1,
           let siblingIndex = selection.last, siblingIndex > deletedIndex {
            return parentPath + [siblingIndex - 1]
        }
        return selection
    }
}
