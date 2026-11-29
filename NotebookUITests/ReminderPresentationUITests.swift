import XCTest

/// The inspector's reminder must fit its window on either edge. The same row also lives in an outline sheet
/// on the phone; opening its reminder must preserve both levels of presentation.
final class ReminderPresentationUITests: XCTestCase {
    private var app: XCUIApplication!
    private let commands = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("reminder-presentation-\(UUID().uuidString).txt")

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    override func tearDown() {
        app?.terminate()
        try? FileManager.default.removeItem(at: commands)
        try? FileManager.default.removeItem(at: commands.appendingPathExtension("log"))
        super.tearDown()
    }

    func testEnglishInspectorReminderFitsLandscapeAndPortrait() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad)
        try inspector()
    }

    func testReminderCanOpenFromAnOutlineSheet() {
        launch()
        remote("showoutline")
        let reminder = app.buttons["outline-reminder"]
        XCTAssertTrue(reminder.waitForExistence(timeout: 10), app.debugDescription)
        reminder.tap()
        verifyForm()
        capture("nested-outline-reminder")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(reminder.waitForExistence(timeout: 10), "The outline remains open after cancelling its reminder.")
        XCTAssertTrue(reminder.isHittable)

        // Demo reminders stay in this run's store and need no notification permission.
        reminder.tap()
        let timeField = app.textFields.matching(NSPredicate(format: "placeholderValue == %@", "Type a time, such as Friday evening")).firstMatch
        XCTAssertTrue(timeField.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(timeField.isHittable)
        timeField.tap()
        timeField.typeText("tomorrow at 9")
        let save = app.buttons["Remind Me"].firstMatch
        XCTAssertTrue(save.isEnabled && save.isHittable, app.debugDescription)
        save.tap()
        XCTAssertTrue(reminder.waitForExistence(timeout: 10))
        XCTAssertTrue(reminder.isHittable, "Saving returns to the outline.")
        let stored = remote("reminders")
        let saved = stored.split(separator: "\n").first { $0.contains("Kyoto trip.md ->") }
        XCTAssertNotNil(saved, stored)
        XCTAssertTrue(saved?.lowercased().contains("tomorrow") == true, stored)

        reminder.tap()
        let change = app.buttons["Change"].firstMatch
        XCTAssertTrue(change.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(change.isHittable, "Reopening edits the saved reminder.")
        capture("nested-outline-saved-reminder")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(reminder.isHittable)
    }

    private func inspector() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        launch()
        remote("outline")
        let reminder = app.buttons["outline-reminder"]
        XCTAssertTrue(reminder.waitForExistence(timeout: 10), app.debugDescription)
        reminder.tap()
        verifyForm()
        capture("landscape-reminder")
        app.buttons["Cancel"].tap()
        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(reminder.waitForExistence(timeout: 10), app.debugDescription)
        reminder.tap()
        verifyForm()
        capture("portrait-reminder")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(reminder.exists)
    }

    private func verifyForm() {
        let cancel = app.buttons["Cancel"]
        let save = app.buttons["Remind Me"].firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(save.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(cancel.isHittable)
        XCTAssertTrue(save.isHittable)
        let bounds = app.windows.firstMatch.frame.insetBy(dx: -1, dy: -1)
        XCTAssertTrue(bounds.contains(cancel.frame), "Cancel extends outside the window: \(cancel.frame), \(bounds)")
        XCTAssertTrue(bounds.contains(save.frame), "Confirm extends outside the window: \(save.frame), \(bounds)")
        // The editor's title field remains in the accessibility tree behind the reminder sheet.
        let timeField = app.textFields.matching(NSPredicate(format: "placeholderValue == %@", "Type a time, such as Friday evening")).firstMatch
        XCTAssertTrue(timeField.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(timeField.isHittable, app.debugDescription)
        XCTAssertTrue(bounds.contains(timeField.frame), "Time field extends outside the window: \(timeField.frame), \(bounds)")
    }

    private func launch() {
        FileManager.default.createFile(atPath: commands.path, contents: nil)
        app = XCUIApplication()
        app.launchArguments = ["-NotebookLibrary", "~/Documents/ReminderPresentation-\(UUID().uuidString)",
                               "-NotebookLibraryName", "Library", "-NotebookDemo", "YES", "-NotebookTips", "hide", "-showsOutline", "NO",
                               "-AppleLanguages", "(en)", "-AppleLocale", "en_US",
                               "-debugCommandFile", commands.path]
        app.launch()
        remote("open Travel/Kyoto trip.md")
        remote("wait 1")
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @discardableResult
    private func remote(_ command: String, file: StaticString = #filePath, line: UInt = #line) -> String {
        let log = commands.appendingPathExtension("log")
        let before = (try? String(contentsOf: log, encoding: .utf8)) ?? ""
        let handle = try? FileHandle(forWritingTo: commands)
        handle?.seekToEndOfFile()
        handle?.write(Data((command + "\nwait 0.3\n").utf8))
        try? handle?.close()
        let deadline = Date().addingTimeInterval(45)
        while Date() < deadline {
            let now = (try? String(contentsOf: log, encoding: .utf8)) ?? ""
            let added = String(now.dropFirst(before.count))
            if let start = added.range(of: "> \(command)\n"),
               let end = added.range(of: "> wait 0.3", range: start.upperBound..<added.endIndex) {
                return String(added[start.upperBound..<end.lowerBound]).trimmingCharacters(in: .newlines)
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        XCTFail("No debug response to \(command)", file: file, line: line)
        return ""
    }
}
