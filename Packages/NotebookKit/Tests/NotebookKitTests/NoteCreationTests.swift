import XCTest
import PDFKit
@testable import NotebookKit

final class NoteCreationTests: XCTestCase {
    private var base: URL!

    override func setUpWithError() throws {
        base = FileManager.default.temporaryDirectory.appendingPathComponent("notebook-creation-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: base)
    }

    func testCreatesMissingFolderAndPreservesExistingNote() throws {
        let folder = base.appendingPathComponent("New/Inbox", isDirectory: true)
        let first = try FileOperations.createNoteResult(in: folder, title: "Plan", text: "First").get()
        let second = try FileOperations.createNoteResult(in: folder, title: "Plan", text: "Second").get()

        XCTAssertTrue(first.madeFolder)
        XCTAssertFalse(second.madeFolder)
        XCTAssertNotEqual(first.url, second.url)
        XCTAssertEqual(first.url.deletingLastPathComponent().standardizedFileURL, folder.standardizedFileURL)
        XCTAssertEqual(try String(contentsOf: first.url, encoding: .utf8), "First")
        XCTAssertEqual(try String(contentsOf: second.url, encoding: .utf8), "Second")
        XCTAssertEqual(Set(try FileManager.default.contentsOfDirectory(atPath: folder.path)),
                       Set([first.url.lastPathComponent, second.url.lastPathComponent]), "no staged file remains in the note library")
    }

    func testAFileAtTheFolderPathIsReportedWithoutChangingIt() throws {
        let folder = base.appendingPathComponent("Inbox")
        let original = Data("Keep this file".utf8)
        try original.write(to: folder)

        let result = FileOperations.createNoteResult(in: folder, title: "Plan")
        guard case .failure(let error) = result else { return XCTFail("a file was treated as a writable folder") }
        XCTAssertEqual((error as NSError).domain, NSCocoaErrorDomain)
        XCTAssertEqual((error as NSError).code, CocoaError.fileWriteFileExists.rawValue)
        XCTAssertEqual(try Data(contentsOf: folder), original)

        let handwritten = FileOperations.createHandwrittenNoteResult(in: folder, paper: .blank, size: PaperSize.a4.size)
        guard case .failure = handwritten else { return XCTFail("a handwritten note hid the folder error") }
        XCTAssertEqual(try Data(contentsOf: folder), original)
    }

    func testReadOnlyFolderReportsTheWriteFailureWithoutCreatingElsewhere() throws {
        let folder = base.appendingPathComponent("Read Only", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: folder.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: folder.path) }

        let result = FileOperations.createNoteResult(in: folder, title: "Plan", text: "Must not disappear")
        guard case .failure(let error) = result else { return XCTFail("the read-only folder accepted a write") }
        XCTAssertEqual((error as NSError).domain, NSCocoaErrorDomain)
        XCTAssertEqual((error as NSError).code, CocoaError.fileWriteNoPermission.rawValue)
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: folder.path).isEmpty)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: base.path), ["Read Only"])
    }

    func testConcurrentCreationKeepsEveryNote() async throws {
        let folder = base.appendingPathComponent("Inbox", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let notes = try await withThrowingTaskGroup(of: (URL, String).self) { group in
            for index in 0..<12 {
                group.addTask {
                    let text = "Unique content \(index)"
                    return (try FileOperations.createNoteResult(in: folder, title: "Plan", text: text).get().url, text)
                }
            }
            var notes: [(URL, String)] = []
            for try await note in group { notes.append(note) }
            return notes
        }

        XCTAssertEqual(Set(notes.map { $0.0 }).count, 12)
        for (url, text) in notes { XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), text) }
    }

    func testHandwrittenNoteUsesTheSameSafeCreationPath() throws {
        let folder = base.appendingPathComponent("New/Notes", isDirectory: true)
        let made = try FileOperations.createHandwrittenNoteResult(in: folder, paper: .lined, size: PaperSize.a4.size).get()
        XCTAssertTrue(made.madeFolder)
        let document = try XCTUnwrap(PDFDocument(url: made.url))
        XCTAssertEqual(document.pageCount, 1)
    }

    /// New notes made outside a folder go to Notes where the Inbox would be the one iOS keeps in Notebook's own folder
    /// for files other apps send it; any other Inbox, and the files in that one, stay as they are.
    func testOnlyTheInboxIOSKeepsIsReplacedByNotes() throws {
        let documents = base.appendingPathComponent("App/Documents", isDirectory: true)
        let inbox = documents.appendingPathComponent("Inbox", isDirectory: true)
        let imported = inbox.appendingPathComponent("Imported.md")
        try FileManager.default.createDirectory(at: inbox, withIntermediateDirectories: true)
        try "Imported content".write(to: imported, atomically: true, encoding: .utf8)
        let notes = documents.appendingPathComponent("Notes", isDirectory: true)

        XCTAssertEqual(Location.inbox(inbox, documents: documents), notes)
        XCTAssertEqual(Location.inbox(URL(fileURLWithPath: "/private" + inbox.path), documents: documents), notes)
        let cloudInbox = base.appendingPathComponent("iCloud Drive/Inbox", isDirectory: true)
        XCTAssertEqual(Location.inbox(cloudInbox, documents: documents), cloudInbox)
        let nested = documents.appendingPathComponent("Project/Inbox", isDirectory: true)
        XCTAssertEqual(Location.inbox(nested, documents: documents), nested)
        XCTAssertEqual(try String(contentsOf: imported, encoding: .utf8), "Imported content")
    }

    /// A folder made for a note that then can't be written goes again, rather than staying behind empty.
    func testAFolderMadeForANoteThatFailsIsTakenBack() throws {
        let folder = base.appendingPathComponent("New/Inbox", isDirectory: true)
        // A title kept to 200 characters, but of four bytes each: a longer name than the file system takes.
        let result = FileOperations.createNoteResult(in: folder, title: String(repeating: "🗒", count: 200))
        guard case .failure = result else { return XCTFail("a name longer than the file system takes was written") }
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
    }
}
