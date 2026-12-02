#if os(macOS)
import AppKit
#else
import UIKit
#endif
import Synchronization

/// Creating, renaming, moving and deleting files, coordinated so iCloud and other apps see each change whole. All of it
/// runs off the main thread (`Workspace.changeFiles`): in iCloud Drive a coordinated write can wait for iCloud.
enum FileOperations {
    #if DEBUG
    /// How many changes to files were made on the main thread, for tests to see that nothing they do makes any there.
    static let mainThreadWrites = Mutex(0)
    #endif

    /// A slow iCloud, for trying out that nothing waits for a change to files: in Debug builds, with
    /// `-NotebookSlowWrites <seconds>`, each one, and each save of a note, waits that long first. One on the main thread
    /// isn't slowed down but logged, to find any that shouldn't be there.
    static func debugWait(_ what: String, _ url: URL) {
        #if DEBUG
        if Thread.isMainThread {
            mainThreadWrites.withLock { $0 += 1 }
            NSLog("Notebook: %@ %@ on the main thread", what, url.path)
        } else {
            let delay = UserDefaults.standard.double(forKey: "NotebookSlowWrites")
            if delay > 0 { Thread.sleep(forTimeInterval: delay) }
        }
        #endif
    }

    /// A name that isn't taken in the folder: "Untitled", "Untitled 2", …
    static func uniqueURL(in folder: URL, name: String, extension ext: String?) -> URL {
        func make(_ base: String) -> URL {
            ext.map { folder.appendingPathComponent(base).appendingPathExtension($0) } ?? folder.appendingPathComponent(base, isDirectory: true)
        }
        var candidate = make(name)
        var counter = 2
        while exists(candidate) {
            candidate = make("\(name) \(counter)")
            counter += 1
        }
        return candidate
    }

    /// A name in `.assets` that no file there has, nor a drawing's strokes: "Photo.jpg", "Photo 2.jpg", …
    static func uniqueAssetURL(named name: String, in assets: URL) -> URL {
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        var candidate = assets.appendingPathComponent(name)
        var counter = 2
        while FileManager.default.fileExists(atPath: candidate.path) || FileManager.default.fileExists(atPath: DrawingFile.strokesURL(for: candidate).path) {
            candidate = assets.appendingPathComponent(ext.isEmpty ? "\(base) \(counter)" : "\(base) \(counter).\(ext)")
            counter += 1
        }
        return candidate
    }

    /// A path in `.assets` for Markdown: spaces and brackets encoded so the link holds together everywhere.
    static func markdownPath(_ name: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return ".assets/" + (name.addingPercentEncoding(withAllowedCharacters: allowed) ?? name)
    }

    /// Copies a file into a folder's `.assets`, under a name not taken there, in a coordinated write. Where it went,
    /// or nil when it couldn't be copied; then a `.assets` made for it goes again.
    static func storeAsset(copying url: URL, in folder: URL) -> URL? {
        let assets = folder.appendingPathComponent(".assets", isDirectory: true)
        let madeAssets = !FileManager.default.fileExists(atPath: assets.path)
        try? FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
        let destination = uniqueAssetURL(named: url.lastPathComponent, in: assets)
        var copied = false
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], writingItemAt: destination, options: .forReplacing, error: nil) { from, to in
            copied = (try? FileManager.default.copyItem(at: from, to: to)) != nil
        }
        if !copied, madeAssets { removeEmptyFolder(assets) }
        return copied ? destination : nil
    }

    /// Markdown copied from a note in `source` points at that folder's `.assets`: `store` copies each file it points at
    /// and gives the copy's Markdown path, which it then points at instead. Files gone since stay as they were.
    static func copyingAssets(in markdown: String, from source: URL, store: (URL) -> String?) -> String {
        // Markdown's `](.assets/…)` and AsciiDoc's `image::.assets/…[`.
        guard let expression = try? NSRegularExpression(pattern: "(?:\\]\\(|image::?)(\\.assets/[^)\\s\\[]+)(?:\\)|\\[)") else { return markdown }
        var result = markdown
        let matches = expression.matches(in: markdown, range: NSRange(location: 0, length: (markdown as NSString).length)).reversed()
        for match in matches {
            let path = (markdown as NSString).substring(with: match.range(at: 1))
            let decoded = path.removingPercentEncoding ?? path
            let file = source.appendingPathComponent(decoded)
            guard FileManager.default.fileExists(atPath: file.path), let stored = store(file) else { continue }
            result = (result as NSString).replacingCharacters(in: match.range(at: 1), with: stored)
        }
        return result
    }

    /// Takes back copies made a moment ago that nothing uses, in coordinated deletes, and the `.assets` folder they
    /// were the first files in. Only for files Notebook itself just put there: anything else goes to the Trash.
    static func removeStoredAssets(_ urls: [URL]) {
        for url in urls {
            NSFileCoordinator().coordinate(writingItemAt: url, options: .forDeleting, error: nil) { url in
                try? FileManager.default.removeItem(at: url)
            }
        }
        for assets in Set(urls.map { $0.deletingLastPathComponent() }) { removeEmptyFolder(assets) }
    }

    /// Deletes a folder Notebook just made, in a coordinated delete, only if it is still empty: whether it is and
    /// deleting it are one step (`rmdir`), so a file another app or device puts in meanwhile keeps it, and itself.
    static func removeEmptyFolder(_ folder: URL) {
        NSFileCoordinator().coordinate(writingItemAt: folder, options: .forDeleting, error: nil) { folder in
            _ = rmdir(folder.path)
        }
    }

    /// A file there, also one iCloud hasn't brought down to this iPhone or iPad yet, which shows as ".name.icloud".
    static func exists(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path)
            || FileManager.default.fileExists(atPath: url.deletingLastPathComponent().appendingPathComponent("." + url.lastPathComponent + ".icloud").path)
    }

    /// A file name from a title: the characters files can't have become dashes.
    static func fileName(from title: String) -> String {
        var name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        for character in ["/", ":", "\\"] { name = name.replacingOccurrences(of: character, with: "-") }
        while name.hasPrefix(".") { name.removeFirst() }
        return String(name.prefix(200))
    }

    /// A new note, and whether its folder had to be made for it (the Inbox, the first time). Markdown unless `syntax`
    /// says AsciiDoc.
    static func createNote(in folder: URL, title: String = "Untitled", text: String = "", syntax: NoteSyntax = .markdown) -> (url: URL, madeFolder: Bool)? {
        try? createNoteResult(in: folder, title: title, text: text, syntax: syntax).get()
    }

    /// The same, or why it couldn't be made, for the alert that says so: no permission, a full disk, a file where the
    /// folder should be.
    static func createNoteResult(in folder: URL, title: String = "Untitled", text: String = "", syntax: NoteSyntax = .markdown) -> Result<(url: URL, madeFolder: Bool), Error> {
        debugWait("made a note in", folder)
        return Result {
            let made = try createFile(Data(text.utf8), in: folder, title: title, extension: syntax.pathExtension)
            NoteHistory.shared.made(made.url)
            return made
        }
    }

    /// What a new note in a folder is written in: AsciiDoc where most of the notes already there are, so a folder of
    /// `.adoc` documentation gets another; Markdown otherwise. Off the main thread: it reads the folder.
    static func syntaxForNewNote(in folder: URL) -> NoteSyntax {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        var asciidoc = 0
        var markdown = 0
        for name in names {
            switch NoteSyntax(pathExtension: (name as NSString).pathExtension) {
            case .asciidoc: asciidoc += 1
            case .markdown: markdown += 1
            case nil: break
            }
        }
        return asciidoc > markdown ? .asciidoc : .markdown
    }

    /// A new handwritten note: a PDF of one page of paper, and whether its folder had to be made for it.
    static func createHandwrittenNote(in folder: URL, title: String = "Untitled", paper: PaperStyle, size: CGSize) -> (url: URL, madeFolder: Bool)? {
        try? createHandwrittenNoteResult(in: folder, title: title, paper: paper, size: size).get()
    }

    /// The same, or why it couldn't be made.
    static func createHandwrittenNoteResult(in folder: URL, title: String = "Untitled", paper: PaperStyle, size: CGSize) -> Result<(url: URL, madeFolder: Bool), Error> {
        debugWait("made a handwritten note in", folder)
        return Result {
            guard let data = NotebookPaper.document(paper, size: size) else { throw CocoaError(.fileWriteUnknown) }
            return try createFile(data, in: folder, title: title, extension: "pdf")
        }
    }

    /// A new note under a name no other file has, even with another made in the folder at the same moment: the name is
    /// taken by creating the file, and when that finds one there, the next ("Groceries (Anna’s iPhone) 2"). Nil when it
    /// couldn't be written, as when the folder is gone.
    static func createNoteWithoutOverwriting(in folder: URL, title: String, text: String, syntax: NoteSyntax = .markdown) -> URL? {
        debugWait("made a note in", folder)
        guard let url = try? writeNewFile(Data(text.utf8), in: folder, title: title, extension: syntax.pathExtension) else { return nil }
        NoteHistory.shared.made(url)
        return url
    }

    /// A new file in a folder, made first when it isn't there (the Inbox, the first time), and whether it was. A folder
    /// made for a file that then couldn't be written goes again.
    private static func createFile(_ data: Data, in folder: URL, title: String, extension ext: String) throws -> (url: URL, madeFolder: Bool) {
        let madeFolder = try makeFolderIfMissing(folder)
        do {
            return (try writeNewFile(data, in: folder, title: title, extension: ext), madeFolder)
        } catch {
            if madeFolder { removeEmptyFolder(folder) }
            throw error
        }
    }

    /// Makes a folder for new notes that isn't there, in a coordinated write on the folder itself, so a file provider
    /// sees it come. One that is there is left alone and not coordinated on: a write on a folder would have every note
    /// open in it save first, on the main thread. A file in its place is an error, not a folder to write in.
    private static func makeFolderIfMissing(_ folder: URL) throws -> Bool {
        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDirectory) {
            guard isDirectory.boolValue else { throw CocoaError(.fileWriteFileExists, userInfo: [NSURLErrorKey: folder]) }
            return false
        }
        var made: Result<Void, Error> = .failure(CocoaError(.fileWriteUnknown, userInfo: [NSURLErrorKey: folder]))
        var coordinationError: NSError?
        NSFileCoordinator().coordinate(writingItemAt: folder, options: [], error: &coordinationError) { folder in
            made = Result { try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true) }
        }
        if let coordinationError { throw coordinationError }
        try made.get()
        return true
    }

    /// Writes a new file under a name no other file has: the name is taken by creating the file (`withoutOverwriting`),
    /// and when that finds one there, made meanwhile by another note or brought by iCloud, the next. Written with no
    /// options: `.forReplacing` would tell everything that shows the file that it is being deleted. Gives the address the
    /// coordinator gave, which differs when the folder was moved meanwhile.
    private static func writeNewFile(_ data: Data, in folder: URL, title: String, extension ext: String) throws -> URL {
        let name = fileName(from: title).isEmpty ? "Untitled" : fileName(from: title)
        for _ in 0..<1000 {
            let proposed = uniqueURL(in: folder, name: name, extension: ext)
            var written: Result<URL, Error> = .failure(CocoaError(.fileWriteUnknown, userInfo: [NSURLErrorKey: proposed]))
            var coordinationError: NSError?
            NSFileCoordinator().coordinate(writingItemAt: proposed, options: [], error: &coordinationError) { url in
                written = Result {
                    try data.write(to: url, options: .withoutOverwriting)
                    return url
                }
            }
            if let coordinationError { throw coordinationError }
            do {
                return try written.get()
            } catch CocoaError.fileWriteFileExists {
                continue
            }
        }
        throw CocoaError(.fileWriteFileExists, userInfo: [NSURLErrorKey: folder])
    }

    @discardableResult
    static func createFolder(in parent: URL, name: String = "New Folder") -> URL? {
        debugWait("made a folder in", parent)
        let url = uniqueURL(in: parent, name: name, extension: nil)
        var created = false
        NSFileCoordinator().coordinate(writingItemAt: url, options: [], error: nil) { url in
            created = (try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)) != nil
        }
        return created ? url : nil
    }

    /// Moves a file or folder, coordinated. Returns where it ended up. The open note (`presenter`), when it is the file
    /// or in the folder, isn't told: Notebook follows it itself, while it waits to save.
    @discardableResult
    static func move(_ url: URL, to destination: URL, presenter: NoteDocument? = nil) -> URL? {
        guard url.standardizedFileURL != destination.standardizedFileURL else { return url }
        debugWait("moved", url)
        var moved = false
        var error: NSError?
        let coordinator = NSFileCoordinator(filePresenter: presenter)
        coordinator.coordinate(writingItemAt: url, options: .forMoving, writingItemAt: destination, options: .forReplacing, error: &error) { from, to in
            coordinator.item(at: from, willMoveTo: to)
            do {
                try FileManager.default.moveItem(at: from, to: to)
                coordinator.item(at: from, didMoveTo: to)
                moved = true
            } catch {
                moved = false
            }
        }
        return moved ? destination : nil
    }

    /// Where renaming a file or folder takes it: the new name with the file's extension. Nil when the name is empty.
    static func destination(renaming url: URL, to name: String, isDirectory: Bool) -> URL? {
        let clean = fileName(from: name)
        guard !clean.isEmpty else { return nil }
        var destination = url.deletingLastPathComponent().appendingPathComponent(clean, isDirectory: isDirectory)
        if !isDirectory, !url.pathExtension.isEmpty { destination = destination.appendingPathExtension(url.pathExtension) }
        return destination
    }

    /// Renames, keeping the extension of a file. Returns the new address, or nil when the name is taken or invalid.
    static func rename(_ url: URL, to name: String, presenter: NoteDocument? = nil) -> URL? {
        let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey])
        // A package (a Pages document) is a folder that keeps its extension like a file.
        let isDirectory = values?.isDirectory == true && values?.isPackage != true
        guard let destination = destination(renaming: url, to: name, isDirectory: isDirectory) else { return nil }
        return rename(url, to: destination, presenter: presenter)
    }

    /// Renames to a file name as it is, extension and all: Undo giving a file back the name it had.
    static func rename(_ url: URL, toFileName fileName: String, presenter: NoteDocument? = nil) -> URL? {
        rename(url, to: url.deletingLastPathComponent().appendingPathComponent(fileName), presenter: presenter)
    }

    private static func rename(_ url: URL, to destination: URL, presenter: NoteDocument?) -> URL? {
        guard destination.path != url.path else { return url }
        // Only the case changed: the file system calls that the same name.
        if destination.path.lowercased() != url.path.lowercased(), FileManager.default.fileExists(atPath: destination.path) { return nil }
        return move(url, to: destination, presenter: presenter)
    }

    static func trash(_ url: URL) -> Bool {
        moveToTrash(url).done
    }

    /// Moves to the Trash, and says where it went there, for Undo to put it back from.
    static func moveToTrash(_ url: URL) -> (done: Bool, place: URL?) {
        debugWait("trashed", url)
        var result: (done: Bool, place: URL?) = (false, nil)
        #if os(iOS)
        #if DEBUG
        // `-NotebookNoRecentlyDeleted YES`, or `notrash on` in the debug remote: as a place without one.
        if UserDefaults.standard.bool(forKey: "NotebookNoRecentlyDeleted") { return result }
        #endif
        // On iPhone and iPad the move to Recently Deleted is coordinated by the system, on a thread of its own: inside a
        // coordinated write of ours it would wait for that write to end, which waits for it, for good.
        for attempt in 1...2 {
            var place: NSURL?
            do {
                try FileManager.default.trashItem(at: url, resultingItemURL: &place)
                result = (true, place as URL?)
                break
            } catch let error as CocoaError where error.code == .featureUnsupported && attempt == 1 {
                // Right after Notebook is installed or updated, the system may not have the Recently Deleted of its own
                // folder ready yet, and says there is none: once more, a moment later.
                Thread.sleep(forTimeInterval: 0.3)
            } catch {
                break
            }
        }
        #else
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forDeleting, error: nil) { url in
            var place: NSURL?
            if (try? FileManager.default.trashItem(at: url, resultingItemURL: &place)) != nil { result = (true, place as URL?) }
        }
        #endif
        return result
    }

    #if os(iOS)
    /// Where files deleted for good wait out of sight, for Undo to bring them back while Notebook is open. Emptied at
    /// the next launch (`emptyDeleted`).
    static let deletedFolder = FileManager.default.temporaryDirectory.appendingPathComponent("Deleted", isDirectory: true)

    /// Deletes for good: for places without a Recently Deleted, after asking. On this device's own storage the file
    /// only moves out of its folder into `deletedFolder`, which says where, for Undo; anywhere else it goes at once.
    static func delete(_ url: URL) -> (done: Bool, place: URL?) {
        debugWait("deleted", url)
        let volume = (try? url.resourceValues(forKeys: [.volumeIdentifierKey]))?.volumeIdentifier as? NSObject
        let ours = (try? FileManager.default.temporaryDirectory.resourceValues(forKeys: [.volumeIdentifierKey]))?.volumeIdentifier as? NSObject
        if let volume, let ours, volume.isEqual(ours) {
            let place = deletedFolder.appendingPathComponent(UUID().uuidString, isDirectory: true).appendingPathComponent(url.lastPathComponent)
            try? FileManager.default.createDirectory(at: place.deletingLastPathComponent(), withIntermediateDirectories: true)
            if let moved = move(url, to: place) { return (true, moved) }
        }
        var deleted = false
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forDeleting, error: nil) { url in
            deleted = (try? FileManager.default.removeItem(at: url)) != nil
        }
        return (deleted, nil)
    }

    /// What was deleted for good last time Notebook was open goes now.
    static func emptyDeleted() {
        try? FileManager.default.removeItem(at: deletedFolder)
    }
    #endif

    static func duplicate(_ url: URL) -> URL? {
        debugWait("duplicated", url)
        let base = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension.isEmpty ? nil : url.pathExtension
        let destination = uniqueURL(in: url.deletingLastPathComponent(), name: "\(base) copy", extension: ext)
        var copied = false
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], writingItemAt: destination, options: .forReplacing, error: nil) { from, to in
            copied = (try? FileManager.default.copyItem(at: from, to: to)) != nil
        }
        guard copied else { return nil }
        NoteHistory.shared.made(destination)
        return destination
    }

    // MARK: - Links

    /// Changes the links in a note's file after files were renamed or moved (`LinkUpdate`): `change` gives the new
    /// text from what the file says, or nil. The text written and the links changed, or nil when nothing was written.
    static func rewriteLinks(in url: URL, _ change: (String) -> (text: String, edits: [LinkEdit])?) -> (text: String, edits: [LinkEdit])? {
        debugWait("rewrote the links in", url)
        var edits: [LinkEdit] = []
        let text = rewrite(url) { text in
            guard let changed = change(text) else { return nil }
            edits = changed.edits
            return changed.text
        }
        return text.map { ($0, edits) }
    }

    /// Changes a note's file: `change` gives the new text from what it says, or nil. Read and written in one go, so
    /// nothing written there meanwhile is lost. The text written, or nil.
    @discardableResult
    static func rewrite(_ url: URL, _ change: (String) -> String?) -> String? {
        var written: String?
        var error: NSError?
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forMerging, error: &error) { url in
            guard let data = try? Data(contentsOf: url), let text = NoteDocument.decode(data), let changed = change(text) else { return }
            if write(Data(changed.utf8), to: url) { written = changed }
        }
        return written
    }

    /// Writes a note's new text, in a coordinated write. A file that is there already keeps what the Finder and other
    /// apps keep on it, its tags, "Where from", other extended attributes and the date it was made, which
    /// `Data.write(.atomic)` alone would drop with the old file. Still whole or not at all: the text is written next to
    /// it first and then put in its place.
    static func write(_ data: Data, to url: URL) -> Bool {
        (try? replace(url, with: data)) != nil
    }

    /// `write`, throwing why it couldn't: a full disk, a folder that can't be written to.
    static func replace(_ url: URL, with data: Data) throws {
        let manager = FileManager.default
        if manager.fileExists(atPath: url.path),
           let folder = try? manager.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: url, create: true) {
            defer { try? manager.removeItem(at: folder) }
            let new = folder.appendingPathComponent(url.lastPathComponent)
            if (try? data.write(to: new)) != nil, (try? manager.replaceItemAt(url, withItemAt: new)) != nil { return }
        }
        // A new file, or one where the text can't be put in place: written as before, as saving matters more.
        try data.write(to: url, options: .atomic)
    }

    /// Whether a note has nothing in it but spaces and empty lines, as it is on the disk now: read without asking the
    /// notes open on it to save first, which they have, and which would need the main thread.
    static func isEmptyNote(_ url: URL) -> Bool {
        var text: String?
        NSFileCoordinator().coordinate(readingItemAt: url, options: .withoutChanges, error: nil) { url in
            text = (try? Data(contentsOf: url)).flatMap(NoteDocument.decode)
        }
        return text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true
    }

    /// Deletes a note that has nothing in it but spaces and empty lines, as it is on the disk now. Whether it did.
    static func removeEmptyNote(_ url: URL) -> Bool {
        var removed = false
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forDeleting, error: nil) { url in
            guard let text = (try? Data(contentsOf: url)).flatMap(NoteDocument.decode),
                  text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            removed = (try? FileManager.default.removeItem(at: url)) != nil
        }
        return removed
    }

    /// Reads a note, bringing it down from iCloud first, in a coordinated read `coordinator.cancel()` calls off.
    static func read(_ url: URL, coordinator: NSFileCoordinator) -> String? {
        var error: NSError?
        var text: String?
        coordinator.coordinate(readingItemAt: url, options: [], error: &error) { url in
            text = (try? Data(contentsOf: url)).flatMap(NoteDocument.decode)
        }
        return error == nil ? text : nil
    }

    /// A note moved to another folder takes the pictures and files it uses along into that folder's `.assets`, from
    /// the one of the folder it was in. One whose name another file has there already comes under a name of its own,
    /// which the note then says. Returns their names, for those no note left there uses to go to the Trash
    /// (`cleanUpAssets`), and whether the note's text changed. One that came under another name stays where it was:
    /// whatever the note says after an Undo, it finds its own picture there. So Undo, taking a note back (not
    /// `renaming`), leaves a picture of the name there as it is. Reading the note waits for it to come down when it is
    /// still in iCloud.
    static func copyAssets(of note: URL, from folder: URL, renaming: Bool = true) -> (names: Set<String>, renamed: Bool) {
        #if DEBUG
        // With `-NotebookSlowFiles`, every note is still in iCloud, and comes down first.
        if let delay = FileLoading.debugDelay, !Thread.isMainThread { Thread.sleep(forTimeInterval: delay) }
        #endif
        guard let text = NoteDocument.read(note) else { return ([], false) }
        let assets = assetNames(in: text)
        let source = folder.appendingPathComponent(".assets")
        let target = note.deletingLastPathComponent().appendingPathComponent(".assets")
        var renamed: [String: String] = [:]
        func copy(_ name: String, as newName: String) {
            let from = source.appendingPathComponent(name)
            let to = target.appendingPathComponent(newName)
            guard FileManager.default.fileExists(atPath: from.path), !FileManager.default.fileExists(atPath: to.path) else { return }
            try? FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
            try? FileManager.default.copyItem(at: from, to: to)
        }
        for name in assets {
            let from = source.appendingPathComponent(name)
            guard FileManager.default.fileExists(atPath: from.path) else { continue }
            var newName = name
            let there = target.appendingPathComponent(name)
            // Another file of its name, not the same one another note there shows too.
            if renaming, FileManager.default.fileExists(atPath: there.path), !FileManager.default.contentsEqual(atPath: from.path, andPath: there.path) {
                newName = freeAssetName(for: name, in: target)
                renamed[name] = newName
            }
            copy(name, as: newName)
            if let strokes = strokesName(of: name), let newStrokes = strokesName(of: newName) { copy(strokes, as: newStrokes) }
        }
        guard !renamed.isEmpty, let expression = assetLinks else { return (assets, false) }
        let leaving = assets.subtracting(renamed.keys)
        let changed = rewrite(note) { text in
            let string = NSMutableString(string: text)
            for match in expression.matches(in: text, range: NSRange(location: 0, length: string.length)).reversed() {
                let raw = string.substring(with: match.range(at: 1))
                if let new = renamed[raw.removingPercentEncoding ?? raw] { string.replaceCharacters(in: match.range(at: 1), with: LinkUpdate.encoded(new)) }
            }
            return string as String == text ? nil : string as String
        }
        return (leaving, changed != nil)
    }

    /// A name for a picture or file in an `.assets` folder that neither it nor, for a drawing, its strokes have there.
    static func freeAssetName(for name: String, in folder: URL) -> String {
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        var counter = 2
        while true {
            let candidate = ext.isEmpty ? "\(base) \(counter)" : "\(base) \(counter).\(ext)"
            let taken = [candidate, strokesName(of: candidate)].compactMap { $0 }.contains { FileManager.default.fileExists(atPath: folder.appendingPathComponent($0).path) }
            if !taken { return candidate }
            counter += 1
        }
    }

    /// The strokes file next to a drawing's picture.
    private static func strokesName(of name: String) -> String? {
        (name as NSString).pathExtension.lowercased() == "png" ? (name as NSString).deletingPathExtension + "." + DrawingFile.fileExtension : nil
    }

    /// Pictures and files in a folder's `.assets` that no note in the folder uses any more, among `candidates`,
    /// go to the Trash. Only notes on this device are read: with one there still in iCloud, which would have to come
    /// down for it, they all stay.
    static func cleanUpAssets(in folder: URL, candidates: Set<String>) {
        guard !candidates.isEmpty else { return }
        let keys: [URLResourceKey] = [.isUbiquitousItemKey, .ubiquitousItemDownloadingStatusKey]
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: keys)) ?? []
        var used = Set<String>()
        for file in files {
            // A note not on this device, as iCloud used to show it: ".Groceries.md.icloud".
            if file.lastPathComponent.hasPrefix("."), file.pathExtension.lowercased() == "icloud",
               NoteSyntax.isNote(pathExtension: file.deletingPathExtension().pathExtension) { return }
            // Markdown and AsciiDoc notes alike: a picture an `.adoc` note shows is in use.
            guard NoteSyntax.isNote(pathExtension: file.pathExtension) else { continue }
            if let values = try? file.resourceValues(forKeys: Set(keys)), values.isUbiquitousItem == true,
               values.ubiquitousItemDownloadingStatus != .current { return }
            guard let text = NoteDocument.read(file) else { continue }
            used.formUnion(assetNames(in: text))
        }
        // A name in another case is the same file: a picture whose link was made upper case is still used.
        let usedNames = Set(withDrawingStrokes(used).map { $0.lowercased() })
        for name in withDrawingStrokes(candidates) where !usedNames.contains(name.lowercased()) {
            let url = folder.appendingPathComponent(".assets").appendingPathComponent(name)
            if FileManager.default.fileExists(atPath: url.path) { _ = trash(url) }
        }
    }

    /// Asset names with the strokes files of the drawings among them, which go wherever their pictures go.
    static func withDrawingStrokes(_ names: Set<String>) -> Set<String> {
        names.union(names.filter { ($0 as NSString).pathExtension.lowercased() == "png" }.map {
            ($0 as NSString).deletingPathExtension + "." + DrawingFile.fileExtension
        })
    }

    /// Where a note's Markdown points into `.assets`, the file name in the first group. The Mac's disks don't mind case,
    /// so neither does this: a link made upper case still shows its picture. AsciiDoc's `image::.assets/a.png[Alt]`
    /// ends the name at its bracket.
    private static let assetLinks = try? NSRegularExpression(pattern: "\\.assets/([^)\\s\\]\\[|]+)", options: .caseInsensitive)

    /// The `.assets` files a note's Markdown points at, by file name.
    static func assetNames(in text: String) -> Set<String> {
        guard let expression = assetLinks else { return [] }
        var names = Set<String>()
        for match in expression.matches(in: text, range: NSRange(location: 0, length: (text as NSString).length)) {
            let raw = (text as NSString).substring(with: match.range(at: 1))
            names.insert(raw.removingPercentEncoding ?? raw)
        }
        return names
    }
}
