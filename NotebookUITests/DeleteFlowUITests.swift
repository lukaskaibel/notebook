import XCTest

/// Deleting notes on the iPhone and iPad as you would: a swipe, the context menu, the ⋯ menu of an open note, several in
/// a row, in search. The row goes at once, as in Notes, while the disk is slow (`-NotebookSlowWrites`), and nothing
/// comes back, and a shake's Undo brings it back. (⌘Z isn't here: typed by a test, it reaches only a text field.) Every
/// test starts the app on fresh sample notes in its own home folder, so nothing of yours is touched. With `TEST_RUNNER_PACE=<seconds>` the tests wait that long between steps, for a recording of the screen.
final class DeleteFlowUITests: XCTestCase {
    var app: XCUIApplication!
    /// The sample notes, when the test changes them itself, as another app would (`launch(inReach:)`).
    var library: URL?
    /// Commands for the app's debug remote, for steps a test can't take by touch, such as drawing (`remote`).
    private let commands = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("commands-\(UUID().uuidString).txt")

    override func setUp() {
        super.setUp()
        // Recorded, every step shows, also those after one that fails.
        continueAfterFailure = ProcessInfo.processInfo.environment["PACE"] != nil
    }

    override func tearDown() {
        app?.terminate()
        if let library { try? FileManager.default.removeItem(at: library) }
        try? FileManager.default.removeItem(at: commands)
        try? FileManager.default.removeItem(at: commands.appendingPathExtension("log"))
        super.tearDown()
    }

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    /// A swipe to the left and Delete: the row goes with the swipe, before the slow disk has done it.
    func testSwipeToDelete() throws {
        try XCTSkipIf(isPad, "the iPad's sidebar has no swipes")
        launch(slowWrites: 2)
        tap("Inbox")
        let row = self.row("Gift ideas")
        pause()
        row.swipeLeft()
        pause(0.5)
        tap("Delete")
        assertGone("Gift ideas", within: 0.8)
        pause(3)
        assertGone("Gift ideas", within: 0.1)
        assertShown("Errands", within: 0.1)
    }

    /// The context menu's Delete.
    func testDeleteFromTheContextMenu() throws {
        launch(slowWrites: 2)
        tap("Inbox")
        let row = self.row("Errands")
        pause()
        row.press(forDuration: 1.2)
        pause(0.5)
        tap("Delete")
        assertGone("Errands", within: 1.2)
        pause(3)
        assertGone("Errands", within: 0.1)
    }

    /// Delete in the ⋯ menu of the note you are in: back to its folder, whose list no longer has it.
    func testDeleteFromInsideTheNote() throws {
        launch(slowWrites: 2)
        tap("Inbox")
        tap("Errands")
        waitForNote()
        pause()
        // On the iPad the sidebar has a ⋯ menu too: the note's is the one on the right.
        let more = app.buttons.matching(NSPredicate(format: "label == %@", "More")).allElementsBoundByIndex.filter(isOnScreen)
        XCTAssertFalse(more.isEmpty, app.debugDescription)
        more.max { $0.frame.minX < $1.frame.minX }?.tap()
        pause(0.5)
        tap("Delete")
        if !isPad { XCTAssertTrue(app.navigationBars["Inbox"].waitForExistence(timeout: 3), app.debugDescription) }
        assertGone("Errands", within: 1.2)
        pause(3)
        assertGone("Errands", within: 0.1)
    }

    /// The note you just came back from, which Recent shows first, swiped away.
    func testDeleteTheNoteOpenedLast() throws {
        try XCTSkipIf(isPad, "the iPad's sidebar has no swipes")
        launch(slowWrites: 0)
        tap("Inbox")
        tap("Errands")
        waitForNote()
        pause()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        pause(1)
        row("Errands").swipeLeft()
        pause(0.5)
        tap("Delete")
        assertGone("Errands", within: 0.8)
        pause(1.5)
        // Back on the first screen, Recent doesn't have it either.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        pause(1)
        assertGone("Errands", within: 1)
    }

    /// Three notes swiped away one after another, as fast as you can.
    func testDeleteSeveralInARow() throws {
        try XCTSkipIf(isPad, "the iPad's sidebar has no swipes")
        launch(slowWrites: 1)
        tap("Travel")
        pause()
        for name in ["Budget", "Getting to the ryokan", "Kyoto trip"] {
            row(name).swipeLeft()
            tap("Delete")
            assertGone(name, within: 0.8)
        }
        pause(4)
        for name in ["Budget", "Getting to the ryokan", "Kyoto trip"] { assertGone(name, within: 0.1) }
        assertShown("Flight tickets.pdf", within: 0.1)
    }

    /// Search showing the note, and Delete from its context menu there: gone from the results too.
    func testDeleteWhileSearching() throws {
        launch(slowWrites: 1)
        let field = app.searchFields.firstMatch
        if !field.waitForExistence(timeout: 5) { tap("Search") }
        field.tap()
        field.typeText("Gift")
        let result = row("Gift ideas")
        pause()
        result.press(forDuration: 1.2)
        pause(0.5)
        tap("Delete")
        assertGone("Gift ideas", within: 1.2)
        pause(3)
        assertGone("Gift ideas", within: 0.1)
    }

    /// The only note in a folder: the list says it is empty.
    func testDeleteTheLastNoteInAFolder() throws {
        try XCTSkipIf(isPad, "the iPad's sidebar has no swipes")
        launch(slowWrites: 1)
        tap("Projects")
        tap("Design")
        pause()
        row("Meeting notes").swipeLeft()
        tap("Delete")
        assertGone("Meeting notes", within: 0.8)
        XCTAssertTrue(app.staticTexts["No Notes"].waitForExistence(timeout: 3), app.debugDescription)
        pause(3)
    }

    /// Opened from Recent on the first screen and deleted with its ⋯ menu: the screen goes back to the first screen, whose
    /// Recent doesn't show the note on the way, while the slow disk is still moving it.
    func testDeleteANoteOpenedFromRecent() throws {
        try XCTSkipIf(isPad, "the iPad has no first screen")
        launch(slowWrites: 2)
        tap("Inbox")
        tap("Errands")
        waitForNote()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.navigationBars["Inbox"].waitForExistence(timeout: 5), app.debugDescription)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.navigationBars["Notebook"].waitForExistence(timeout: 5), app.debugDescription)
        assertShown("Errands", within: 5)
        pause()
        tap("Errands")
        waitForNote()
        pause()
        let more = app.buttons.matching(NSPredicate(format: "label == %@", "More")).allElementsBoundByIndex.filter(isOnScreen)
        XCTAssertFalse(more.isEmpty, app.debugDescription)
        more.max { $0.frame.minX < $1.frame.minX }?.tap()
        pause(0.5)
        tap("Delete")
        XCTAssertTrue(app.navigationBars["Notebook"].waitForExistence(timeout: 3), app.debugDescription)
        // Its page, sliding away, may still say its name; the disk takes 2 s.
        assertGone("Errands", within: 1.2)
        pause(3)
        assertGone("Errands", within: 0.1)
    }

    /// Shaken right after a delete, as in Notes: Undo Move to Trash, and its Undo brings the note back.
    func testShakeToUndoADelete() throws {
        launch(slowWrites: 0)
        tap("Inbox")
        row("Errands").press(forDuration: 1.2)
        tap("Delete")
        assertGone("Errands", within: 1.2)
        pause()
        shake()
        let undo = app.alerts.buttons["Undo"]
        XCTAssertTrue(undo.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(app.alerts.staticTexts["Undo Move to Trash"].exists, app.debugDescription)
        pause()
        undo.tap()
        assertShown("Errands", within: 10)
        pause(2)
    }

    /// Where a place has no Recently Deleted, Notebook asks first: Cancel brings the row back, Delete deletes it. A shake
    /// meanwhile doesn't put an Undo alert over the question.
    func testWithoutRecentlyDeletedItAsks() throws {
        launch(slowWrites: 0, recentlyDeleted: false)
        tap("Inbox")
        row("Errands").press(forDuration: 1.2)
        tap("Delete")
        assertGone("Errands", within: 1.2)
        let cancel = app.alerts.buttons["Cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), app.debugDescription)
        pause()
        cancel.tap()
        assertShown("Errands", within: 3)
        XCTAssertTrue(app.alerts.firstMatch.waitForNonExistence(timeout: 3), app.debugDescription)
        pause()
        row("Errands").press(forDuration: 1.2)
        tap("Delete")
        let delete = app.alerts.buttons["Delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 10), app.debugDescription)
        pause()
        delete.tap()
        assertGone("Errands", within: 0.1)
        pause(2)
        assertGone("Errands", within: 0.1)

        // Shaken while it asks again, with a delete to undo: no Undo alert over the question.
        row("Shared link").press(forDuration: 1.2)
        tap("Delete")
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), app.debugDescription)
        shake()
        Thread.sleep(forTimeInterval: 2)
        XCTAssertFalse(app.alerts.buttons["Undo"].exists, app.debugDescription)
        XCTAssertEqual(app.alerts.count, 1, app.debugDescription)
        cancel.tap()
        assertShown("Shared link", within: 3)
    }

    // MARK: - Asking first

    /// A note with something in it stays where it is until you say so, and Cancel leaves it.
    func testDeletingANoteWithSomethingInItAsks() throws {
        launch(slowWrites: 0, asks: true)
        tap("Inbox")
        row("Errands").press(forDuration: 1.2)
        tap("Delete")
        let cancel = app.alerts.buttons["Cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(app.alerts.staticTexts["Delete “Errands”?"].exists, app.debugDescription)
        assertShown("Errands", within: 0.1)
        pause()
        cancel.tap()
        XCTAssertTrue(app.alerts.firstMatch.waitForNonExistence(timeout: 3), app.debugDescription)
        assertShown("Errands", within: 0.1)
        pause()
        row("Errands").press(forDuration: 1.2)
        tap("Delete")
        let delete = app.alerts.buttons["Delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 10), app.debugDescription)
        pause()
        delete.tap()
        assertGone("Errands", within: 3)
    }

    /// A swipe asks too, with the row back in its place behind the question.
    func testASwipeAsks() throws {
        try XCTSkipIf(isPad, "the iPad's sidebar has no swipes")
        launch(slowWrites: 0, asks: true)
        tap("Inbox")
        row("Gift ideas").swipeLeft()
        pause(0.5)
        tap("Delete")
        let cancel = app.alerts.buttons["Cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), app.debugDescription)
        assertShown("Gift ideas", within: 0.1)
        pause()
        cancel.tap()
        XCTAssertTrue(app.alerts.firstMatch.waitForNonExistence(timeout: 3), app.debugDescription)
        assertShown("Gift ideas", within: 1)
        assertShown("Errands", within: 0.1)
    }

    /// From the ⋯ menu of the note you are in: you stay in it until you say so.
    func testDeletingTheOpenNoteAsks() throws {
        launch(slowWrites: 0, asks: true)
        tap("Inbox")
        tap("Errands")
        waitForNote()
        func deleteFromMenu() {
            let more = app.buttons.matching(NSPredicate(format: "label == %@", "More")).allElementsBoundByIndex.filter(isOnScreen)
            more.max { $0.frame.minX < $1.frame.minX }?.tap()
            pause(0.5)
            tap("Delete")
        }
        deleteFromMenu()
        let cancel = app.alerts.buttons["Cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), app.debugDescription)
        pause()
        cancel.tap()
        XCTAssertTrue(app.alerts.firstMatch.waitForNonExistence(timeout: 3), app.debugDescription)
        waitForNote()
        deleteFromMenu()
        let delete = app.alerts.buttons["Delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 10), app.debugDescription)
        delete.tap()
        if !isPad { XCTAssertTrue(app.navigationBars["Inbox"].waitForExistence(timeout: 5), app.debugDescription) }
        assertGone("Errands", within: 3)
    }

    /// An empty note goes as it always did. The test's own folder, outside the app's home, has no Recently Deleted in the
    /// Simulator, so there it goes after "Delete immediately?", as every file does in such a place; what it never gets
    /// is the question about a note with something in it.
    func testAnEmptyNoteGoesWithoutAsking() throws {
        launch(slowWrites: 0, inReach: true, asks: true)
        XCTAssertTrue(row("Inbox").waitForExistence(timeout: 10), app.debugDescription)
        let empty = try XCTUnwrap(library).appendingPathComponent("Inbox/Nothing yet.md")
        try "  \n\n".write(to: empty, atomically: true, encoding: .utf8)
        tap("Inbox")
        assertShown("Nothing yet", within: 10)
        row("Nothing yet").press(forDuration: 1.2)
        tap("Delete")
        assertGone("Nothing yet", within: 3)
        if app.alerts.staticTexts["Delete “Nothing yet” immediately?"].waitForExistence(timeout: 5) {
            app.alerts.buttons["Delete"].tap()
        }
        XCTAssertFalse(app.alerts.staticTexts["Delete “Nothing yet”?"].exists, app.debugDescription)
        XCTAssertTrue(app.alerts.firstMatch.waitForNonExistence(timeout: 3), app.debugDescription)
        assertGone("Nothing yet", within: 0.1)
        let deadline = Date().addingTimeInterval(5)
        while FileManager.default.fileExists(atPath: empty.path), Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: empty.path), "still on disk")
    }

    /// Where there is no Recently Deleted, agreeing to it isn't the end of it: the note can't come back from there, and
    /// the second question says so, after the first has gone.
    func testWithoutRecentlyDeletedBothQuestionsShow() throws {
        launch(slowWrites: 0, recentlyDeleted: false, asks: true)
        tap("Inbox")
        row("Errands").press(forDuration: 1.2)
        tap("Delete")
        let first = app.alerts.staticTexts["Delete “Errands”?"]
        XCTAssertTrue(first.waitForExistence(timeout: 10), app.debugDescription)
        app.alerts.buttons["Delete"].tap()
        let second = app.alerts.staticTexts["Delete “Errands” immediately?"]
        XCTAssertTrue(second.waitForExistence(timeout: 10), app.debugDescription)
        pause()
        app.alerts.buttons["Delete"].tap()
        assertGone("Errands", within: 3)
    }

    // MARK: - Undo of what Notebook made

    /// Undo of a copy, where a place has no Recently Deleted: as it was made, it is deleted without a question. Changed
    /// since, here by another app, Undo asks first, as Delete does there, and Cancel keeps it as it is.
    func testWithoutRecentlyDeletedUndoAsksAboutACopyChangedSince() throws {
        launch(slowWrites: 0, recentlyDeleted: false, inReach: true)
        let copy = try XCTUnwrap(library).appendingPathComponent("Inbox/Errands copy.md")
        tap("Inbox")
        duplicate("Errands")
        undoByShaking("Undo Duplicate")
        assertGone("Errands copy", within: 3)
        XCTAssertFalse(app.alerts.buttons["Cancel"].waitForExistence(timeout: 2), "asked about a copy as it was made: \(app.debugDescription)")
        XCTAssertFalse(FileManager.default.fileExists(atPath: copy.path))

        duplicate("Errands")
        try (String(contentsOf: copy, encoding: .utf8) + "- [ ] Stamps\n").write(to: copy, atomically: true, encoding: .utf8)
        undoByShaking("Undo Duplicate")
        let cancel = app.alerts.buttons["Cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(app.alerts.staticTexts["Delete “Errands copy” immediately?"].exists, app.debugDescription)
        pause()
        cancel.tap()
        assertShown("Errands copy", within: 3)
        XCTAssertTrue(try String(contentsOf: copy, encoding: .utf8).contains("Stamps"), "not as it was")
    }

    /// Undo of a new handwritten note written in and left a moment ago, while what was written is still being saved
    /// (here for 3 s): it waits for the save, and as the note isn't as it was made any more, it asks first.
    func testWithoutRecentlyDeletedUndoAsksAboutAHandwrittenNoteStillBeingSaved() throws {
        launch(slowWrites: 0, recentlyDeleted: false, inReach: true, slowDrawingSaves: 3)
        let untitled = try XCTUnwrap(library).appendingPathComponent("Inbox/Untitled.pdf")
        remote("newhandwritten lined")
        remote("wait 3")
        let made = try XCTUnwrap(size(of: untitled), "no new handwritten note")
        // A picture on its page, as from the photo library, and another note at once: the save starts as it is left.
        remote("pdfpicture")
        remote("open Inbox/Errands.md")
        remote("wait 0.5")
        remote("menuundo")
        let cancel = app.alerts.buttons["Cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 15), "deleted without asking: \(app.debugDescription)")
        XCTAssertTrue(app.alerts.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Delete “Untitled")).firstMatch.exists, app.debugDescription)
        cancel.tap()
        XCTAssertGreaterThan(size(of: untitled) ?? 0, made + 1000, "the picture isn't in it")
    }

    private func size(of url: URL) -> Int? {
        (try? FileManager.default.attributesOfItem(atPath: url.path))?[.size] as? Int
    }

    private func duplicate(_ name: String) {
        row(name).press(forDuration: 1.2)
        tap("Duplicate")
        assertShown("\(name) copy", within: 5)
    }

    /// Shakes, and takes Undo in the alert that says what it takes back.
    private func undoByShaking(_ title: String, file: StaticString = #filePath, line: UInt = #line) {
        pause()
        shake()
        let undo = app.alerts.buttons["Undo"]
        XCTAssertTrue(undo.waitForExistence(timeout: 10), app.debugDescription, file: file, line: line)
        XCTAssertTrue(app.alerts.staticTexts[title].exists, app.debugDescription, file: file, line: line)
        pause(0.5)
        undo.tap()
    }

    // MARK: -

    /// `inReach`: the sample notes in a folder of the test's own, where it can change them as another app would; else
    /// in the app's home.
    /// `asks`: as Settings have it unless you turn it off, Delete asks about a note with something in it. Off for the
    /// tests of what deleting does, which don't want to answer every time.
    private func launch(slowWrites: Double, recentlyDeleted: Bool = true, inReach: Bool = false, slowDrawingSaves: Double = 0, asks: Bool = false) {
        app = XCUIApplication()
        // A `~` is the app's home in the Simulator, which has no sandbox to keep the app out of the test's folders.
        var path = "~/Documents/UITests-\(UUID().uuidString)"
        if inReach {
            let library = FileManager.default.temporaryDirectory.appendingPathComponent("UITests-\(UUID().uuidString)", isDirectory: true)
            self.library = library
            path = library.path
        }
        app.launchArguments = ["-NotebookLibrary", path, "-NotebookLibraryName", "Library",
                               "-NotebookDemo", "YES", "-NotebookTips", "hide", "-NotebookSlowWrites", "\(slowWrites)",
                               "-NotebookNoRecentlyDeleted", recentlyDeleted ? "NO" : "YES",
                               "-asksBeforeDeletingNotes", asks ? "YES" : "NO",
                               "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        if slowDrawingSaves > 0 {
            FileManager.default.createFile(atPath: commands.path, contents: nil)
            app.launchArguments += ["-NotebookSlowDrawingSaves", "\(slowDrawingSaves)", "-debugCommandFile", commands.path]
        }
        app.launch()
        if isPad { XCUIDevice.shared.orientation = .landscapeLeft }
        pause()
    }

    /// Runs a debug remote command in the app, once it has done the ones before.
    private func remote(_ command: String, file: StaticString = #filePath, line: UInt = #line) {
        let log = commands.appendingPathExtension("log")
        let handle = try? FileHandle(forWritingTo: commands)
        handle?.seekToEndOfFile()
        handle?.write(Data((command + "\n").utf8))
        try? handle?.close()
        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline {
            if ((try? String(contentsOf: log, encoding: .utf8)) ?? "").contains("> \(command)\n") {
                // A wait is done once the next command runs.
                if command.hasPrefix("wait "), let seconds = Double(command.dropFirst(5)) { Thread.sleep(forTimeInterval: seconds) }
                return
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        XCTFail("no answer to \(command)", file: file, line: line)
    }

    /// Shakes the device, as the Simulator's Device › Shake does.
    private func shake() {
        typealias Post = @convention(c) (UnsafePointer<CChar>) -> UInt32
        guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "notify_post") else { return XCTFail("no notify_post") }
        _ = unsafeBitCast(symbol, to: Post.self)("com.apple.UIKit.SimulatorShake")
    }

    /// Waits between steps when the screen is being recorded.
    private func pause(_ seconds: Double = 1) {
        guard let pace = ProcessInfo.processInfo.environment["PACE"].flatMap(Double.init), pace > 0 else { return }
        Thread.sleep(forTimeInterval: seconds * pace)
    }

    /// A file's row in a list, by its name.
    private func row(_ name: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label == %@", name)).firstMatch
    }

    private func waitForNote() {
        XCTAssertTrue(app.textViews["Note"].firstMatch.waitForExistence(timeout: 10), app.debugDescription)
    }

    /// The row is gone from every list on screen within `seconds`. A list keeps the text of a row it took away for a
    /// while, out of sight: only one on screen counts.
    private func assertGone(_ name: String, within seconds: Double, file: StaticString = #filePath, line: UInt = #line) {
        let rows = named(name)
        let end = Date().addingTimeInterval(seconds)
        func shown() -> Bool { rows.allElementsBoundByIndex.contains(where: isOnScreen) }
        while shown(), Date() < end { Thread.sleep(forTimeInterval: 0.05) }
        XCTAssertFalse(shown(), "“\(name)” still there after \(seconds) s", file: file, line: line)
    }

    /// Whether a row's text is where you can see it: a row a list took away has none, or one of no size.
    private func isOnScreen(_ element: XCUIElement) -> Bool {
        guard element.exists else { return false }
        let frame = element.frame
        return frame.width >= 1 && frame.height >= 1 && app.windows.firstMatch.frame.contains(CGPoint(x: frame.midX, y: frame.midY))
    }

    /// The row is in a list on screen within `seconds`.
    private func assertShown(_ name: String, within seconds: Double, file: StaticString = #filePath, line: UInt = #line) {
        let rows = named(name)
        let end = Date().addingTimeInterval(seconds)
        func shown() -> Bool { rows.allElementsBoundByIndex.contains(where: isOnScreen) }
        while !shown(), Date() < end { Thread.sleep(forTimeInterval: 0.05) }
        XCTAssertTrue(shown(), "“\(name)” not there after \(seconds) s", file: file, line: line)
    }

    /// A row, a button or anything else, by its name.
    /// A row's name, or a card of Recent on the first screen, which is a button by the note's name.
    private func named(_ name: String) -> XCUIElementQuery {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@ AND (elementType == %d OR elementType == %d)", name,
                                                             XCUIElement.ElementType.staticText.rawValue, XCUIElement.ElementType.button.rawValue))
    }

    private func tap(_ label: String, file: StaticString = #filePath, line: UInt = #line) {
        let element = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
        XCTAssertTrue(element.waitForExistence(timeout: 10), app.debugDescription, file: file, line: line)
        element.tap()
    }
}
