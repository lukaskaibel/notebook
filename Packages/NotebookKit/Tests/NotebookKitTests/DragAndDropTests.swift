import AppKit
import UniformTypeIdentifiers
import XCTest
@testable import NotebookKit

/// Pictures dragged with the mouse on the Mac: what a drag carries, and what a drop in the note, in another note or
/// from another app does. The drag itself needs the real pointer, so drops go through the text view's own
/// `NSDraggingDestination` methods with what AppKit would hand them.
@MainActor
final class DragAndDropTests: XCTestCase {
    private let picture = "![](.assets/torii.png)"
    private let note = "First line\n\n![](.assets/torii.png)\n\nSecond line\n\nThird line"

    // MARK: - Dragging

    func testADraggedPictureCarriesItsFileMarkdownAndFragment() throws {
        let h = EditorHarness(note)
        let image = h.range(of: picture)
        let rect = try XCTUnwrap(h.editor.layoutManager.blockObjectRect(at: image.location, origin: h.textView.textContainerOrigin))
        let item = h.editor.draggingItem(for: image, at: NSPoint(x: rect.midX, y: rect.midY))
        let pasteboard = Self.pasteboard(with: [try XCTUnwrap(item.item as? NSPasteboardWriting)])
        let files = pasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL]
        XCTAssertEqual(files?.map(\.lastPathComponent), ["torii.png"], "the Finder and other apps get the file")
        XCTAssertEqual(pasteboard.string(forType: .string), picture)
        let fragment = try XCTUnwrap(pasteboard.data(forType: EditorController.fragmentType))
        let contents = try XCTUnwrap(try JSONSerialization.jsonObject(with: fragment) as? [String: String])
        XCTAssertEqual(contents["markdown"], picture)
        XCTAssertEqual(contents["object"], "1")
        // A wide picture is dragged smaller, still under the pointer where it was picked up.
        XCTAssertLessThanOrEqual(max(item.draggingFrame.width, item.draggingFrame.height), 320.5)
        XCTAssertTrue(item.draggingFrame.contains(NSPoint(x: rect.midX, y: rect.midY)))
        XCTAssertEqual(item.draggingFrame.width / item.draggingFrame.height, rect.width / rect.height, accuracy: 0.01)
        XCTAssertNotNil(item.imageComponents?.first?.contents, "it is dragged as it looks")
    }

    func testAClickOnAPictureSelectsItWithoutADrag() throws {
        let h = EditorHarness(note)
        let image = h.range(of: picture)
        let rect = try XCTUnwrap(h.editor.layoutManager.blockObjectRect(at: image.location, origin: h.textView.textContainerOrigin))
        h.click(at: NSPoint(x: rect.midX, y: rect.midY))
        XCTAssertEqual(h.selection, image)
        XCTAssertNil(h.editor.objectDrag)
        XCTAssertEqual(h.text, note)
    }

    func testPressingInTextSelectedAroundAPictureLeavesTheSelectionToTheTextView() throws {
        let h = EditorHarness(note)
        let image = h.range(of: picture)
        let all = NSRange(location: 0, length: h.range(of: "Second line").upperBound)
        h.select(all)
        let rect = try XCTUnwrap(h.editor.layoutManager.blockObjectRect(at: image.location, origin: h.textView.textContainerOrigin))
        let down = try XCTUnwrap(NSEvent.mouseEvent(with: .leftMouseDown, location: h.textView.convert(NSPoint(x: rect.midX, y: rect.midY), to: nil),
                                                    modifierFlags: [], timestamp: 0, windowNumber: h.window.windowNumber, context: nil,
                                                    eventNumber: 0, clickCount: 1, pressure: 1))
        XCTAssertFalse(h.editor.handleMouseDown(down), "AppKit drags selected text, pictures and all")
        XCTAssertEqual(h.selection, all)
    }

    func testDraggedTextBringsItsPicturesToAnotherNote() throws {
        let h = EditorHarness(note)
        h.select(NSRange(location: 0, length: h.range(of: "Second line").upperBound))
        XCTAssertTrue(h.textView.writablePasteboardTypes.contains(EditorController.fragmentType))
        let pasteboard = Self.pasteboard(with: [])
        pasteboard.declareTypes([EditorController.fragmentType], owner: nil)
        XCTAssertTrue(h.textView.writeSelection(to: pasteboard, type: EditorController.fragmentType))
        let contents = try XCTUnwrap(try JSONSerialization.jsonObject(with: XCTUnwrap(pasteboard.data(forType: EditorController.fragmentType))) as? [String: String])
        XCTAssertEqual(contents["folder"], h.folder.path)
        XCTAssertNil(contents["object"], "text goes in where it is dropped, not on lines of its own")
    }

    // MARK: - Dropping in its note

    func testAPictureDroppedOnALineGoesBeforeIt() {
        let h = EditorHarness(note)
        let drop = ownDrop(h, at: h.range(of: "Third line").location)
        XCTAssertEqual(h.textView.draggingUpdated(drop), .move)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        h.settle(0)
        XCTAssertEqual(h.text, "First line\n\nSecond line\n\n![](.assets/torii.png)\n\nThird line")
        XCTAssertEqual(h.selection, h.range(of: picture), "it stays selected where it went")
        h.textView.undoManager?.undo()
        XCTAssertEqual(h.text, note, "one undo puts it back")
    }

    func testAPictureDroppedAtTheEndOfALineGoesAfterIt() {
        let h = EditorHarness(note)
        let drop = ownDrop(h, at: h.range(of: "First line").upperBound)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        XCTAssertEqual(h.text, note, "after the first line is where it already is")
        XCTAssertFalse(h.textView.undoManager?.canUndo ?? false, "nothing changed")
        XCTAssertTrue(h.textView.performDragOperation(ownDrop(h, at: h.range(of: "Second line").upperBound)))
        XCTAssertEqual(h.text, "First line\n\nSecond line\n\n![](.assets/torii.png)\n\nThird line")
    }

    func testAPictureDroppedBelowTheTextGoesToTheEnd() {
        let h = EditorHarness(note)
        let below = NSPoint(x: h.textView.textContainerOrigin.x + 20, y: h.textView.bounds.maxY - 10)
        let drop = ownDrop(h, at: below)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        XCTAssertEqual(h.text, "First line\n\nSecond line\n\nThird line\n\n![](.assets/torii.png)\n")
    }

    func testOptionDraggingAPictureCopiesIt() {
        let h = EditorHarness(note)
        let drop = ownDrop(h, at: h.range(of: "Third line").location, mask: .copy)
        XCTAssertEqual(h.textView.draggingUpdated(drop), .copy)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        XCTAssertEqual(h.text, "First line\n\n![](.assets/torii.png)\n\nSecond line\n\n![](.assets/torii.png)\n\nThird line",
                       "the copy goes where moving it would have taken it")
        XCTAssertEqual(h.selection, (h.text as NSString).range(of: picture, options: .backwards))
        h.textView.undoManager?.undo()
        XCTAssertEqual(h.text, note)
    }

    func testADragFromANoteSinceClosedIsNoMove() {
        let h = EditorHarness(note)
        let drop = ownDrop(h, at: h.range(of: "Third line").location)
        h.editor.load(text: note, folder: h.folder, title: "Kyoto trip", meta: "")
        h.settle()
        XCTAssertEqual(h.textView.draggingUpdated(drop), .copy, "it comes from a note that isn't open any more")
    }

    // MARK: - Drop caret

    func testADraggedPictureShowsWhereItGoes() throws {
        let h = EditorHarness(note)
        let caret = h.textView.dropCaret
        XCTAssertTrue(caret.isHidden, "no caret before anything is dragged")
        // Over the middle of a line it goes before the line: the caret is at its start, not under the pointer.
        let third = h.range(of: "Third line")
        let over = ownDrop(h, at: third.location + 5)
        XCTAssertEqual(h.textView.draggingEntered(over), .move)
        XCTAssertEqual(h.editor.dropCaretIndex(for: over), third.location)
        XCTAssertFalse(caret.isHidden)
        XCTAssertEqual(caret.frame, try ownCaret(h, at: third.location), "it looks as the caret does there")
        XCTAssertTrue(h.textView.subviews.last === caret, "above anything else in the text")
        // At the end of a line's text it goes after the line.
        let second = h.range(of: "Second line")
        XCTAssertEqual(h.textView.draggingUpdated(ownDrop(h, at: second.upperBound)), .move)
        XCTAssertEqual(caret.frame, try ownCaret(h, at: second.upperBound))
        XCTAssertEqual(h.textView.draggingUpdated(ownDrop(h, at: (h.text as NSString).length)), .move)
        XCTAssertEqual(caret.frame, try ownCaret(h, at: (h.text as NSString).length), "after the last line")
        // Dropped, it goes where the caret was, and the caret goes.
        let drop = ownDrop(h, at: third.location + 5)
        XCTAssertEqual(h.textView.draggingUpdated(drop), .move)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        h.textView.concludeDragOperation(drop)
        XCTAssertTrue(caret.isHidden)
        XCTAssertTrue(h.text.hasSuffix("Second line\n\n![](.assets/torii.png)\n\nThird line"), h.text)
    }

    func testTheDropCaretGoesWhenTheDragLeavesTheNote() {
        let h = EditorHarness(note)
        _ = h.textView.draggingEntered(ownDrop(h, at: h.range(of: "Third line").location))
        XCTAssertFalse(h.textView.dropCaret.isHidden)
        h.textView.draggingExited(nil)
        XCTAssertTrue(h.textView.dropCaret.isHidden)
        _ = h.textView.draggingEntered(ownDrop(h, at: h.range(of: "Third line").location))
        h.textView.draggingEnded(ownDrop(h, at: .zero))
        XCTAssertTrue(h.textView.dropCaret.isHidden, "nor does it stay when the drag ends elsewhere")
    }

    func testOverAnotherPictureTheCaretIsBesideItAsTallAsIt() throws {
        let h = EditorHarness("First line\n\n\(picture)\n\nSecond line\n\n\(picture)\n\nLast line")
        let other = (h.text as NSString).range(of: picture, options: .backwards)
        let box = try XCTUnwrap(h.editor.layoutManager.blockObjectRect(at: other.location, origin: h.textView.textContainerOrigin))
        _ = h.textView.draggingEntered(ownDrop(h, at: NSPoint(x: box.minX + 10, y: box.midY)))
        XCTAssertEqual(h.editor.dropCaretIndex(for: ownDrop(h, at: NSPoint(x: box.minX + 10, y: box.midY))), other.location)
        let before = h.textView.dropCaret.frame
        XCTAssertEqual(before.height, box.height)
        XCTAssertEqual(before.minY, box.minY)
        XCTAssertLessThan(before.maxX, box.minX, "before it, on its left")
        let right = ownDrop(h, at: NSPoint(x: box.maxX + 20, y: box.midY))
        _ = h.textView.draggingUpdated(right)
        let after = h.textView.dropCaret.frame
        XCTAssertEqual(after.height, box.height)
        XCTAssertGreaterThan(after.minX, box.maxX, "after it, on its right")
        XCTAssertTrue(h.textView.performDragOperation(right))
        XCTAssertEqual(h.text, "First line\n\nSecond line\n\n\(picture)\n\n\(picture)\n\nLast line")
        XCTAssertEqual(h.selection, (h.text as NSString).range(of: picture, options: .backwards), "the dragged one is the second")
    }

    func testAPictureDroppedNextToATableGoesBeforeOrAfterAllOfIt() throws {
        let table = "| Day | Area |\n| --- | --- |\n| 1 | Fushimi |\n| 2 | Nara |"
        let h = EditorHarness("\(picture)\n\nFirst line\n\n\(table)\n\nLast line")
        let start = h.range(of: "| Day").location
        let box = try XCTUnwrap(h.editor.layoutManager.blockObjectRect(at: start, origin: h.textView.textContainerOrigin))
        let after = ownDrop(h, at: NSPoint(x: box.maxX + 30, y: box.maxY - 5))
        XCTAssertEqual(h.textView.draggingUpdated(after), .move)
        XCTAssertGreaterThan(h.textView.dropCaret.frame.minX, box.maxX, "the caret is after the table")
        XCTAssertTrue(h.textView.performDragOperation(after))
        XCTAssertEqual(h.text, "First line\n\n\(table)\n\n\(picture)\n\nLast line")
    }

    func testAPictureDroppedInACodeBlockGoesBeforeOrAfterAllOfIt() {
        let code = "```swift\nlet a = 1\nlet b = 2\nlet c = 3\n```"
        let note = "\(picture)\n\nFirst line\n\n\(code)\n\nLast line"
        let h = EditorHarness(note)
        let early = ownDrop(h, at: h.range(of: "let a").location + 3)
        XCTAssertEqual(h.editor.dropCaretIndex(for: early), h.range(of: "```swift").location, "in its first half, before it")
        let late = ownDrop(h, at: h.range(of: "let c").location + 3)
        XCTAssertEqual(h.editor.dropCaretIndex(for: late), h.range(of: code).upperBound, "in its second half, after it")
        XCTAssertEqual(h.textView.draggingUpdated(late), .move)
        XCTAssertTrue(h.textView.performDragOperation(late))
        XCTAssertEqual(h.text, "First line\n\n\(code)\n\n\(picture)\n\nLast line")
    }

    func testAPictureDroppedOnThePropertiesGoesUnderThem() {
        let properties = "---\ntags: travel\n---"
        let h = EditorHarness("\(properties)\nFirst line\n\n\(picture)")
        let drop = ownDrop(h, at: 0)
        XCTAssertEqual(h.editor.dropCaretIndex(for: drop), (properties as NSString).length, "properties stay at the top")
        XCTAssertTrue(h.textView.performDragOperation(drop))
        XCTAssertTrue(h.text.hasPrefix("\(properties)\n\n\(picture)\n\nFirst line"), h.text)
    }

    func testTextFromAnotherAppShowsTheCaretWhereThePointerIs() throws {
        let h = EditorHarness(note)
        let index = h.range(of: "Third line").location + 5
        let drop = FakeDrop(pasteboard: Self.pasteboard(with: ["words" as NSString]), source: nil,
                            location: h.textView.convert(point(h, at: index), to: nil), window: h.window, mask: .copy)
        XCTAssertEqual(h.textView.draggingEntered(drop), .copy)
        XCTAssertEqual(h.editor.dropCaretIndex(for: drop), index, "text goes in where it is dropped")
        XCTAssertEqual(h.textView.dropCaret.frame, try ownCaret(h, at: index))
        XCTAssertLessThan(h.textView.dropCaret.frame.height, 24, "as tall as the text, not the line")
    }

    func testTextDraggedWithinTheNoteKeepsAppKitsCaret() {
        let h = EditorHarness(note)
        h.select(h.range(of: "First"))
        let drop = FakeDrop(pasteboard: Self.pasteboard(with: ["First" as NSString]), source: h.textView,
                            location: h.textView.convert(point(h, at: h.range(of: "Third line").location + 5), to: nil), window: h.window)
        XCTAssertNil(h.editor.dropOperation(for: drop), "AppKit moves it")
        _ = h.textView.draggingEntered(drop)
        XCTAssertTrue(h.textView.dropCaret.isHidden, "and shows where with its own caret")
    }

    func testANoteThatCantBeEditedShowsNoDropCaret() {
        let h = EditorHarness(note)
        h.textView.isEditable = false
        _ = h.textView.draggingEntered(ownDrop(h, at: h.range(of: "Third line").location))
        XCTAssertTrue(h.textView.dropCaret.isHidden)
    }

    func testTheDropCaretOnAnEmptyLine() throws {
        let h = EditorHarness(note)
        let blank = h.range(of: "Second line").location - 1
        XCTAssertEqual(h.editor.dropCaretIndex(for: ownDrop(h, at: blank)), blank)
        _ = h.textView.draggingEntered(ownDrop(h, at: blank))
        XCTAssertEqual(h.textView.dropCaret.frame, try ownCaret(h, at: blank))
    }

    // MARK: - Text dropped next to a table or picture

    private static let table = "| Day | Area |\n| --- | --- |\n| 1 | Fushimi |\n| 2 | Nara |"
    private static let tableNote = "First line\n\n\(table)\n\nLast line"

    func testTextFromAnotherAppDroppedNextToATableGoesAfterIt() throws {
        let h = EditorHarness(Self.tableNote)
        XCTAssertTrue(h.textView.performDragOperation(textDrop(h, "words", at: try besideTable(h))))
        XCTAssertEqual(h.text, "First line\n\n\(Self.table)\n\nwords\n\nLast line")
        h.textView.undoManager?.undo()
        XCTAssertEqual(h.text, Self.tableNote, "one undo takes it back")
    }

    func testTextOfTheNoteDroppedNextToATableMovesAfterIt() throws {
        let h = EditorHarness(Self.tableNote)
        h.select(h.range(of: "First "))
        let drop = textDrop(h, "First ", at: try besideTable(h), source: h.textView)
        _ = h.textView.draggingEntered(drop)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        XCTAssertEqual(h.text, "line\n\n\(Self.table)\n\nFirst \n\nLast line")
        h.textView.undoManager?.undo()
        XCTAssertEqual(h.text, Self.tableNote, "one undo puts it back")
    }

    func testTextMovedNextToATableStaysOnceTheDragEnds() throws {
        let h = EditorHarness(Self.tableNote)
        h.select(h.range(of: "First "))
        let drop = textDrop(h, "First ", at: try besideTable(h), source: h.textView)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        let moved = h.text
        h.textView.draggingSession(NSDraggingSession(), endedAt: .zero, operation: .move)
        XCTAssertEqual(h.text, moved, "AppKit has nothing left to take out")
    }

    func testOptionDraggingTextNextToATableCopiesIt() throws {
        let h = EditorHarness(Self.tableNote)
        h.select(h.range(of: "First"))
        XCTAssertTrue(h.textView.performDragOperation(textDrop(h, "First", at: try besideTable(h), source: h.textView, mask: .copy)))
        XCTAssertEqual(h.text, "First line\n\n\(Self.table)\n\nFirst\n\nLast line")
    }

    func testTextDroppedAtTheStartOfATableGoesBeforeIt() throws {
        let h = EditorHarness(Self.tableNote)
        let box = try XCTUnwrap(h.editor.layoutManager.blockObjectRect(at: h.range(of: "| Day").location, origin: h.textView.textContainerOrigin))
        let start = NSPoint(x: box.minX - 3, y: box.minY + 5)
        let drop = textDrop(h, "words", at: start)
        XCTAssertEqual(h.editor.dropCaretIndex(for: drop), h.range(of: "| Day").location)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        XCTAssertEqual(h.text, "First line\n\nwords\n\n\(Self.table)\n\nLast line")
    }

    func testTextDroppedNextToATableAtTheEndOfTheNoteGoesAfterIt() throws {
        let h = EditorHarness("First line\n\n\(Self.table)")
        XCTAssertTrue(h.textView.performDragOperation(textDrop(h, "two\nlines\n", at: try besideTable(h))))
        XCTAssertEqual(h.text, "First line\n\n\(Self.table)\n\ntwo\nlines\n")
    }

    func testTextDroppedNextToAPictureGoesAfterIt() throws {
        let h = EditorHarness(note)
        let box = try XCTUnwrap(h.editor.layoutManager.blockObjectRect(at: h.range(of: picture).location, origin: h.textView.textContainerOrigin))
        XCTAssertTrue(h.textView.performDragOperation(textDrop(h, "words", at: NSPoint(x: box.maxX - 2, y: box.midY))))
        XCTAssertEqual(h.text, "First line\n\n\(picture)\n\nwords\n\nSecond line\n\nThird line")
    }

    func testTextFromAnotherNoteDroppedNextToATableGoesAfterIt() throws {
        let h = EditorHarness(Self.tableNote)
        let item = NSPasteboardItem()
        item.setData(try JSONSerialization.data(withJSONObject: ["markdown": "**words**", "folder": h.folder.path]), forType: EditorController.fragmentType)
        let drop = FakeDrop(pasteboard: Self.pasteboard(with: [item]), source: nil, location: h.textView.convert(try besideTable(h), to: nil),
                            window: h.window, mask: .copy)
        XCTAssertTrue(h.textView.performDragOperation(drop))
        XCTAssertEqual(h.text, "First line\n\n\(Self.table)\n\n**words**\n\nLast line")
    }

    /// Where the pointer is right of the table.
    private func besideTable(_ h: EditorHarness) throws -> NSPoint {
        let box = try XCTUnwrap(h.editor.layoutManager.blockObjectRect(at: h.range(of: "| Day").location, origin: h.textView.textContainerOrigin))
        return NSPoint(x: box.maxX + 30, y: box.maxY - 5)
    }

    private func textDrop(_ h: EditorHarness, _ text: String, at point: NSPoint, source: Any? = nil, mask: NSDragOperation? = nil) -> FakeDrop {
        FakeDrop(pasteboard: Self.pasteboard(with: [text as NSString]), source: source, location: h.textView.convert(point, to: nil),
                 window: h.window, mask: mask ?? (source == nil ? .copy : [.move, .copy, .generic]))
    }

    // MARK: - Dropping in another note

    func testAPictureDroppedInAnotherNoteIsCopiedOnALineOfItsOwn() throws {
        let source = EditorHarness(note)
        let image = source.range(of: picture)
        let item = source.editor.draggingItem(for: image, at: .zero)
        let target = EditorHarness("Into here: and more")
        try FileManager.default.removeItem(at: target.folder.appendingPathComponent(".assets/torii.png"))
        let drop = FakeDrop(pasteboard: Self.pasteboard(with: [try XCTUnwrap(item.item as? NSPasteboardWriting)]),
                            source: ObjectDrag(editor: source.editor, range: image, markdown: picture, note: source.editor.loadCount),
                            location: target.textView.convert(target.point(of: 11, fraction: 0), to: nil), window: target.window)
        XCTAssertEqual(target.textView.draggingUpdated(drop), .copy)
        XCTAssertTrue(target.textView.performDragOperation(drop))
        XCTAssertEqual(target.text, "Into here: \n![](.assets/torii.png)\nand more")
        XCTAssertTrue(FileManager.default.fileExists(atPath: target.folder.appendingPathComponent(".assets/torii.png").path), "the picture came along")
        XCTAssertEqual(source.text, note, "the note it came from keeps it")
    }

    func testAPictureCopiedAndPastedInTheMiddleOfALineGetsItsOwnLine() {
        let h = EditorHarness(note)
        h.select(h.range(of: picture))
        h.textView.copy(nil)
        h.caret(h.range(of: "Third").upperBound)
        h.textView.paste(nil)
        XCTAssertTrue(h.text.hasSuffix("Third\n![](.assets/torii.png)\n line"), h.text)
    }

    // MARK: - Dropping from other apps

    func testANoteTakesDropsAsSoonAsItIsInAWindow() {
        let h = EditorHarness("Text")
        let types = Set(h.textView.registeredDraggedTypes)
        for type in [NSPasteboard.PasteboardType("NSFilenamesPboardType"), NSPasteboard.PasteboardType("NSStringPboardType")] {
            XCTAssertTrue(types.contains(type), "\(type.rawValue) in \(types.map(\.rawValue))")
        }
    }

    func testFilesFromTheFinderAreTakenAsBefore() throws {
        let h = EditorHarness("Text")
        let outside = FileManager.default.temporaryDirectory.appendingPathComponent("Notebook drop \(UUID().uuidString).pdf")
        try Data("%PDF-1.4".utf8).write(to: outside)
        let drop = FakeDrop(pasteboard: Self.pasteboard(with: [outside as NSURL]), source: nil,
                            location: h.textView.convert(h.point(of: 3, fraction: 1), to: nil), window: h.window, mask: [.copy, .generic, .link])
        XCTAssertNotEqual(h.textView.draggingUpdated(drop), [])
        XCTAssertTrue(h.textView.performDragOperation(drop))
        XCTAssertTrue(h.text.contains("![\(outside.lastPathComponent)](.assets/"), h.text)
    }

    // AppKit hands out the files only during a real drop, so taking them is left to trying it in the app.
    func testAFileDroppedAtTheStartOfAHeadingOrListItemGoesBeforeIt() throws {
        let outside = FileManager.default.temporaryDirectory.appendingPathComponent("Packing list \(UUID().uuidString.prefix(6)).pdf")
        try Data("%PDF-1.4".utf8).write(to: outside)
        let card = "![\(outside.lastPathComponent)](\(EditorController.markdownPath(outside.lastPathComponent)))"
        for (line, word) in [("## Packing", "Packing"), ("- [ ] Rain jacket", "Rain")] {
            let h = EditorHarness("Five days in October.\n\(line)\nMore")
            let start = h.range(of: word).location
            let drop = FakeDrop(pasteboard: Self.pasteboard(with: [outside as NSURL]), source: nil,
                                location: h.textView.convert(h.point(of: start, fraction: 0), to: nil), window: h.window, mask: [.copy, .generic])
            XCTAssertTrue(h.textView.performDragOperation(drop))
            XCTAssertEqual(h.text, "Five days in October.\n\(card)\n\(line)\nMore", "not between the marks and the text")
        }
    }

    func testAPictureAtTheEndOfBoldTextGoesAfterTheLine() {
        let h = EditorHarness("Check-in is **from 3 pm**\nDinner at 7")
        h.caret(h.range(of: "pm").upperBound)
        h.editor.insertOnOwnLines(picture, at: h.selection)
        XCTAssertEqual(h.text, "Check-in is **from 3 pm**\n\(picture)\nDinner at 7")
    }

    func testPhotosPromisedByAnotherAppAreAccepted() throws {
        let h = EditorHarness("Text")
        let promiser = Promiser()
        let pasteboard = Self.pasteboard(with: [NSFilePromiseProvider(fileType: UTType.jpeg.identifier, delegate: promiser)])
        XCTAssertEqual(h.editor.promisedFiles(on: pasteboard).count, 1)
        XCTAssertTrue(NSFilePromiseReceiver.readableDraggedTypes.allSatisfy { h.textView.registeredDraggedTypes.contains(NSPasteboard.PasteboardType($0)) })
        let drop = FakeDrop(pasteboard: pasteboard, source: nil, location: h.textView.convert(h.point(of: 3, fraction: 1), to: nil), window: h.window, mask: .copy)
        XCTAssertEqual(h.textView.draggingUpdated(drop), .copy)
    }

    func testALinkFromSafariStaysText() {
        let h = EditorHarness("Text")
        let promiser = Promiser()
        let provider = NSFilePromiseProvider(fileType: "com.apple.web-internet-location", delegate: promiser)
        let link = NSPasteboardItem()
        link.setString("https://example.com", forType: .string)
        let pasteboard = Self.pasteboard(with: [provider, link])
        XCTAssertTrue(h.editor.promisedFiles(on: pasteboard).isEmpty, "a link isn't a file to keep")
    }

    // MARK: - Helpers

    /// The picture of the note dragged to a place in the text view.
    private func ownDrop(_ h: EditorHarness, at point: NSPoint, mask: NSDragOperation = [.move, .copy]) -> FakeDrop {
        let image = h.range(of: picture)
        let item = h.editor.draggingItem(for: image, at: .zero)
        let drag = ObjectDrag(editor: h.editor, range: image, markdown: picture, note: h.editor.loadCount)
        h.editor.objectDrag = drag
        return FakeDrop(pasteboard: Self.pasteboard(with: [item.item as! NSPasteboardWriting]), source: drag,
                        location: h.textView.convert(point, to: nil), window: h.window, mask: mask)
    }

    private func ownDrop(_ h: EditorHarness, at index: Int, mask: NSDragOperation = [.move, .copy]) -> FakeDrop {
        ownDrop(h, at: point(h, at: index), mask: mask)
    }

    /// Where the pointer is for a drop at a character: on the left of the first on a line, else on the right of the
    /// one before.
    private func point(_ h: EditorHarness, at index: Int) -> NSPoint {
        let text = h.text as NSString
        if index < text.length, index == 0 || text.character(at: index - 1) == 10 { return h.point(of: index, fraction: 0) }
        return h.point(of: index - 1, fraction: 1)
    }

    /// The note's own caret at a character, as the text view draws it there.
    private func ownCaret(_ h: EditorHarness, at index: Int) throws -> NSRect {
        let selection = h.selection
        defer { h.select(selection) }
        h.caret(index)
        var proposed = h.textView.firstRect(forCharacterRange: NSRange(location: index, length: 0), actualRange: nil)
        proposed = h.textView.convert(h.window.convertFromScreen(proposed), from: nil)
        let caret = h.editor.caretRect(proposed: NSRect(x: proposed.minX, y: proposed.minY, width: 1, height: proposed.height))
        return NSRect(x: caret.minX, y: caret.minY, width: 2, height: caret.height)
    }

    static func pasteboard(with items: [NSPasteboardWriting]) -> NSPasteboard {
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("notebook-drag-\(UUID().uuidString)"))
        pasteboard.clearContents()
        if !items.isEmpty { pasteboard.writeObjects(items) }
        return pasteboard
    }
}

/// What AppKit tells a view a drag over it is.
private final class FakeDrop: NSObject, NSDraggingInfo {
    let draggingPasteboard: NSPasteboard
    let draggingSource: Any?
    let draggingLocation: NSPoint
    let draggingDestinationWindow: NSWindow?
    let draggingSourceOperationMask: NSDragOperation
    var draggingFormation: NSDraggingFormation = .default
    var animatesToDestination = false
    var numberOfValidItemsForDrop = 1

    init(pasteboard: NSPasteboard, source: Any?, location: NSPoint, window: NSWindow, mask: NSDragOperation = [.move, .copy]) {
        draggingPasteboard = pasteboard
        draggingSource = source
        draggingLocation = location
        draggingDestinationWindow = window
        draggingSourceOperationMask = mask
    }

    var draggedImageLocation: NSPoint { draggingLocation }
    var draggedImage: NSImage? { nil }
    var draggingSequenceNumber: Int { 1 }
    var springLoadingHighlight: NSSpringLoadingHighlight { .none }
    func slideDraggedImage(to screenPoint: NSPoint) {}
    func resetSpringLoading() {}
    func enumerateDraggingItems(options enumOpts: NSDraggingItemEnumerationOptions = [], for view: NSView?, classes classArray: [AnyClass],
                                searchOptions: [NSPasteboard.ReadingOptionKey: Any] = [:], using block: (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {}
}

/// An app that writes its file only once it is dropped, as Photos does.
private final class Promiser: NSObject, NSFilePromiseProviderDelegate {
    func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, fileNameForType fileType: String) -> String { "IMG_0001.jpg" }

    func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, writePromiseTo url: URL, completionHandler: @escaping ((any Error)?) -> Void) {
        completionHandler(CocoaError(.fileWriteUnknown))
    }
}
