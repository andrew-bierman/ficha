import XCTest
import SwiftUI
@testable import FichaCore

@MainActor
final class WidgetBuilderStateTests: XCTestCase {
    private let fixedDate = Date(timeIntervalSince1970: 1_700_000_000)

    private func makeDocument() -> WidgetDocument {
        let root = WidgetNode(
            id: "root",
            type: .vstack,
            children: [
                WidgetNode(id: "text-0", type: .text, text: "Hello"),
                WidgetNode(
                    id: "hstack-1",
                    type: .hstack,
                    children: [
                        WidgetNode(id: "text-1-0", type: .text, text: "A"),
                        WidgetNode(id: "text-1-1", type: .text, text: "B")
                    ]
                ),
                WidgetNode(id: "symbol-2", type: .symbol, systemName: "star.fill", label: "Star")
            ]
        )
        return WidgetDocument(
            id: UUID(uuidString: "11111111-2222-3333-4444-555555555555")!,
            name: "Builder Test",
            family: .small,
            refreshMinutes: 30,
            accentHex: "#38BDF8",
            background: .solid("#0F172A"),
            dataSource: WidgetDataSource(sampleJSON: "{\"title\":\"Hi\"}"),
            root: root,
            familyLayouts: nil,
            widgetURL: "ficha://open",
            entriesPath: "items",
            relevance: WidgetRelevance(score: 75, durationMinutes: 120),
            updatedAt: fixedDate
        )
    }

    private func makeLeafDocument() -> WidgetDocument {
        var doc = makeDocument()
        doc.root = WidgetNode(id: "leaf", type: .text, text: "Only")
        doc.familyLayouts = nil
        return doc
    }

    // MARK: - Initialization & Lossless JSON Round Trip

    func testInitialStateExposesCanonicalJSONAndDocument() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)

        XCTAssertEqual(state.document, doc)
        XCTAssertEqual(state.activeFamily, .small)
        XCTAssertEqual(state.activeRoot, doc.root)
        XCTAssertNil(state.selectedPath)
        XCTAssertTrue(state.jsonErrors.isEmpty)
        XCTAssertFalse(state.canUndo)
        XCTAssertFalse(state.canRedo)
        XCTAssertEqual(state.decodedJSONDocument(), doc)
        XCTAssertEqual(state.jsonText, WidgetBuilderState.canonicalJSON(for: doc))
    }

    func testComplexDocumentJSONRoundTripIsLossless() {
        var doc = makeDocument()
        doc.background = .gradient("#111111", "#222222", direction: .topToBottom)
        doc.familyLayouts = [
            .large: WidgetNode(
                id: "large-root",
                type: .hstack,
                children: [
                    WidgetNode(id: "large-gauge", type: .gauge, label: "Score", value: 0.7)
                ]
            ),
            .accessoryCircular: WidgetNode(id: "circ", type: .gauge, label: "C", value: 0.5, gaugeStyle: .circular)
        ]
        doc.dataSource = WidgetDataSource(
            url: "https://example.com/data.json",
            headers: ["X-Test": "1"],
            sampleJSON: "{\"score\":0.7}"
        )

        let state = WidgetBuilderState(document: doc)
        XCTAssertEqual(state.decodedJSONDocument(), doc)
        XCTAssertTrue(state.jsonErrors.isEmpty)

        // Feeding the exported text back in must not mutate the document, record undo, or reformat text.
        let exported = state.jsonText
        XCTAssertTrue(state.setJSONText(exported))
        XCTAssertEqual(state.document, doc)
        XCTAssertEqual(state.jsonText, exported)
        XCTAssertFalse(state.canUndo)
        XCTAssertTrue(state.jsonErrors.isEmpty)
    }

    func testSetJSONTextPreservesUserFormattingAndAppliesDocument() {
        let state = WidgetBuilderState(document: makeDocument())
        let customJSON = """
        {
          "name":"Custom Name",
          "family":"medium",
          "refreshMinutes":45,
          "accentHex":"#112233",
          "background":{"type":"solid","hex":"#000000"},
          "root":{
            "type":"hstack",
            "children":[{"type":"text","text":"Hi"},{"type":"text","text":"There"}]
          },
          "dataSource":{"sampleJSON":"{\\"title\\":\\"Custom\\"}"},
          "updatedAt":"2023-11-14T22:13:20Z"
        }
        """

        XCTAssertTrue(state.setJSONText(customJSON))
        XCTAssertEqual(state.jsonText, customJSON, "JSON text must be preserved verbatim, not reformatted")
        XCTAssertEqual(state.document.name, "Custom Name")
        XCTAssertEqual(state.document.family, .medium)
        XCTAssertEqual(state.document.refreshMinutes, 45)
        XCTAssertEqual(state.document.root.type, .hstack)
        XCTAssertEqual(state.document.root.children?.count, 2)
        XCTAssertTrue(state.jsonErrors.isEmpty)
        XCTAssertTrue(state.canUndo, "A valid JSON edit that changes the document is undoable")

        state.undo()
        XCTAssertEqual(state.document.name, "Builder Test")
        XCTAssertEqual(state.jsonText, WidgetBuilderState.canonicalJSON(for: makeDocument()))
    }

    func testSetJSONTextWithOnlyWhitespaceChangesKeepsDocumentAndFormatting() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)
        let spaced = "\n\n" + WidgetBuilderState.canonicalJSON(for: doc).replacingOccurrences(of: "\n", with: "\n\n") + "\n"
        XCTAssertTrue(state.setJSONText(spaced))
        XCTAssertEqual(state.jsonText, spaced)
        XCTAssertEqual(state.document, doc)
        XCTAssertFalse(state.canUndo)
        XCTAssertTrue(state.jsonErrors.isEmpty)
    }

    func testInvalidJSONPreservesTextDocumentAndReportsErrors() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)
        let invalid = "{ \"name\": \"Broken\","

        XCTAssertFalse(state.setJSONText(invalid))
        XCTAssertEqual(state.jsonText, invalid)
        XCTAssertEqual(state.document, doc)
        XCTAssertFalse(state.jsonErrors.isEmpty)
        XCTAssertFalse(state.canUndo)

        // Schema errors (valid JSON, invalid spec) also keep the last valid document.
        let emptyNameJSON = """
        {"name":"   ","root":{"type":"text","text":"x"}}
        """
        XCTAssertFalse(state.setJSONText(emptyNameJSON))
        XCTAssertEqual(state.jsonText, emptyNameJSON)
        XCTAssertEqual(state.document, doc)
        XCTAssertTrue(state.jsonErrors.contains(.emptyName))
        XCTAssertFalse(state.canUndo)

        // A subsequent valid edit recovers cleanly.
        XCTAssertTrue(state.setJSONText(WidgetBuilderState.canonicalJSON(for: doc)))
        XCTAssertTrue(state.jsonErrors.isEmpty)
        XCTAssertEqual(state.document, doc)
    }

    func testFormatJSONCanonicalizesValidText() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)
        let messy = WidgetBuilderState.canonicalJSON(for: doc).replacingOccurrences(of: "\n", with: "\n\n")
        XCTAssertTrue(state.setJSONText(messy))
        XCTAssertEqual(state.jsonText, messy)

        state.formatJSON()
        XCTAssertEqual(state.jsonText, WidgetBuilderState.canonicalJSON(for: doc))
        XCTAssertEqual(state.document, doc)
        XCTAssertTrue(state.jsonErrors.isEmpty)
    }

    func testVisualMutationSyncsJSONAndUndoRestoresPreviousFormatting() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)
        let custom = WidgetBuilderState.canonicalJSON(for: doc).replacingOccurrences(of: "\n", with: "\n\n")
        XCTAssertTrue(state.setJSONText(custom))
        XCTAssertEqual(state.jsonText, custom)

        XCTAssertTrue(state.updateNode(at: [0]) { $0.text = "Updated" })
        XCTAssertNotEqual(state.jsonText, custom)
        XCTAssertEqual(state.decodedJSONDocument(), state.document)
        XCTAssertEqual(state.document.root.children?[0].text, "Updated")

        state.undo()
        XCTAssertEqual(state.jsonText, custom)
        XCTAssertEqual(state.document, doc)
    }

    func testJSONEditFollowsPrimaryFamilyOnlyWhenNotOverriddenBySelection() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)
        var medium = doc
        medium.family = .medium
        XCTAssertTrue(state.setJSONText(WidgetBuilderState.canonicalJSON(for: medium)))
        XCTAssertEqual(state.activeFamily, .medium)

        state.setActiveFamily(.large)
        var large = medium
        large.name = "Large Edit"
        XCTAssertTrue(state.setJSONText(WidgetBuilderState.canonicalJSON(for: large)))
        XCTAssertEqual(state.activeFamily, .large)
    }

    func testUndoRedoJSONFamilyChangeRestoresActiveFamily() {
        var medium = makeDocument()
        medium.family = .medium
        let state = WidgetBuilderState(document: makeDocument())
        XCTAssertEqual(state.activeFamily, .small)

        XCTAssertTrue(state.setJSONText(WidgetBuilderState.canonicalJSON(for: medium)))
        XCTAssertEqual(state.activeFamily, .medium)

        state.undo()
        XCTAssertEqual(state.document.family, .small)
        XCTAssertEqual(state.activeFamily, .small)

        state.redo()
        XCTAssertEqual(state.document.family, .medium)
        XCTAssertEqual(state.activeFamily, .medium)

        // If the user is previewing a non-primary family, a JSON edit to the primary family
        // must not steal the active preview family on edit, undo, or redo.
        var large = makeDocument()
        large.family = .large
        let state2 = WidgetBuilderState(document: makeDocument())
        state2.setActiveFamily(.extraLarge)
        XCTAssertTrue(state2.setJSONText(WidgetBuilderState.canonicalJSON(for: large)))
        XCTAssertEqual(state2.activeFamily, .extraLarge)

        state2.undo()
        XCTAssertEqual(state2.document.family, .small)
        XCTAssertEqual(state2.activeFamily, .extraLarge)

        state2.redo()
        XCTAssertEqual(state2.document.family, .large)
        XCTAssertEqual(state2.activeFamily, .extraLarge)
    }

    func testJSONEditPrunesStaleSelection() {
        var doc = makeDocument()
        doc.root = WidgetNode(id: "simple", type: .text, text: "One")
        let state = WidgetBuilderState(document: doc)
        state.setSelection([])
        XCTAssertEqual(state.selectedPath, [])
        var changed = doc
        changed.name = "Renamed"
        XCTAssertTrue(state.setJSONText(WidgetBuilderState.canonicalJSON(for: changed)))
        XCTAssertEqual(state.selectedPath, [])
        state.setSelection([0])
        XCTAssertNil(state.selectedPath, "Selecting an invalid path clears selection")
    }

    // MARK: - Node Lookup & Selection

    func testNodeLookupAndPathHelpers() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)

        XCTAssertEqual(state.node(at: [])?.id, "root")
        XCTAssertEqual(state.node(at: [1])?.id, "hstack-1")
        XCTAssertEqual(state.node(at: [1, 0])?.text, "A")
        XCTAssertEqual(state.node(at: [2])?.systemName, "star.fill")
        XCTAssertNil(state.node(at: [3]))
        XCTAssertNil(state.node(at: [0, 0]))
        XCTAssertEqual(state.path(ofNodeID: "root"), [])
        XCTAssertEqual(state.path(ofNodeID: "text-1-1"), [1, 1])
        XCTAssertNil(state.path(ofNodeID: "missing"))

        XCTAssertNil(WidgetBuilderState.parentPath(of: []))
        XCTAssertEqual(WidgetBuilderState.parentPath(of: [1, 2]), [1])
        XCTAssertTrue(WidgetBuilderState.isContainer(.vstack))
        XCTAssertTrue(WidgetBuilderState.isContainer(.hstack))
        XCTAssertTrue(WidgetBuilderState.isContainer(.zstack))
        XCTAssertTrue(WidgetBuilderState.isContainer(.grid))
        XCTAssertTrue(WidgetBuilderState.isContainer(.button))
        XCTAssertFalse(WidgetBuilderState.isContainer(.text))
        XCTAssertFalse(WidgetBuilderState.isContainer(.spacer))
        XCTAssertFalse(WidgetBuilderState.isContainer(.toggle))
    }

    func testSetSelectionValidatesPath() {
        let state = WidgetBuilderState(document: makeDocument())
        state.setSelection([1, 1])
        XCTAssertEqual(state.selectedPath, [1, 1])
        state.setSelection([9])
        XCTAssertNil(state.selectedPath)
        state.setSelection([0])
        state.setSelection(nil)
        XCTAssertNil(state.selectedPath)
    }

    // MARK: - Insert / Add Component

    func testInsertIntoContainerAppendsOrInsertsAtIndexAndSelects() {
        let state = WidgetBuilderState(document: makeDocument())
        let inserted = WidgetNode(id: "new-0", type: .text, text: "Inserted")

        let insertedPath = state.insert(inserted, intoParentAt: [], at: 0)
        XCTAssertEqual(insertedPath, [0])
        XCTAssertEqual(state.selectedPath, [0])
        XCTAssertEqual(state.document.root.children?.map(\.id), ["new-0", "text-0", "hstack-1", "symbol-2"])
        XCTAssertTrue(state.canUndo)

        let appendedPath = state.insert(WidgetNode(id: "new-child", type: .text, text: "Child"), intoParentAt: [2])
        XCTAssertEqual(appendedPath, [2, 2])
        XCTAssertEqual(state.selectedPath, [2, 2])
        XCTAssertEqual(state.document.root.children?[2].children?.last?.id, "new-child")

        state.undo()
        XCTAssertEqual(state.document.root.children?[2].children?.count, 2)
        XCTAssertEqual(state.selectedPath, [0])
        state.redo()
        XCTAssertEqual(state.document.root.children?[2].children?.count, 3)
        XCTAssertEqual(state.selectedPath, [2, 2])
    }

    func testInsertRejectsInvalidParentsAndIndexesWithoutRecordingUndo() {
        let state = WidgetBuilderState(document: makeDocument())
        let node = WidgetNode(id: "x", type: .text, text: "X")

        XCTAssertNil(state.insert(node, intoParentAt: [0]), "Leaf nodes cannot receive children")
        XCTAssertNil(state.insert(node, intoParentAt: [9]))
        XCTAssertNil(state.insert(node, intoParentAt: [], at: 99))
        XCTAssertNil(state.insert(node, intoParentAt: [], at: -1))
        XCTAssertNil(state.insert(node, intoParentAt: [], at: Int.max))
        XCTAssertFalse(state.canUndo)
        XCTAssertEqual(state.document, makeDocument())
    }

    func testAddComponentUsesSelectedContainerThenRoot() {
        let state = WidgetBuilderState(document: makeDocument())
        let first = WidgetNode(id: "first", type: .text, text: "First")

        // No selection: append to root container.
        XCTAssertEqual(state.addComponent(first), [3])
        XCTAssertEqual(state.selectedPath, [3])

        // Selected container: append into it.
        state.setSelection([1])
        let second = WidgetNode(id: "second", type: .text, text: "Second")
        XCTAssertEqual(state.addComponent(second), [1, 2])
        XCTAssertEqual(state.document.root.children?[1].children?.map(\.id), ["text-1-0", "text-1-1", "second"])
        XCTAssertEqual(state.selectedPath, [1, 2])

        // Selected leaf: fall back to appending to the root container.
        state.setSelection([0])
        let third = WidgetNode(id: "third", type: .text, text: "Third")
        XCTAssertEqual(state.addComponent(third), [4])
        XCTAssertEqual(state.selectedPath, [4])
    }

    func testAddComponentWrapsLeafRootInVStack() {
        let state = WidgetBuilderState(document: makeLeafDocument())
        let added = WidgetNode(id: "added", type: .text, text: "Added")
        XCTAssertEqual(state.addComponent(added), [1])
        XCTAssertEqual(state.document.root.type, .vstack)
        XCTAssertEqual(state.document.root.children?.map(\.id), ["leaf", "added"])
        XCTAssertEqual(state.selectedPath, [1])
        XCTAssertEqual(state.decodedJSONDocument(), state.document)

        state.undo()
        XCTAssertEqual(state.document.root.id, "leaf")
        XCTAssertEqual(state.document.root.type, .text)
        XCTAssertTrue(state.document.root.children == nil)
    }

    // MARK: - Move Up / Down

    func testMoveUpAndMoveDownReorderSiblingsAndRemapSelection() {
        let state = WidgetBuilderState(document: makeDocument())
        state.setSelection([0])

        XCTAssertTrue(state.moveDown(at: [0]))
        XCTAssertEqual(state.document.root.children?.map(\.id), ["hstack-1", "text-0", "symbol-2"])
        XCTAssertEqual(state.selectedPath, [1])

        XCTAssertTrue(state.moveUp(at: [1]))
        XCTAssertEqual(state.document.root.children?.map(\.id), ["text-0", "hstack-1", "symbol-2"])
        XCTAssertEqual(state.selectedPath, [0])

        // Boundaries are no-ops without adding undo entries.
        let boundaryState = WidgetBuilderState(document: makeDocument())
        XCTAssertFalse(boundaryState.moveUp(at: [0]))
        XCTAssertFalse(boundaryState.moveDown(at: [2]))
        XCTAssertFalse(boundaryState.moveUp(at: []))
        XCTAssertFalse(boundaryState.moveUp(at: [9]))
        XCTAssertFalse(boundaryState.moveUp(at: [0, 0]))
        XCTAssertFalse(boundaryState.canUndo)
        XCTAssertEqual(boundaryState.document, makeDocument())
    }

    func testMoveRemapsDescendantSelection() {
        let state = WidgetBuilderState(document: makeDocument())
        state.setSelection([1, 1])

        XCTAssertTrue(state.moveDown(at: [1]))
        XCTAssertEqual(state.document.root.children?.map(\.id), ["text-0", "symbol-2", "hstack-1"])
        XCTAssertEqual(state.selectedPath, [2, 1])
        XCTAssertEqual(state.node(at: state.selectedPath!)?.text, "B")

        XCTAssertTrue(state.moveUp(at: [2]))
        XCTAssertEqual(state.selectedPath, [1, 1])
        XCTAssertEqual(state.node(at: state.selectedPath!)?.id, "text-1-1")
    }

    func testMoveRemapsSiblingSelection() {
        let state = WidgetBuilderState(document: makeDocument())
        state.setSelection([1])
        XCTAssertTrue(state.moveDown(at: [0]))
        // text-0 moved from 0 to 1, hstack-1 moved from 1 to 0; selected hstack should be [0].
        XCTAssertEqual(state.selectedPath, [0])
        XCTAssertEqual(state.node(at: state.selectedPath!)?.id, "hstack-1")
    }

    // MARK: - Duplicate

    func testDuplicateDeepCopiesWithFreshIDsAndSelectsCopy() {
        let state = WidgetBuilderState(document: makeDocument())
        state.setSelection([0])

        let copyPath = state.duplicate(at: [0])
        XCTAssertEqual(copyPath, [1])
        XCTAssertEqual(state.selectedPath, [1])
        let children = state.document.root.children ?? []
        XCTAssertEqual(children.count, 4)
        XCTAssertEqual(children[0].id, "text-0")
        XCTAssertEqual(children[2].id, "hstack-1")
        XCTAssertEqual(children[3].id, "symbol-2")
        XCTAssertNotEqual(children[1].id, "text-0")
        XCTAssertEqual(children[0].text, children[1].text)

        state.undo()
        XCTAssertNil(state.duplicate(at: []))
        XCTAssertNil(state.duplicate(at: [9]))
        XCTAssertTrue(state.duplicate(at: [1]) != nil)

        // Duplicating a subtree regenerates ids recursively.
        let state2 = WidgetBuilderState(document: makeDocument())
        guard let hstackCopyPath = state2.duplicate(at: [1]) else {
            return XCTFail("Expected duplicate to succeed")
        }
        XCTAssertEqual(hstackCopyPath, [2])
        let original = state2.document.root.children?[1]
        let copy = state2.document.root.children?[2]
        XCTAssertEqual(copy?.type, original?.type)
        XCTAssertEqual(copy?.children?.count, original?.children?.count)
        XCTAssertEqual(copy?.children?.compactMap(\.text), original?.children?.compactMap(\.text))
        let originalIDs = Set((original?.children ?? []).map(\.id))
        let copyIDs = Set((copy?.children ?? []).map(\.id))
        XCTAssertTrue(originalIDs.isDisjoint(with: copyIDs))
        XCTAssertNotEqual(copy?.id, original?.id)
    }

    // MARK: - Wrap

    func testWrapInContainersRemapsSelectionAndRejectsInvalidInputs() {
        let state = WidgetBuilderState(document: makeDocument())

        let wrapPath = state.wrap(at: [0], in: .hstack)
        XCTAssertEqual(wrapPath, [0])
        let wrapper = state.document.root.children?[0]
        XCTAssertEqual(wrapper?.type, .hstack)
        XCTAssertEqual(wrapper?.children?.count, 1)
        XCTAssertEqual(wrapper?.children?.first?.id, "text-0")
        XCTAssertNotEqual(wrapper?.id, "text-0")

        state.undo()

        state.setSelection([1, 1])
        XCTAssertEqual(state.wrap(at: [1], in: .zstack), [1])
        XCTAssertEqual(state.document.root.children?[1].type, .zstack)
        XCTAssertEqual(state.document.root.children?[1].children?.first?.type, .hstack)
        XCTAssertEqual(state.selectedPath, [1, 0, 1])
        XCTAssertEqual(state.node(at: state.selectedPath!)?.text, "B")

        // Wrapping the selected node itself keeps the same path (now pointing at the wrapper).
        state.setSelection([0])
        XCTAssertEqual(state.wrap(at: [0], in: .vstack), [0])
        XCTAssertEqual(state.selectedPath, [0])
        XCTAssertEqual(state.node(at: [0])?.type, .vstack)

        XCTAssertNil(state.wrap(at: [], in: .vstack))
        XCTAssertNil(state.wrap(at: [9], in: .vstack))
        XCTAssertNil(state.wrap(at: [0], in: .text))
        XCTAssertNil(state.wrap(at: [0], in: .grid))
    }

    // MARK: - Delete

    func testDeleteRemovesNodeAndRemapsSelection() {
        let state = WidgetBuilderState(document: makeDocument())
        state.setSelection([2])

        XCTAssertTrue(state.delete(at: [2]))
        XCTAssertEqual(state.document.root.children?.map(\.id), ["text-0", "hstack-1"])
        XCTAssertEqual(state.selectedPath, [], "Deleting the selected node selects its parent")

        // Deleting a node before a selected sibling decrements the selected index.
        state.setSelection([1])
        XCTAssertTrue(state.delete(at: [0]))
        XCTAssertEqual(state.selectedPath, [0])
        XCTAssertEqual(state.node(at: state.selectedPath!)?.id, "hstack-1")

        // Selection of a descendant of the deleted node moves to the parent.
        let state2 = WidgetBuilderState(document: makeDocument())
        state2.setSelection([1, 1])
        XCTAssertTrue(state2.delete(at: [1]))
        XCTAssertEqual(state2.document.root.children?.map(\.id), ["text-0", "symbol-2"])
        XCTAssertEqual(state2.selectedPath, [])
        XCTAssertTrue(state2.canUndo)
        state2.undo()
        XCTAssertEqual(state2.document, makeDocument())

        XCTAssertFalse(state2.delete(at: []))
        XCTAssertFalse(state2.delete(at: [9]))
    }

    func testDeletingLastChildClearsChildrenArray() {
        let state = WidgetBuilderState(document: makeDocument())
        XCTAssertTrue(state.delete(at: [0]))
        XCTAssertTrue(state.delete(at: [0]))
        XCTAssertTrue(state.delete(at: [0]))
        XCTAssertNil(state.document.root.children)
        XCTAssertNil(state.node(at: [0]))
    }

    // MARK: - Update / Set Node

    func testUpdateNodeAndSetNodeSyncJSONAndUndo() {
        let state = WidgetBuilderState(document: makeDocument())
        XCTAssertTrue(state.updateNode(at: [0]) { $0.text = "Updated" })
        XCTAssertEqual(state.node(at: [0])?.text, "Updated")
        XCTAssertEqual(state.decodedJSONDocument(), state.document)
        XCTAssertFalse(state.updateNode(at: [0]) { _ in }, "No-op updates return false")
        XCTAssertFalse(state.updateNode(at: [9]) { $0.text = "Nope" })
        XCTAssertTrue(state.canUndo)

        let replacement = WidgetNode(id: "replaced", type: .text, text: "Replaced")
        XCTAssertTrue(state.setNode(replacement, at: [0]))
        XCTAssertEqual(state.node(at: [0]), replacement)
        XCTAssertFalse(state.setNode(replacement, at: [0]))

        state.undo()
        XCTAssertEqual(state.node(at: [0])?.id, "text-0")
        state.undo()
        XCTAssertEqual(state.node(at: [0])?.text, "Hello")
    }

    func testSetNodeAtRootReplacesActiveLayoutRootOnly() {
        var doc = makeDocument()
        doc.familyLayouts = [.large: WidgetNode(id: "large-root", type: .text, text: "Large")]
        let state = WidgetBuilderState(document: doc)
        state.setActiveFamily(.large)

        let replacement = WidgetNode(id: "new-large", type: .hstack, children: [])
        XCTAssertTrue(state.setNode(replacement, at: []))
        XCTAssertEqual(state.document.familyLayouts?[.large]?.id, "new-large")
        XCTAssertEqual(state.document.root, doc.root)

        state.setActiveFamily(.small)
        let rootReplacement = WidgetNode(id: "new-root", type: .text, text: "Root")
        XCTAssertTrue(state.setNode(rootReplacement, at: []))
        XCTAssertEqual(state.document.root.id, "new-root")
        XCTAssertEqual(state.document.familyLayouts?[.large]?.id, "new-large")
    }

    // MARK: - Family Layouts

    func testOverrideForkEditResetAndRemove() {
        let state = WidgetBuilderState(document: makeDocument())
        state.setActiveFamily(.large)

        // Without an override, edits target the shared root.
        XCTAssertTrue(state.updateNode(at: [0]) { $0.text = "Shared Edit" })
        XCTAssertEqual(state.document.root.children?[0].text, "Shared Edit")
        XCTAssertNil(state.document.familyLayouts)

        // Fork creates a copy of root for the active family.
        XCTAssertTrue(state.addOverride(for: .large))
        XCTAssertTrue(state.hasOverride(for: .large))
        XCTAssertTrue(state.hasActiveOverride)
        XCTAssertEqual(state.overrideCount, 1)
        XCTAssertEqual(state.document.familyLayouts?[.large], state.document.root)
        XCTAssertFalse(state.addOverride(for: .large))

        // Editing the override does not touch the shared root.
        XCTAssertTrue(state.updateNode(at: [0]) { $0.text = "Override Edit" })
        XCTAssertEqual(state.document.familyLayouts?[.large]?.children?[0].text, "Override Edit")
        XCTAssertEqual(state.document.root.children?[0].text, "Shared Edit")

        // Switching family edits root, not the override.
        state.setActiveFamily(.small)
        XCTAssertTrue(state.updateNode(at: [0]) { $0.text = "Root Edit" })
        XCTAssertEqual(state.document.root.children?[0].text, "Root Edit")
        XCTAssertEqual(state.document.familyLayouts?[.large]?.children?[0].text, "Override Edit")

        // Reset replaces the override with a fresh copy of root while keeping the override entry.
        state.setActiveFamily(.large)
        XCTAssertTrue(state.resetOverride(for: .large))
        XCTAssertEqual(state.document.familyLayouts?[.large], state.document.root)
        XCTAssertTrue(state.hasOverride(for: .large))

        // Remove deletes the override and falls back to root.
        XCTAssertTrue(state.removeOverride(for: .large))
        XCTAssertFalse(state.hasOverride(for: .large))
        XCTAssertNil(state.document.familyLayouts)
        XCTAssertEqual(state.activeRoot, state.document.root)
        XCTAssertFalse(state.removeOverride(for: .large))
        XCTAssertFalse(state.resetOverride(for: .large))
        XCTAssertFalse(state.removeOverride(for: .medium))
    }

    func testRemovingOverridePrunesSelectionInvalidInRoot() {
        var doc = makeDocument()
        doc.familyLayouts = [.large: WidgetNode(id: "large-root", type: .text, text: "Only")]
        let state = WidgetBuilderState(document: doc)
        state.setActiveFamily(.large)
        state.setSelection([0])
        XCTAssertNil(state.selectedPath, "Path [0] is invalid in the single-node override")
        state.setSelection([])
        XCTAssertEqual(state.selectedPath, [])

        doc.familyLayouts?[.large] = WidgetNode(
            id: "large-root",
            type: .vstack,
            children: [WidgetNode(id: "large-child", type: .text, text: "Child")]
        )
        let state2 = WidgetBuilderState(document: doc)
        state2.setActiveFamily(.large)
        state2.setSelection([0])
        XCTAssertEqual(state2.selectedPath, [0])
        XCTAssertTrue(state2.removeOverride(for: .large))
        // Root still has a child at [0], so selection remains valid after falling back.
        XCTAssertEqual(state2.selectedPath, [0])
    }

    func testAddComponentDuringOverrideOnlyMutatesOverride() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)
        state.setActiveFamily(.large)
        XCTAssertTrue(state.addOverride(for: .large))
        state.setSelection([0])
        let added = WidgetNode(id: "override-added", type: .text, text: "Added")
        XCTAssertEqual(state.addComponent(added), [3])
        XCTAssertEqual(state.document.familyLayouts?[.large]?.children?.last?.id, "override-added")
        XCTAssertEqual(state.document.root.children?.count, 3)
    }

    // MARK: - Undo / Redo

    func testUndoRedoStacksAndNewEditClearsRedo() {
        let state = WidgetBuilderState(document: makeDocument())
        XCTAssertFalse(state.canUndo)
        XCTAssertFalse(state.canRedo)

        XCTAssertTrue(state.moveDown(at: [0]))
        XCTAssertTrue(state.delete(at: [0]))
        XCTAssertTrue(state.canUndo)
        XCTAssertFalse(state.canRedo)

        state.undo()
        XCTAssertEqual(state.document.root.children?.map(\.id), ["hstack-1", "text-0", "symbol-2"])
        XCTAssertTrue(state.canUndo)
        XCTAssertTrue(state.canRedo)

        state.undo()
        XCTAssertEqual(state.document, makeDocument())
        XCTAssertFalse(state.canUndo)
        XCTAssertTrue(state.canRedo)

        state.redo()
        XCTAssertEqual(state.document.root.children?.map(\.id), ["hstack-1", "text-0", "symbol-2"])
        XCTAssertTrue(state.canRedo)

        // A new mutation clears the redo stack.
        XCTAssertEqual(state.wrap(at: [0], in: .zstack), [0])
        XCTAssertFalse(state.canRedo)
        XCTAssertTrue(state.canUndo)

        state.undo()
        XCTAssertEqual(state.document.root.children?.map(\.id), ["hstack-1", "text-0", "symbol-2"])
        state.redo()
        XCTAssertEqual(state.document.root.children?[0].type, .zstack)
    }

    func testUndoRestoresSelectionAndRedoRestoresJSONText() {
        let doc = makeDocument()
        let state = WidgetBuilderState(document: doc)
        state.setSelection([1, 1])
        XCTAssertTrue(state.delete(at: [1]))
        XCTAssertEqual(state.selectedPath, [])
        XCTAssertEqual(state.document.root.children?.count, 2)

        state.undo()
        XCTAssertEqual(state.document, doc)
        XCTAssertEqual(state.selectedPath, [1, 1])
        XCTAssertEqual(state.jsonText, WidgetBuilderState.canonicalJSON(for: doc))

        state.redo()
        XCTAssertEqual(state.document.root.children?.map(\.id), ["text-0", "symbol-2"])
        XCTAssertEqual(state.selectedPath, [])
    }

    // MARK: - Document & Sample JSON Updates

    func testSetDocumentAndUpdateDocumentSyncJSONAndUndo() {
        let state = WidgetBuilderState(document: makeDocument())
        var renamed = makeDocument()
        renamed.name = "Renamed"
        XCTAssertTrue(state.setDocument(renamed))
        XCTAssertEqual(state.document.name, "Renamed")
        XCTAssertEqual(state.decodedJSONDocument(), renamed)

        XCTAssertTrue(state.updateDocument { $0.refreshMinutes = 60 })
        XCTAssertEqual(state.document.refreshMinutes, 60)
        XCTAssertEqual(state.decodedJSONDocument()?.refreshMinutes, 60)

        state.undo()
        XCTAssertEqual(state.document.refreshMinutes, 30)
        state.undo()
        XCTAssertEqual(state.document.name, "Builder Test")

        // recordUndo: false does not touch the undo stack.
        var quiet = makeDocument()
        quiet.name = "Quiet"
        XCTAssertTrue(state.setDocument(quiet, recordUndo: false))
        XCTAssertEqual(state.document.name, "Quiet")
        XCTAssertFalse(state.canUndo)
    }

    func testUpdateSampleJSONSyncsDocumentAndUndo() {
        let state = WidgetBuilderState(document: makeDocument())
        XCTAssertTrue(state.updateSampleJSON("{\"title\":\"Updated\"}"))
        XCTAssertEqual(state.document.dataSource?.sampleJSON, "{\"title\":\"Updated\"}")
        XCTAssertEqual(state.decodedJSONDocument()?.dataSource?.sampleJSON, "{\"title\":\"Updated\"}")
        XCTAssertFalse(state.updateSampleJSON("{\"title\":\"Updated\"}"))

        state.undo()
        XCTAssertEqual(state.document.dataSource?.sampleJSON, "{\"title\":\"Hi\"}")
        state.redo()
        XCTAssertEqual(state.document.dataSource?.sampleJSON, "{\"title\":\"Updated\"}")

        XCTAssertTrue(state.updateSampleJSON(nil))
        XCTAssertNil(state.document.dataSource, "Empty data source is removed")
    }

    // MARK: - Renderer Selection Support

    func testRendererAndDocumentViewAcceptSelectedPath() {
        let doc = makeDocument()
        let documentView = FichaDocumentView(document: doc, selectedPath: [1, 0])
        XCTAssertEqual(documentView.selectedPath, [1, 0])

        let nodeView = FichaNodeRenderer(
            node: doc.root,
            accentHex: doc.accentHex,
            selectedPath: [0],
            selectionTint: Color.red
        )
        XCTAssertEqual(nodeView.selectedPath, [0])
        XCTAssertEqual(nodeView.node, doc.root)
    }

    // MARK: - Adapted Family Overrides, All-Sizes Generation & Autofix

    func testAddAdaptedOverrideAndGenerateMissingFamilyLayoutsSupportUndoRedo() {
        let state = WidgetBuilderState(document: FichaPresets.minimalClock)
        XCTAssertEqual(FichaTimelinePlanner.supportedFamilies(for: state.document), [.small])

        XCTAssertTrue(state.addAdaptedOverride(for: .accessoryCircular))
        XCTAssertTrue(state.hasOverride(for: .accessoryCircular))
        XCTAssertFalse(state.addAdaptedOverride(for: .accessoryCircular), "Duplicate override should return false")
        XCTAssertFalse(state.addAdaptedOverride(for: .small), "Primary family should not be added as override")
        XCTAssertTrue(FichaLayoutAuditor().audit(state.document).isEmpty)

        XCTAssertTrue(state.generateMissingFamilyLayouts())
        XCTAssertEqual(Set(FichaTimelinePlanner.supportedFamilies(for: state.document)), Set(WidgetFamilyKind.allCases))
        XCTAssertTrue(FichaLayoutAuditor().audit(state.document).isEmpty)
        XCTAssertFalse(state.generateMissingFamilyLayouts(), "Calling again when all families exist is a no-op")

        state.undo()
        XCTAssertEqual(Set(FichaTimelinePlanner.supportedFamilies(for: state.document)), [.small, .accessoryCircular])
        state.undo()
        XCTAssertEqual(FichaTimelinePlanner.supportedFamilies(for: state.document), [.small])
        state.redo()
        XCTAssertEqual(Set(FichaTimelinePlanner.supportedFamilies(for: state.document)), [.small, .accessoryCircular])
    }

    func testApplyLayoutAutofixAndActiveFamilyFindingsByPath() {
        let brokenDoc = WidgetDocument(
            name: "Unpadded Oversized",
            family: .small,
            root: WidgetNode(
                type: .vstack,
                children: [
                    WidgetNode(
                        type: .text,
                        text: "Huge",
                        modifiers: WidgetNodeModifiers(font: .size(96), weight: .bold)
                    )
                ]
            )
        )
        let state = WidgetBuilderState(document: brokenDoc)

        let findingsBefore = state.activeFamilyFindingsByPath
        XCTAssertNotNil(findingsBefore[[]], "Root should be flagged for missing Home Screen edge padding")
        XCTAssertNotNil(findingsBefore[[0]], "Child text should be flagged for oversized font")

        let fixResult = state.applyLayoutAutofix()
        XCTAssertFalse(fixResult.appliedFixes.isEmpty)
        XCTAssertTrue(fixResult.isClean)
        XCTAssertTrue(state.activeFamilyFindingsByPath.isEmpty)
        XCTAssertTrue(state.canUndo)

        state.undo()
        XCTAssertFalse(state.activeFamilyFindingsByPath.isEmpty)
    }
}
