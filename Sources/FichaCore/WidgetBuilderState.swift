import Foundation
import Observation

/// Observable, testable state for the interactive visual builder.
///
/// The builder edits the layout for `activeFamily`: either the shared `document.root` or a
/// per-family override in `document.familyLayouts`. Every structural or document mutation is
/// undoable, while selection and preview-family changes are view-only. JSON editing preserves
/// the user's exact text while typing; visual edits regenerate canonical JSON only when the
/// current text no longer describes the document.
@MainActor
@Observable
public final class WidgetBuilderState {
    /// Current widget document. Mutate through the state methods so undo and JSON sync stay in step.
    public private(set) var document: WidgetDocument

    /// Family currently previewed/edited. `activeRoot` resolves to its override or the shared root.
    public private(set) var activeFamily: WidgetFamilyKind

    /// Exact JSON text shown in the JSON editor. Preserved verbatim while the user types.
    private var jsonTextIsUserEdited = false
    public private(set) var jsonText: String

    /// Diagnostics for the current JSON/document state.
    public private(set) var jsonErrors: [FichaValidationError]

    /// Child-index path of the selected node (root is `[]`), or `nil` when nothing is selected.
    public var selectedPath: [Int]?

    private let validator: FichaValidator

    /// Maximum number of undo snapshots kept in memory.
    private let maxUndoDepth = 100

    private struct Snapshot {
        let document: WidgetDocument
        let jsonText: String
        let selectedPath: [Int]?
    }

    private var undoStack: [Snapshot] = []
    private var redoStack: [Snapshot] = []

    public init(
        document: WidgetDocument,
        activeFamily: WidgetFamilyKind? = nil,
        validator: FichaValidator = FichaValidator()
    ) {
        self.document = document
        self.activeFamily = activeFamily ?? document.family
        self.validator = validator
        self.jsonText = Self.encode(document)
        self.jsonErrors = validator.validate(document)
        self.selectedPath = nil
    }

    // MARK: - Derived Layout

    /// Layout currently being previewed/edited: the active family's override if present, else `root`.
    public var activeRoot: WidgetNode {
        document.resolvedRoot(for: activeFamily)
    }

    /// `true` when `family` has its own layout override in `familyLayouts`.
    public func hasOverride(for family: WidgetFamilyKind) -> Bool {
        document.familyLayouts?[family] != nil
    }

    /// `true` when the currently active family has its own layout override.
    public var hasActiveOverride: Bool {
        hasOverride(for: activeFamily)
    }

    /// Number of family overrides currently defined.
    public var overrideCount: Int {
        document.familyLayouts?.count ?? 0
    }

    // MARK: - Family Selection & Overrides

    /// Switches the preview/editing family without modifying the document or undo history.
    public func setActiveFamily(_ family: WidgetFamilyKind) {
        guard family != activeFamily else { return }
        activeFamily = family
        pruneSelection()
    }

    /// Forks the shared `root` into a `familyLayouts[family]` override. Returns `false` if one exists.
    @discardableResult
    public func addOverride(for family: WidgetFamilyKind) -> Bool {
        guard document.familyLayouts?[family] == nil else { return false }
        var layouts = document.familyLayouts ?? [:]
        layouts[family] = document.root
        var updated = document
        updated.familyLayouts = layouts
        return applyDocumentChange(updated)
    }

    /// Convenience: forks an override for `activeFamily`.
    @discardableResult
    public func addOverrideForActiveFamily() -> Bool {
        addOverride(for: activeFamily)
    }

    /// Removes `familyLayouts[family]`, falling back to the shared root. Returns `false` if none exists.
    @discardableResult
    public func removeOverride(for family: WidgetFamilyKind) -> Bool {
        guard var layouts = document.familyLayouts, layouts.removeValue(forKey: family) != nil else {
            return false
        }
        var updated = document
        updated.familyLayouts = layouts.isEmpty ? nil : layouts
        return applyDocumentChange(updated)
    }

    /// Convenience: removes the active family's override.
    @discardableResult
    public func removeActiveOverride() -> Bool {
        removeOverride(for: activeFamily)
    }

    /// Resets an existing override back to a fresh copy of the shared root while keeping the override.
    @discardableResult
    public func resetOverride(for family: WidgetFamilyKind) -> Bool {
        guard document.familyLayouts?[family] != nil else { return false }
        var layouts = document.familyLayouts ?? [:]
        layouts[family] = document.root
        var updated = document
        updated.familyLayouts = layouts
        return applyDocumentChange(updated)
    }

    /// Convenience: resets the active family's override.
    @discardableResult
    public func resetActiveOverride() -> Bool {
        resetOverride(for: activeFamily)
    }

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

    // MARK: - Document Editing

    /// Replaces the whole document (e.g. from document inspector bindings). Undoable and syncs JSON.
    @discardableResult
    public func setDocument(_ newDocument: WidgetDocument, recordUndo: Bool = true) -> Bool {
        applyDocumentChange(newDocument, recordUndo: recordUndo)
    }

    /// Mutates the document in place (e.g. inspector field bindings). Undoable and syncs JSON.
    @discardableResult
    public func updateDocument(
        recordUndo: Bool = true,
        _ transform: (inout WidgetDocument) -> Void
    ) -> Bool {
        var updated = document
        transform(&updated)
        return applyDocumentChange(updated, recordUndo: recordUndo)
    }

    /// Updates or clears `dataSource.sampleJSON`. Undoable and syncs JSON.
    @discardableResult
    public func updateSampleJSON(_ newText: String?) -> Bool {
        var source = document.dataSource ?? WidgetDataSource()
        guard source.sampleJSON != newText else { return false }
        source.sampleJSON = newText
        var updated = document
        if source.url == nil && source.headers == nil && source.sampleJSON == nil {
            updated.dataSource = nil
        } else {
            updated.dataSource = source
        }
        return applyDocumentChange(updated)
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

    // MARK: - JSON Sync

    /// Applies user-edited JSON text. Valid JSON updates the document while preserving `newText`
    /// exactly (no reformatting, cursor-safe); invalid JSON keeps the last valid document and
    /// publishes diagnostics. Returns `true` when the text decoded and validated.
    @discardableResult
    public func setJSONText(_ newText: String) -> Bool {
        switch validator.validateJSON(newText) {
        case .success(let decoded):
            if Self.documentsMatchForJSONSync(decoded, document) {
                jsonText = newText
                jsonTextIsUserEdited = true
                jsonErrors = []
                return true
            }
            let oldPrimaryFamily = document.family
            pushUndoSnapshot()
            document = decoded
            jsonText = newText
            jsonTextIsUserEdited = true
            jsonErrors = []
            if activeFamily == oldPrimaryFamily {
                activeFamily = decoded.family
            }
            pruneSelection()
            return true

        case .failure(let failure):
            jsonText = newText
            jsonTextIsUserEdited = true
            jsonErrors = failure.errors
            return false
        }
    }

    /// Rewrites `jsonText` in canonical pretty-printed, sorted-key form when the current text is
    /// valid; otherwise refreshes diagnostics without dropping the user's text.
    public func formatJSON() {
        switch validator.validateJSON(jsonText) {
        case .success:
            jsonText = Self.encode(document)
            jsonTextIsUserEdited = false
            jsonErrors = validator.validate(document)
        case .failure(let failure):
            jsonErrors = failure.errors
        }
    }

    /// Canonical JSON representation of the current document.
    public static func canonicalJSON(for document: WidgetDocument) -> String {
        encode(document)
    }

    /// Decodes `jsonText` into a document without applying it, or `nil` when invalid.
    public func decodedJSONDocument() -> WidgetDocument? {
        guard let data = jsonText.data(using: .utf8) else { return nil }
        return try? Self.jsonDecoder.decode(WidgetDocument.self, from: data)
    }

    // MARK: - Undo / Redo

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }

    /// Restores the previous document, JSON text, and selection.
    public func undo() {
        guard let snapshot = undoStack.popLast() else { return }
        redoStack.append(Snapshot(document: document, jsonText: jsonText, selectedPath: selectedPath))
        restore(snapshot)
    }

    /// Reapplies the most recently undone snapshot.
    public func redo() {
        guard let snapshot = redoStack.popLast() else { return }
        undoStack.append(Snapshot(document: document, jsonText: jsonText, selectedPath: selectedPath))
        restore(snapshot)
    }

    // MARK: - Private Helpers

    @discardableResult
    private func applyDocumentChange(
        _ newDocument: WidgetDocument,
        recordUndo: Bool = true,
        pruningSelection: Bool = true
    ) -> Bool {
        guard newDocument != document else { return false }
        if recordUndo {
            pushUndoSnapshot()
        }
        document = newDocument
        jsonErrors = validator.validate(document)
        syncJSONFromDocument()
        if pruningSelection {
            pruneSelection()
        }
        return true
    }

    private func pushUndoSnapshot() {
        undoStack.append(
            Snapshot(document: document, jsonText: jsonText, selectedPath: selectedPath)
        )
        if undoStack.count > maxUndoDepth {
            undoStack.removeFirst(undoStack.count - maxUndoDepth)
        }
        redoStack.removeAll()
    }

    private func restore(_ snapshot: Snapshot) {
        let currentPrimaryFamily = document.family
        document = snapshot.document
        // When the user was viewing the primary family, keep activeFamily following document.family
        // so undoing/redoing a JSON edit that changed `family` also restores the previewed family.
        if activeFamily == currentPrimaryFamily {
            activeFamily = snapshot.document.family
        }
        jsonText = snapshot.jsonText
        jsonTextIsUserEdited = true
        jsonErrors = validator.validate(document)
        selectedPath = snapshot.selectedPath
        pruneSelection()
    }

    /// Applies a mutated active root, optionally selecting/pruning in the caller's order.
    @discardableResult
    private func commitActiveRoot(
        _ newRoot: WidgetNode,
        selecting newSelection: [Int]?,
        prune: Bool = true
    ) -> Bool {
        guard newRoot != activeRoot else { return false }
        var updated = document
        if updated.familyLayouts?[activeFamily] != nil {
            var layouts = updated.familyLayouts ?? [:]
            layouts[activeFamily] = newRoot
            updated.familyLayouts = layouts
        } else {
            updated.root = newRoot
        }
        guard applyDocumentChange(updated, pruningSelection: false) else { return false }
        if let newSelection {
            selectedPath = newSelection
        }
        if prune {
            pruneSelection()
        }
        return true
    }

    /// Regenerates JSON from the document unless the current text already describes it.
    private func syncJSONFromDocument() {
        if jsonTextIsUserEdited,
           let decoded = decodedJSONDocument(),
           Self.documentsMatchForJSONSync(decoded, document) {
            return
        }
        jsonText = Self.encode(document)
        jsonTextIsUserEdited = false
    }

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

    private static let jsonEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let jsonDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    /// Encodes a document in the same canonical format used by `FichaStore.exportJSON`.
    private static func encode(_ document: WidgetDocument) -> String {
        guard let data = try? jsonEncoder.encode(document) else { return "{}" }
        return String(decoding: data, as: UTF8.self)
    }

    /// Compares documents while tolerating ISO-8601 whole-second truncation of `updatedAt`.
    private static func documentsMatchForJSONSync(
        _ lhs: WidgetDocument,
        _ rhs: WidgetDocument
    ) -> Bool {
        if lhs == rhs { return true }
        var normalizedLeft = lhs
        var normalizedRight = rhs
        normalizedLeft.updatedAt = Date(
            timeIntervalSince1970: floor(lhs.updatedAt.timeIntervalSince1970)
        )
        normalizedRight.updatedAt = Date(
            timeIntervalSince1970: floor(rhs.updatedAt.timeIntervalSince1970)
        )
        return normalizedLeft == normalizedRight
    }
}
