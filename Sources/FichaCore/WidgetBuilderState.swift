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

    /// Synthesizes a sizing-audit-clean `familyLayouts[family]` override via `FichaFamilyLayoutAdapter`.
    /// Returns `false` if `family` is the primary family or already has an override.
    @discardableResult
    public func addAdaptedOverride(for family: WidgetFamilyKind) -> Bool {
        guard family != document.family, document.familyLayouts?[family] == nil else { return false }
        var layouts = document.familyLayouts ?? [:]
        layouts[family] = FichaFamilyLayoutAdapter.adapt(document, to: family)
        var updated = document
        updated.familyLayouts = layouts
        return applyDocumentChange(updated)
    }

    /// Generates sizing-audit-clean overrides for any families in `families` not yet declared,
    /// preserving all existing hand-crafted `familyLayouts`. Undoable and syncs JSON.
    @discardableResult
    public func generateMissingFamilyLayouts(
        for families: [WidgetFamilyKind] = WidgetFamilyKind.allCases
    ) -> Bool {
        let expanded = FichaFamilyLayoutAdapter.expanding(document, to: families, overwriteExisting: false)
        return applyDocumentChange(expanded)
    }

    /// Runs `FichaLayoutAutofixer.fix(_:)` on the current document and commits the repaired tree
    /// onto the undo stack when any fixes were applied.
    @discardableResult
    public func applyLayoutAutofix() -> FichaLayoutAutofixResult {
        let result = FichaLayoutAutofixer.fix(document)
        if !result.appliedFixes.isEmpty {
            _ = applyDocumentChange(result.document)
        }
        return result
    }

    /// Audits the active preview family (including un-overridden preview families) and groups
    /// `FichaLayoutFinding` items by node path for inline layer-tree diagnostics.
    public var activeFamilyFindingsByPath: [[Int]: [FichaLayoutFinding]] {
        var target = document
        if activeFamily != document.family && document.familyLayouts?[activeFamily] == nil {
            var layouts = document.familyLayouts ?? [:]
            layouts[activeFamily] = document.root
            target.familyLayouts = layouts
        }
        let findings = FichaLayoutAuditor().audit(target).filter { $0.family == activeFamily }
        var grouped: [[Int]: [FichaLayoutFinding]] = [:]
        for finding in findings {
            grouped[finding.nodePath, default: []].append(finding)
        }
        return grouped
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

    // MARK: - Internal & Private Helpers

    /// Applies a mutated active root, optionally selecting/pruning in the caller's order.
    @discardableResult
    func commitActiveRoot(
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
        let lhsSeconds = floor(lhs.updatedAt.timeIntervalSince1970)
        let rhsSeconds = floor(rhs.updatedAt.timeIntervalSince1970)
        guard lhsSeconds == rhsSeconds,
              lhs.id == rhs.id,
              lhs.family == rhs.family,
              lhs.name == rhs.name,
              lhs.refreshMinutes == rhs.refreshMinutes,
              lhs.accentHex == rhs.accentHex,
              lhs.widgetURL == rhs.widgetURL,
              lhs.entriesPath == rhs.entriesPath else {
            return false
        }
        var normalizedLeft = lhs
        var normalizedRight = rhs
        normalizedLeft.updatedAt = Date(timeIntervalSince1970: lhsSeconds)
        normalizedRight.updatedAt = Date(timeIntervalSince1970: rhsSeconds)
        return normalizedLeft == normalizedRight
    }
}
