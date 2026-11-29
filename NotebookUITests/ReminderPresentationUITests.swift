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
        app.buttons["Cancel"].tap()
        XCTAssertTrue(reminder.waitForExistence(timeout: 10), "The outline remains open after cancelling its reminder.")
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
        XCTAssertTrue(app.textFields.firstMatch.isHittable, app.debugDescription)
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
        let attachment = XCTAttachment(screenshot: app.screenshot())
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
