#if os(macOS)
import AppKit
#else
import UIKit
#endif
import CryptoKit
import Synchronization

/// A folder Notebook shows in the sidebar: iCloud Drive or any folder you add. In the sandboxed build the app can only
/// reach it through the security-scoped bookmark made when you picked it.
public struct Location: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var name: String
    public var path: String
    public var bookmark: Data?
    /// Folders shown in the location that are somewhere else on disk, looked up again every launch.
    public var linked: [LinkedFolder] = []

    private enum CodingKeys: String, CodingKey { case id, name, path, bookmark }

    public init(id: UUID, name: String, path: String, bookmark: Data?) {
        self.id = id
        self.name = name
        self.path = path
        self.bookmark = bookmark
    }

    /// The same ID for the same folder at every launch, for a folder given on the command line, which isn't kept:
    /// Spotlight finds its notes again by it. "/private/tmp/Notes" and "/tmp/Notes" are one folder, which the system
    /// gives the first way until it exists.
    static func id(for path: String) -> UUID {
        let hex = SHA256.hash(data: Data(HiddenFolders.withoutPrivate(path).utf8)).prefix(16).map { String(format: "%02x", $0) }.joined()
        let parts = [hex.prefix(8), hex.dropFirst(8).prefix(4), hex.dropFirst(12).prefix(4), hex.dropFirst(16).prefix(4), hex.dropFirst(20)]
        return UUID(uuidString: parts.joined(separator: "-")) ?? UUID()
    }

    /// Standardized, as every address in the app is, so "/private/tmp" and "/tmp" compare equal.
    public var url: URL { URL(fileURLWithPath: path, isDirectory: true).standardizedFileURL }

    public var isICloudDrive: Bool { path == Location.iCloudDrivePath || Location.isICloudDriveRoot(url) }

    /// iCloud Drive's own folder, wherever the system keeps it (on iOS it isn't in the app's home).
    static func isICloudDriveRoot(_ url: URL) -> Bool {
        url.lastPathComponent == "com~apple~CloudDocs" && url.deletingLastPathComponent().lastPathComponent == "Mobile Documents"
    }

    /// The folders from On My iPhone (On My iPad) down to the location's folder: none for On My iPhone itself, nil for
    /// a folder that isn't in it.
    var onDeviceFolders: [String]? { Self.onDeviceFolders(url, bookmark: bookmark) }

    /// On disk On My iPhone is "AppGroup/<id>/File Provider Storage", which the system calls that even in
    /// `localizedName`, and other apps' file providers keep their files in folders of that name too (Working Copy,
    /// Nextcloud). What tells them apart is the bookmark: it names the file provider of what it points to, and On My
    /// iPhone's is Apple's own. Bookmarks have no API for that, so one that doesn't name it, in a later system say,
    /// leaves the folder its own name.
    static func onDeviceFolders(_ url: URL, bookmark: Data?) -> [String]? {
        guard let bookmark, bookmark.range(of: Data("/com.apple.FileProvider.LocalStorage/".utf8)) != nil else { return nil }
        let components = url.standardizedFileURL.pathComponents
        guard let index = components.firstIndex(of: "File Provider Storage"), index >= 2, components[index - 2] == "AppGroup" else { return nil }
        return Array(components[(index + 1)...])
    }

    #if os(iOS)
    /// On My iPhone or On My iPad, as the Files app calls the device.
    @MainActor
    static var onDeviceName: String {
        UIDevice.current.userInterfaceIdiom == .pad ? "On My iPad" : "On My iPhone"
    }
    #endif

    /// The name of a folder that is a place of its own in the Finder or the Files app, iCloud Drive or On My iPhone,
    /// which its folder on disk doesn't have, or Notebook's own folder on iPhone and iPad, named by the other
    /// `locations` (`ownFolderName`). Nil for any other folder, which goes by its own. On My iPhone is known by its
    /// bookmark, which a new location gets a moment after it is added. Nothing here reads the disk: names are given on
    /// the main thread.
    @MainActor
    static func placeName(for url: URL, bookmark: Data?, among locations: [Location]) -> String? {
        if url.path == iCloudDrivePath || isICloudDriveRoot(url) { return "iCloud Drive" }
        #if os(iOS)
        if onDeviceFolders(url, bookmark: bookmark)?.isEmpty == true { return onDeviceName }
        if isFolder(url, Workspace.onDeviceFolder) { return ownFolderName(among: locations, device: onDeviceName) }
        #endif
        return nil
    }

    /// Notebook's own folder, where Keep Notes on This iPhone keeps them: "Documents" on disk, which you never named.
    /// It is On My iPhone (`device`), as Notes calls the notes it keeps on the device, unless On My iPhone itself is a
    /// location too, which the folder is in: the Files app shows it as On My iPhone › Notebook, so then it is Notebook,
    /// and no two locations have the same name.
    static func ownFolderName(among locations: [Location], device: String) -> String {
        locations.contains { $0.onDeviceFolders?.isEmpty == true } ? "Notebook" : device
    }

    /// Whether two folders are the same, by their paths alone ("/private/var" is "/var").
    static func isFolder(_ url: URL, _ other: URL) -> Bool {
        HiddenFolders.withoutPrivate(url.standardizedFileURL.path) == HiddenFolders.withoutPrivate(other.standardizedFileURL.path)
    }

    /// Only the app's own Documents/Inbox is reserved by iOS for files opened from other apps. Keep imported
    /// files there intact, while new notes and previously saved defaults use a writable sibling. An Inbox in
    /// iCloud Drive or any other chosen folder keeps its name and location.
    static func noteCreationFolder(_ folder: URL, documents: URL) -> URL {
        guard isFolder(folder, documents.appendingPathComponent("Inbox", isDirectory: true)) else { return folder }
        return documents.appendingPathComponent("Notes", isDirectory: true)
    }

    /// The default under a location, including the unusual case that only the app's import Inbox was added.
    static func defaultNotesFolder(in root: URL, documents: URL) -> URL {
        let writable = noteCreationFolder(root, documents: documents)
        if !isFolder(writable, root) { return writable }
        return noteCreationFolder(root.appendingPathComponent("Inbox", isDirectory: true), documents: documents)
    }

    /// What is at a folder's address, looked at without reading the folder. A folder chosen from some apps is a `file`:
    /// Nextcloud on iPhone and iPad keeps each of your files and folders apart from the others and hands other apps a
    /// file for each of its folders, so in the sidebar it would be a folder that stays empty.
    enum Found: Sendable { case folder, file, nothing }

    static func found(at url: URL) -> Found {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) else { return .nothing }
        return isDirectory.boolValue ? .folder : .file
    }

    /// Where iCloud Drive is, worked out from the real home folder (the sandbox gives the app another one).
    public static var iCloudDrivePath: String {
        #if DEBUG
        // A stand-in iCloud Drive, for tests.
        if let path = UserDefaults.standard.string(forKey: "NotebookICloudDrive") {
            return URL(fileURLWithPath: (path as NSString).expandingTildeInPath).standardizedFileURL.path
        }
        #endif
        let home = getpwuid(getuid()).flatMap { String(validatingCString: $0.pointee.pw_dir) } ?? NSHomeDirectory()
        return home + "/Library/Mobile Documents/com~apple~CloudDocs"
    }

    /// The folder a file is under in this location, the location's own or a linked one, with the place the sidebar
    /// gives it ("iCloud Drive › Desktop"). In either form the system gives an address ("/private/var/…" and "/var/…").
    func folder(containing path: String) -> (url: URL, place: String, linked: LinkedFolder?)? {
        let path = HiddenFolders.withoutPrivate(path)
        return folders.first { folder in
            let folderPath = HiddenFolders.withoutPrivate(folder.url.path)
            return path == folderPath || path.hasPrefix(folderPath + "/")
        }
    }

    /// The location's own folder, then the linked ones.
    var folders: [(url: URL, place: String, linked: LinkedFolder?)] {
        [(url, name, nil)] + linked.map { ($0.url, name + " › " + $0.name, $0) }
    }

    #if os(iOS)
    /// Where the folder is, as the Files app names the places: "iCloud Drive › Notes", "On My iPhone › Notebook".
    @MainActor
    var place: String {
        let path = url.path
        if let range = path.range(of: "/Mobile Documents/com~apple~CloudDocs") {
            return (["iCloud Drive"] + path[range.upperBound...].split(separator: "/").map(String.init)).joined(separator: " › ")
        }
        let documents = Workspace.onDeviceFolder.standardizedFileURL.path
        if path == documents || path.hasPrefix(documents + "/") {
            return ([Self.onDeviceName, "Notebook"] + path.dropFirst(documents.count).split(separator: "/").map(String.init)).joined(separator: " › ")
        }
        if let folders = onDeviceFolders {
            return ([Self.onDeviceName] + folders).joined(separator: " › ")
        }
        return url.pathComponents.suffix(2).joined(separator: " › ")
    }
    #endif

    func contains(_ url: URL) -> Bool {
        folder(containing: url.standardizedFileURL.path) != nil
    }

    func isLinkedFolder(_ url: URL) -> Bool {
        linked.contains { FileNode.samePath($0.url, url.standardizedFileURL) }
    }

    /// Looks up the linked folders again: iCloud Drive's, for now.
    mutating func findLinkedFolders() {
        linked = isICloudDrive ? Self.iCloudDriveLinks(in: url) : []
    }

    /// What the Finder shows in iCloud Drive without it being in iCloud Drive's folder: Desktop and Documents when
    /// they are kept in iCloud (hidden links to the real folders), and the iCloud folders of apps that share theirs,
    /// such as Pages or Obsidian. Those sit next to iCloud Drive, and the system hides the ones of every other app.
    static func iCloudDriveLinks(in drive: URL) -> [LinkedFolder] {
        let files = FileManager.default
        var found: [LinkedFolder] = []
        let keys: Set<URLResourceKey> = [.isSymbolicLinkKey, .isHiddenKey]
        for item in (try? files.contentsOfDirectory(at: drive, includingPropertiesForKeys: Array(keys))) ?? [] {
            guard let values = try? item.resourceValues(forKeys: keys), values.isSymbolicLink == true, values.isHidden == true else { continue }
            let target = item.resolvingSymlinksInPath().standardizedFileURL
            if isReadableFolder(target) { found.append(LinkedFolder(name: item.lastPathComponent, url: target, alias: item.standardizedFileURL)) }
        }
        let containers = drive.deletingLastPathComponent()
        for container in (try? files.contentsOfDirectory(at: containers, includingPropertiesForKeys: [.isHiddenKey, .localizedNameKey])) ?? [] {
            let values = try? container.resourceValues(forKeys: [.isHiddenKey, .localizedNameKey])
            guard container.standardizedFileURL.path != drive.path, values?.isHidden == false else { continue }
            let documents = container.appendingPathComponent("Documents", isDirectory: true).standardizedFileURL
            guard isReadableFolder(documents) else { continue }
            var name = values?.localizedName ?? container.lastPathComponent
            if name == container.lastPathComponent {
                // Without a name from iCloud, the app's from the container's: "iCloud~md~obsidian" is Obsidian.
                let last = container.lastPathComponent.split(separator: "~").last.map(String.init) ?? name
                name = last.prefix(1).uppercased() + last.dropFirst()
            }
            found.append(LinkedFolder(name: name, url: documents, alias: documents))
        }
        return found
    }

    /// In the sandboxed build iCloud Drive's bookmark doesn't reach these, and folders the app can't read stay out.
    private static func isReadableFolder(_ url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue
            && FileManager.default.isReadableFile(atPath: url.path)
    }
}

/// A folder that shows inside a location without being in its folder, such as iCloud Drive's Desktop.
public struct LinkedFolder: Equatable, Sendable {
    public var name: String
    public var url: URL
    /// Where it is in iCloud: the link to it in iCloud Drive (Desktop), or the folder itself (an app's).
    public var alias: URL
}

/// The locations, kept in the app's settings, with their bookmarks. Making a bookmark and finding where one points
/// can wait on iCloud for seconds, so both happen off the main thread, after the location is already shown.
@MainActor
enum LocationStore {
    private static let key = "locations"
    nonisolated private static let accessing = Mutex<Set<String>>([])

    #if os(macOS)
    nonisolated private static let resolving: URL.BookmarkResolutionOptions = [.withSecurityScope]
    nonisolated private static let creating: URL.BookmarkCreationOptions = [.withSecurityScope]
    #else
    // On iOS a bookmark made from a URL the document picker gave carries its access along.
    nonisolated private static let resolving: URL.BookmarkResolutionOptions = []
    nonisolated private static let creating: URL.BookmarkCreationOptions = []
    #endif

    /// The saved locations, where they were last time; `resolve` finds where they are now.
    static func load() -> [Location] {
        guard let data = UserDefaults.standard.data(forKey: key),
              var locations = try? JSONDecoder().decode([Location].self, from: data) else { return [] }
        // Kept before Notebook knew On My iPhone, it was "File Provider Storage", its folder's name.
        for index in locations.indices {
            if let name = Location.placeName(for: locations[index].url, bookmark: locations[index].bookmark, among: locations) {
                locations[index].name = name
            }
        }
        return locations
    }

    static func save(_ locations: [Location]) {
        if let data = try? JSONEncoder().encode(locations) { UserDefaults.standard.set(data, forKey: key) }
    }

    /// A location for a folder you just chose, to show at once, with the `bookmark` made from the URL the folder picker
    /// gave, or else one from `bookmark(for:)` a moment later.
    static func make(for url: URL, bookmark: Data? = nil, besides locations: [Location]) -> Location {
        startAccessing(url)
        return Location(id: UUID(), name: Location.placeName(for: url, bookmark: bookmark, among: locations) ?? url.lastPathComponent,
                        path: url.standardizedFileURL.path, bookmark: bookmark)
    }

    /// The bookmark that finds the folder again next time, and the name the Finder gives it ("Dokumente" for
    /// Documents in German). Off the main thread.
    nonisolated static func bookmark(for url: URL) -> (bookmark: Data?, name: String) {
        let bookmark = try? url.bookmarkData(options: creating, includingResourceValuesForKeys: nil, relativeTo: nil)
        return (bookmark, name(for: url))
    }

    /// The name the Finder gives a location's folder. Off the main thread.
    nonisolated static func name(for url: URL) -> String {
        url.path == Location.iCloudDrivePath || Location.isICloudDriveRoot(url) ? "iCloud Drive" : FileManager.default.displayName(atPath: url.path)
    }

    /// Starts access to a folder through the very URL the folder picker gave, and keeps it for the run. Once that URL
    /// has stopped its access, no other URL to the folder gets it back, not one made with `standardizedFileURL` nor
    /// one made from its path: Notebook couldn't read the folder and showed it empty (#404). So this asks that URL
    /// itself, also when another URL to the folder started access before (one from a bookmark that carried none).
    nonisolated static func keepAccess(through picked: URL) -> Bool {
        guard picked.startAccessingSecurityScopedResource() else { return false }
        accessing.withLock { _ = $0.insert(picked.path) }
        return true
    }

    /// Where a saved location's folder is now, with a fresh bookmark when the old one is stale, and access to it
    /// started. Off the main thread.
    nonisolated static func resolve(_ bookmark: Data) -> (url: URL, fresh: Data?)? {
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: bookmark, options: resolving, bookmarkDataIsStale: &stale) else { return nil }
        startAccessing(url)
        let fresh = stale ? try? url.bookmarkData(options: creating, includingResourceValuesForKeys: nil, relativeTo: nil) : nil
        return (url.standardizedFileURL, fresh)
    }

    nonisolated static func startAccessing(_ url: URL) {
        accessing.withLock { accessing in
            guard !accessing.contains(url.path) else { return }
            if url.startAccessingSecurityScopedResource() { accessing.insert(url.path) }
        }
    }

    #if os(macOS)
    /// Asks for a folder, starting in iCloud Drive or wherever `directory` says.
    static func choose(startingIn directory: URL? = nil, message: String? = nil, prompt: String = "Open") -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.prompt = prompt
        panel.message = message ?? "Choose a folder with your notes. Notebook shows everything in it."
        panel.directoryURL = directory ?? URL(fileURLWithPath: Location.iCloudDrivePath, isDirectory: true)
        return panel.runModal() == .OK ? panel.url : nil
    }
    #endif
}
