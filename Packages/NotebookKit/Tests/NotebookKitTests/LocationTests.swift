import XCTest
@testable import NotebookKit

/// iCloud Drive as the Finder shows it: with Desktop, Documents and the folders of apps that share theirs, which all
/// live outside iCloud Drive's own folder. Built here as a stand-in, next to a library folder for the other location.
@MainActor
final class LocationTests: XCTestCase {
    private var base: URL!
    private var drive: URL!
    private var desktop: URL { base.appendingPathComponent("Desktop") }
    private var plan: URL { desktop.appendingPathComponent("Trip/Plan.md") }

    override func setUp() async throws {
        base = FileManager.default.temporaryDirectory.appendingPathComponent("notebook-icloud-\(UUID().uuidString)").standardizedFileURL
        let containers = base.appendingPathComponent("Mobile Documents")
        drive = containers.appendingPathComponent("com~apple~CloudDocs")
        try make(drive.appendingPathComponent("Papers"))
        try make(desktop.appendingPathComponent("Trip"))
        try "# Plan\n".write(to: plan, atomically: true, encoding: .utf8)
        // The system's links to Desktop and Documents are hidden; a link made by hand isn't.
        let link = drive.appendingPathComponent("Desktop")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: desktop)
        XCTAssertEqual(lchflags(link.path, UInt32(UF_HIDDEN)), 0)
        try FileManager.default.createSymbolicLink(at: drive.appendingPathComponent("Shortcut"), withDestinationURL: desktop)
        // Apps that share their iCloud folder have it visible; the others' are hidden.
        try make(containers.appendingPathComponent("iCloud~md~obsidian/Documents/Vault"))
        try make(containers.appendingPathComponent("com~apple~mail/Documents"))
        XCTAssertEqual(chflags(containers.appendingPathComponent("com~apple~mail").path, UInt32(UF_HIDDEN)), 0)
        try make(containers.appendingPathComponent("iCloud~com~example~nodocuments"))
        UserDefaults.standard.set(drive.path, forKey: "NotebookICloudDrive")
    }

    override func tearDown() async throws {
        for key in ["NotebookICloudDrive", "NotebookLibrary", "NotebookSlowFolders", "expandedFolders"] {
            UserDefaults.standard.removeObject(forKey: key)
        }
        try? FileManager.default.removeItem(at: base)
    }

    private func make(_ folder: URL) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    /// A workspace with a library folder (for this run only), then iCloud Drive opened as File › Open does, once
    /// both have been read.
    private func makeWorkspace(settled: Bool = true) async throws -> Workspace {
        let library = base.appendingPathComponent("Library")
        try make(library)
        UserDefaults.standard.set(library.path, forKey: "NotebookLibrary")
        let workspace = Workspace()
        workspace.start()
        workspace.openFolder(drive)
        if settled { try await settle(workspace) }
        return workspace
    }

    /// Waits until the locations have been looked up and no folder is being read any more.
    private func settle(_ workspace: Workspace) async throws {
        let end = Date().addingTimeInterval(TestRun.patience)
        while Date() < end {
            if workspace.hasReadLocations, workspace.reader.isIdle { return }
            try await Task.sleep(for: .milliseconds(20))
        }
        XCTFail("the locations were never read")
    }

    func testICloudDriveLinksDesktopAndSharedAppFolders() {
        let links = Location.iCloudDriveLinks(in: drive)
        XCTAssertEqual(links.map(\.name).sorted(), ["Desktop", "Obsidian"])
        XCTAssertEqual(links.first { $0.name == "Desktop" }?.url.path, desktop.path)
        XCTAssertEqual(links.first { $0.name == "Obsidian" }?.url.lastPathComponent, "Documents")
    }

    func testOtherFoldersLinkNothingAndLinksAreNotSaved() throws {
        var papers = Location(id: UUID(), name: "Papers", path: drive.appendingPathComponent("Papers").path, bookmark: nil)
        papers.findLinkedFolders()
        XCTAssertTrue(papers.linked.isEmpty)

        var drive = Location(id: UUID(), name: "iCloud Drive", path: drive.path, bookmark: nil)
        drive.findLinkedFolders()
        XCTAssertEqual(drive.linked.count, 2)
        let saved = try JSONDecoder().decode(Location.self, from: JSONEncoder().encode(drive))
        XCTAssertEqual(saved.path, drive.path)
        XCTAssertTrue(saved.linked.isEmpty, "found again on every launch")
    }

    /// On My iPhone, chosen itself in the folder picker, is a folder called "File Provider Storage" (#130), like the
    /// storage of other apps' file providers; its bookmark names Apple's own provider.
    func testOnMyIPhoneIsKnownByItsBookmark() {
        let device = URL(fileURLWithPath: "/private/var/mobile/Containers/Shared/AppGroup/0A1B2C3D-4E5F-6789-ABCD-EF0123456789/File Provider Storage")
        // What a bookmark made from the folder picker's address has in it, among the folder's path.
        func bookmark(provider: String) -> Data { Data("book\u{0}fp:/3xefWl4FZpxAEjeAG2GfjmAOxOJQGq9x=/\(provider)//fid=144320352\u{0}".utf8) }
        let onDevice = bookmark(provider: "com.apple.FileProvider.LocalStorage")
        XCTAssertEqual(Location.onDeviceFolders(device, bookmark: onDevice), [])
        XCTAssertEqual(Location.onDeviceFolders(device.appendingPathComponent("Downloads/Recipes"), bookmark: onDevice), ["Downloads", "Recipes"])
        // Another app's file provider keeps its files in a folder of that name too.
        XCTAssertNil(Location.onDeviceFolders(device, bookmark: bookmark(provider: "com.example.WorkingCopy.FileProvider")))
        XCTAssertNil(Location.onDeviceFolders(device.appendingPathComponent("8F3A/Notes"), bookmark: bookmark(provider: "com.example.WorkingCopy.FileProvider")))
        // Without a bookmark (a folder given on the command line, a location not looked up yet) it is a folder like any other.
        XCTAssertNil(Location.onDeviceFolders(device, bookmark: nil))
        XCTAssertNil(Location.onDeviceFolders(drive, bookmark: onDevice))
        XCTAssertNil(Location(id: UUID(), name: "File Provider Storage", path: device.path, bookmark: nil).onDeviceFolders)
        XCTAssertEqual(Location(id: UUID(), name: "File Provider Storage", path: device.path, bookmark: onDevice).onDeviceFolders, [])
    }

    /// Notebook's own folder (Keep Notes on This iPhone) is On My iPhone, unless On My iPhone itself is a location too,
    /// which has the folder in it: then it is Notebook, as the Files app shows it, and no two locations are named alike.
    func testNotebooksOwnFolderIsNamedApartFromOnMyIPhone() {
        let own = Location(id: UUID(), name: "Documents",
                           path: "/var/mobile/Containers/Data/Application/0A1B2C3D-4E5F-6789-ABCD-EF0123456789/Documents", bookmark: nil)
        let device = URL(fileURLWithPath: "/private/var/mobile/Containers/Shared/AppGroup/0A1B2C3D-4E5F-6789-ABCD-EF0123456789/File Provider Storage")
        let bookmark = Data("book\u{0}fp:/3xefWl4FZpxAEjeAG2GfjmAOxOJQGq9x=/com.apple.FileProvider.LocalStorage//fid=144320352\u{0}".utf8)
        let onMyIPhone = Location(id: UUID(), name: "On My iPhone", path: device.path, bookmark: bookmark)
        let icloud = Location(id: UUID(), name: "Notes", path: drive.appendingPathComponent("Notes").path, bookmark: nil)

        XCTAssertEqual(Location.ownFolderName(among: [own], device: "On My iPhone"), "On My iPhone")
        XCTAssertEqual(Location.ownFolderName(among: [own, icloud], device: "On My iPhone"), "On My iPhone")
        XCTAssertEqual(Location.ownFolderName(among: [own, onMyIPhone], device: "On My iPhone"), "Notebook")
        XCTAssertEqual(Location.ownFolderName(among: [onMyIPhone, own, icloud], device: "On My iPad"), "Notebook")
        // Its folder is known by its path alone, as the system writes it with or without "/private".
        XCTAssertTrue(Location.isFolder(URL(fileURLWithPath: "/private" + own.path), own.url))
        XCTAssertTrue(Location.isFolder(URL(fileURLWithPath: own.path + "/Journal/.."), own.url))
        XCTAssertFalse(Location.isFolder(own.url.appendingPathComponent("Journal"), own.url))
    }

    func testSidebarShowsLinkedFoldersAmongTheOthers() async throws {
        let workspace = try await makeWorkspace()
        guard let location = workspace.location(containing: drive), let root = workspace.root(for: location) else { return XCTFail("no iCloud Drive") }
        XCTAssertEqual(location.name, "iCloud Drive")
        XCTAssertEqual(root.loadedChildren().map(\.name), ["Desktop", "Obsidian", "Papers", "Shortcut"])
        XCTAssertEqual(root.loadedChildren().filter(\.isLinked).map(\.name), ["Desktop", "Obsidian"])

        XCTAssertEqual(workspace.location(containing: plan)?.id, location.id)
        XCTAssertEqual(workspace.nodes(to: plan)?.nodes.map(\.name), ["com~apple~CloudDocs", "Desktop", "Trip", "Plan"])
        // Temporary folders come back as /private/var as well as /var.
        XCTAssertEqual(workspace.node(for: plan)?.url.resolvingSymlinksInPath().path, plan.resolvingSymlinksInPath().path)
        XCTAssertEqual(workspace.folderName(desktop), "Desktop")
        XCTAssertEqual(workspace.folderName(drive), "iCloud Drive")
        XCTAssertTrue(workspace.isLinkedFolder(desktop))
        XCTAssertFalse(workspace.isLinkedFolder(desktop.appendingPathComponent("Trip")))
    }

    /// Quick Look on the Mac gets a bookmark to every location's folders, linked ones too, made as they are looked at,
    /// and loses those of a location taken out of the sidebar (QuickLookAccess).
    func testQuickLookGetsABookmarkToEveryLocation() async throws {
        let group = TestRun.settings()
        NotebookSettings.groupDefaults = group
        defer { NotebookSettings.groupDefaults = nil }
        let workspace = try await makeWorkspace()
        func kept() -> Set<String> { Set((group.dictionary(forKey: QuickLookAccess.key) as? [String: Data] ?? [:]).keys) }
        func folders() -> Set<String> {
            Set(workspace.locations.flatMap { [$0.url] + $0.linked.map(\.url) }.map(\.standardizedFileURL.path))
        }
        XCTAssertEqual(workspace.locations.count, 2)
        XCTAssertTrue(folders().contains(desktop.path), "iCloud Drive's Desktop")
        XCTAssertEqual(kept(), folders())
        XCTAssertEqual(QuickLookAccess.open(for: plan, in: group)?.resolvingSymlinksInPath().path, desktop.resolvingSymlinksInPath().path,
                       "the Desktop's note opens the Desktop")

        let location = try XCTUnwrap(workspace.location(containing: drive))
        workspace.removeLocation(location.id)
        XCTAssertEqual(kept(), folders())
        XCTAssertEqual(kept().count, 1, "the library alone")
        XCTAssertNil(QuickLookAccess.open(for: drive.appendingPathComponent("Papers/Note.md"), in: group))
    }

    func testLinkedFoldersStayPut() async throws {
        let workspace = try await makeWorkspace()
        let renamed = await workspace.rename(desktop, to: "Renamed").value
        XCTAssertNil(renamed)
        let trashed = await workspace.trash(desktop).value
        XCTAssertFalse(trashed)
        XCTAssertTrue(FileManager.default.fileExists(atPath: plan.path))
    }

    /// The lookup at launch also follows the locations' bookmarks, which finds where they moved and can take a while:
    /// what waits on the lookups waits on it, also when one for a location added meanwhile is done first.
    func testWaitingForTheLookupWaitsForTheBookmarks() async throws {
        Workspace.bookmarkLookupDelay = 0.8
        defer { Workspace.bookmarkLookupDelay = 0 }
        let workspace = try await makeWorkspace(settled: false)
        let elsewhere = base.appendingPathComponent("Elsewhere")
        try make(elsewhere)
        workspace.openFolder(elsewhere)
        var waited = false
        workspace.whenSurveyed { waited = true }
        try await Task.sleep(for: .milliseconds(400))
        XCTAssertTrue(workspace.isSurveying)
        XCTAssertFalse(waited, "done before the bookmarks were followed")
        try await settle(workspace)
        XCTAssertTrue(waited)
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive", "Elsewhere"])
    }

    func testOpeningAFolderAddsItOnlyWhenNoLocationHasIt() async throws {
        let workspace = try await makeWorkspace()
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive"])

        let trip = desktop.appendingPathComponent("Trip")
        workspace.openFolder(trip)
        workspace.openFolder(drive)
        XCTAssertEqual(workspace.locations.count, 2, "already in iCloud Drive")
        XCTAssertEqual(workspace.selectedFolder?.path, drive.path)

        let elsewhere = base.appendingPathComponent("Elsewhere")
        try make(elsewhere)
        workspace.openFolder(elsewhere)
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive", "Elsewhere"])
    }

    func testOnlyFoldersTheSidebarDoesntShowAreAddedByDropping() async throws {
        let workspace = try await makeWorkspace()
        let elsewhere = base.appendingPathComponent("Elsewhere")
        try make(elsewhere)
        let file = base.appendingPathComponent("Loose.md")
        try "# Loose\n".write(to: file, atomically: true, encoding: .utf8)

        XCTAssertEqual(workspace.newLocations(in: [elsewhere])?.map(\.path), [elsewhere.path])
        XCTAssertNil(workspace.newLocations(in: [elsewhere, file]), "a file can't be a location")
        XCTAssertNil(workspace.newLocations(in: [drive.appendingPathComponent("Papers")]), "already in iCloud Drive")
        XCTAssertNil(workspace.newLocations(in: [desktop]), "already in iCloud Drive, linked")
        XCTAssertNil(workspace.newLocations(in: []))

        XCTAssertTrue(workspace.addLocations([elsewhere]))
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive", "Elsewhere"])
        XCTAssertFalse(workspace.addLocations([elsewhere]), "there already")
        XCTAssertEqual(workspace.locations.count, 3)
        try await settle(workspace)
    }

    /// Nextcloud on iPhone and iPad hands other apps a file for each of its folders. Chosen in the folder picker, such a
    /// folder isn't added (an alert says why), nor is one that isn't there; a location that became one is noticed.
    func testAFolderThatIsAFileIsNotAdded() async throws {
        #if os(macOS)
        _ = NSApplication.shared
        #endif
        let workspace = try await makeWorkspace()
        let file = base.appendingPathComponent("MyData")
        try Data().write(to: file)
        let missing = base.appendingPathComponent("Gone")
        let elsewhere = base.appendingPathComponent("Elsewhere")
        try make(elsewhere)
        XCTAssertEqual([file, missing, elsewhere].map(Location.found), [.file, .nothing, .folder])

        var added: [Bool] = []
        for url in [file, missing, elsewhere] {
            added.append(await withCheckedContinuation { done in workspace.addChosenFolder(url) { done.resume(returning: $0) } })
        }
        XCTAssertEqual(added, [false, false, true])
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive", "Elsewhere"])
        try await settle(workspace)

        let job = { (url: URL) in LocationSurvey.Job(id: UUID(), url: url, linked: [], isRead: false, folders: []) }
        XCTAssertEqual([file, missing, elsewhere].map { LocationSurvey.run(job($0)).isFile }, [true, false, false],
                       "only a file is told about: a folder that's gone may come back")
    }

    /// The names of what a folder shows once read; nil before.
    private func shown(_ folder: URL, in workspace: Workspace) -> [String]? {
        guard let node = workspace.node(for: folder, reading: false), node.hasLoadedChildren else { return nil }
        return node.loadedChildren().map(\.name)
    }

    /// Chooses a folder as the folder picker hands it over, and waits until it is added or refused.
    private func choose(_ folder: URL, in workspace: Workspace) async -> Bool {
        await withCheckedContinuation { done in workspace.addChosenFolder(folder) { done.resume(returning: $0) } }
    }

    /// A folder chosen in the folder picker is added with a bookmark made at once from the URL the picker gave, which
    /// carries the access it brought. Looking at the new location doesn't put one made from its path in its place, which
    /// may carry none (TestFlight, 2026-12-01: every folder chosen on iPhone and iPad showed "Empty", #404).
    func testAChosenFolderKeepsTheBookmarkMadeFromThePickersURL() async throws {
        let workspace = try await makeWorkspace()
        let vault = base.appendingPathComponent("VKVault")
        try make(vault)
        try "# Idea\n".write(to: vault.appendingPathComponent("Idea.md"), atomically: true, encoding: .utf8)

        let added = await choose(vault, in: workspace)
        XCTAssertTrue(added)
        let location = try XCTUnwrap(workspace.locations.first { $0.name == "VKVault" })
        let bookmark = try XCTUnwrap(location.bookmark, "there as soon as the folder shows")
        try await settle(workspace)
        XCTAssertEqual(workspace.locations.first { $0.id == location.id }?.bookmark, bookmark)
        XCTAssertEqual(shown(vault, in: workspace), ["Idea"])
        XCTAssertFalse(workspace.isUnreadable(location))

        let job = { (hasBookmark: Bool) in
            LocationSurvey.Job(id: UUID(), url: vault, isNew: true, hasBookmark: hasBookmark, linked: [], isRead: false, folders: [])
        }
        XCTAssertNil(LocationSurvey.run(job(true)).bookmark, "a new location's bookmark from the picker stays")
        XCTAssertNotNil(LocationSurvey.run(job(false)).bookmark, "one added another way gets one made from its path")
        XCTAssertEqual(LocationSurvey.run(job(true)).name, "VKVault")
    }

    /// A location's folder that is there but can't be read doesn't show as "Empty": it is marked unreadable, until it
    /// is chosen again (Choose Again opens the folder picker at it) and can be read. Then it isn't added a second time:
    /// it is read anew. Made unreadable here with chmod, as the sandbox does on a device when Notebook has no access.
    func testALocationNotebookCantReadIsMarkedUntilItIsChosenAgain() async throws {
        let workspace = try await makeWorkspace()
        let vault = base.appendingPathComponent("VKVault")
        try make(vault)
        try "# Idea\n".write(to: vault.appendingPathComponent("Idea.md"), atomically: true, encoding: .utf8)
        XCTAssertEqual(chmod(vault.path, 0o000), 0)
        defer { chmod(vault.path, 0o755) }

        let added = await choose(vault, in: workspace)
        XCTAssertTrue(added, "it is a folder")
        try await settle(workspace)
        let location = try XCTUnwrap(workspace.locations.first { $0.name == "VKVault" })
        XCTAssertTrue(workspace.isUnreadable(location))
        XCTAssertEqual(shown(vault, in: workspace), [], "read, with nothing")
        XCTAssertFalse(workspace.isUnreadable(try XCTUnwrap(workspace.locations.first { $0.name == "Library" })), "an empty folder is just empty")

        XCTAssertEqual(chmod(vault.path, 0o755), 0)
        let chosenAgain = await choose(vault, in: workspace)
        XCTAssertTrue(chosenAgain)
        try await settle(workspace)
        XCTAssertEqual(workspace.locations.filter { $0.name == "VKVault" }.map(\.id), [location.id], "the same location, not a second one")
        XCTAssertFalse(workspace.isUnreadable(location))
        XCTAssertEqual(shown(vault, in: workspace), ["Idea"])

        let job = LocationSurvey.Job(id: UUID(), url: vault, linked: [], isRead: false, folders: [])
        XCTAssertEqual(LocationSurvey.run(job).isUnreadable, false)
        XCTAssertEqual(chmod(vault.path, 0o000), 0)
        XCTAssertEqual(LocationSurvey.run(job).isUnreadable, true)
        XCTAssertNil(LocationSurvey.run(LocationSurvey.Job(id: UUID(), url: vault, linked: [], isRead: true, folders: [])).isUnreadable,
                     "not known when its top wasn't read")
        let file = base.appendingPathComponent("MyData")
        try Data().write(to: file)
        XCTAssertEqual(LocationSurvey.run(LocationSurvey.Job(id: UUID(), url: file, linked: [], isRead: false, folders: [])).isUnreadable, false,
                       "a file is told about as one (isFile)")
    }

    /// A location that turned out to be a file is pointed out with a button that removes it, rather than sending you to
    /// its name's menu (TestFlight, 2026-11-13: the iPad's "MyData" from Nextcloud couldn't be taken out of the sidebar).
    func testAnUnreadableLocationsAlertRemovesIt() async throws {
        #if os(macOS)
        _ = NSApplication.shared
        #endif
        let workspace = try await makeWorkspace()
        let file = base.appendingPathComponent("MyData")
        try Data().write(to: file)
        workspace.addLocation(file)
        let location = try XCTUnwrap(workspace.locations.first { $0.name == "MyData" })
        try await settle(workspace)

        let problem = workspace.unreadable(location)
        XCTAssertEqual(problem.title, "Notebook can’t read “MyData”.")
        XCTAssertEqual(problem.removableLocation, location.id)
        XCTAssertTrue(problem.message.hasSuffix("Removing it from the sidebar deletes nothing."), problem.message)
        XCTAssertNil(Problem(title: "Something", message: "else").removableLocation, "other alerts have only OK")

        #if os(iOS)
        workspace.problem = problem
        #endif
        workspace.answer(problem, removing: false)
        #if os(iOS)
        XCTAssertNil(workspace.problem)
        #endif
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive", "MyData"], "Keep keeps it")

        workspace.answer(problem, removing: true)
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive"])
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path), "only the sidebar forgets it")
        workspace.answer(problem, removing: true)
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive"], "a second answer changes nothing")
    }

    func testSidebarAddsAFolderDroppedBetweenItsSections() async throws {
        let workspace = try await makeWorkspace()
        let sidebar = SidebarController(workspace: workspace)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 260, height: 600), styleMask: [.titled], backing: .buffered, defer: false)
        sidebar.scrollView.frame = window.contentView!.bounds
        window.contentView!.addSubview(sidebar.scrollView)
        window.layoutIfNeeded()
        let outline = sidebar.outline
        XCTAssertEqual(outline.numberOfRows, 9, "Search and To-dos, then two sections, iCloud Drive’s open, then Open Folder")
        let openFolderRow = outline.numberOfRows - 1
        let openFolder = try XCTUnwrap(outline.item(atRow: openFolderRow) as? SidebarEntry)
        XCTAssertTrue(openFolder.isOpenFolder, "Open Folder last of all, after the files")
        XCTAssertFalse(sidebar.outlineView(outline, shouldSelectItem: openFolder))

        let elsewhere = base.appendingPathComponent("Elsewhere")
        try make(elsewhere)
        let below = NSPoint(x: 100, y: 20)
        let papers = (0..<outline.numberOfRows).compactMap { outline.item(atRow: $0) as? FileNode }.first { $0.name == "Papers" }!
        let onPapers = outline.convert(NSPoint(x: 100, y: outline.rect(ofRow: outline.row(forItem: papers)).midY), to: nil)
        func validate(_ urls: [URL], at point: NSPoint, proposing item: Any?, _ index: Int) -> NSDragOperation {
            sidebar.outlineView(outline, validateDrop: FakeDrag(urls, at: point), proposedItem: item, proposedChildIndex: index)
        }

        XCTAssertEqual(validate([elsewhere], at: onPapers, proposing: papers, NSOutlineViewDropOnItemIndex), .copy, "into Papers, as before")
        XCTAssertEqual(validate([elsewhere], at: below, proposing: nil, 1), .link)
        XCTAssertEqual(validate([elsewhere], at: below, proposing: papers, 0), .link, "below the last row")
        let onOpenFolder = outline.convert(NSPoint(x: 100, y: outline.rect(ofRow: openFolderRow).midY), to: nil)
        let lastSection = try XCTUnwrap((0..<openFolderRow).compactMap { outline.item(atRow: $0) as? SidebarEntry }.last { $0.isHeader })
        XCTAssertEqual(validate([elsewhere], at: onOpenFolder, proposing: openFolder, NSOutlineViewDropOnItemIndex), .link, "on Open Folder")
        XCTAssertEqual(validate([elsewhere], at: onOpenFolder, proposing: lastSection, outline.numberOfChildren(ofItem: lastSection)), .link,
                       "on Open Folder, which the outline takes for the end of the section above it")
        let file = base.appendingPathComponent("Loose.md")
        try "# Loose\n".write(to: file, atomically: true, encoding: .utf8)
        XCTAssertEqual(validate([file], at: below, proposing: nil, 1), [], "a file isn't a location")
        XCTAssertEqual(validate([desktop.appendingPathComponent("Trip")], at: below, proposing: nil, 1), [], "already there")

        XCTAssertTrue(sidebar.outlineView(outline, acceptDrop: FakeDrag([elsewhere], at: below), item: nil, childIndex: NSOutlineViewDropOnItemIndex))
        XCTAssertEqual(workspace.locations.map(\.name), ["Library", "iCloud Drive", "Elsewhere"])
        XCTAssertTrue((0..<outline.numberOfRows).contains { (outline.item(atRow: $0) as? SidebarEntry)?.sectionKey == workspace.locations.last?.id.uuidString })
        try await settle(workspace)
    }

    // MARK: - Never waiting for the disk

    /// Adding a location shows it at once, by name, however slow its folders are to read; its files follow.
    func testAddingALocationDoesNotWaitForItsFiles() async throws {
        UserDefaults.standard.set(0.4, forKey: "NotebookSlowFolders")
        let workspace = try await makeWorkspace(settled: false)
        try await settle(workspace)
        let elsewhere = base.appendingPathComponent("Elsewhere")
        try make(elsewhere.appendingPathComponent("Inside"))
        try "# A\n".write(to: elsewhere.appendingPathComponent("A.md"), atomically: true, encoding: .utf8)

        let start = Date()
        workspace.addLocation(elsewhere)
        XCTAssertLessThan(Date().timeIntervalSince(start), 0.1, "adding waited for the folder")
        guard let location = workspace.locations.last, let root = workspace.root(for: location) else { return XCTFail("not added") }
        XCTAssertEqual(location.name, "Elsewhere")
        XCTAssertFalse(root.hasLoadedChildren, "read on the main thread")
        XCTAssertTrue(workspace.isSurveying)

        try await settle(workspace)
        XCTAssertEqual(root.visibleChildren().map(\.name), ["Inside", "A"])
        XCTAssertNotNil(workspace.locations.last?.bookmark, "the bookmark is made off the main thread")
    }

    /// The sidebar shows a new location's files once, with its linked folders among them: it doesn't read the top
    /// itself before they are known, which would slide Desktop and the app folders in a moment later.
    func testTheSidebarShowsANewLocationOnceWithItsLinkedFolders() async throws {
        let library = base.appendingPathComponent("Library")
        try make(library)
        UserDefaults.standard.set(library.path, forKey: "NotebookLibrary")
        let workspace = Workspace()
        let sidebar = SidebarController(workspace: workspace)
        workspace.start()
        try await settle(workspace)

        workspace.addLocation(drive)
        XCTAssertTrue(workspace.reader.isIdle, "the sidebar read iCloud Drive without its linked folders")
        try await settle(workspace)
        let rows = (0..<sidebar.outline.numberOfRows).compactMap { (sidebar.outline.item(atRow: $0) as? FileNode)?.name }
        XCTAssertEqual(rows, ["Desktop", "Obsidian", "Papers", "Shortcut"])
    }

    /// At launch the locations show by name straight away, and their files with the folders open last time come
    /// together a moment later, so the sidebar fills in once and doesn't grow folder by folder.
    func testFoldersOpenLastTimeAreReadWithTheirLocation() async throws {
        UserDefaults.standard.set(0.2, forKey: "NotebookSlowFolders")
        let trip = desktop.appendingPathComponent("Trip")
        UserDefaults.standard.set([drive.appendingPathComponent("Papers").path, desktop.path, trip.path], forKey: "expandedFolders")
        UserDefaults.standard.set(drive.path, forKey: "NotebookLibrary")
        let workspace = Workspace()
        workspace.start()
        guard let location = workspace.locations.first, let root = workspace.root(for: location) else { return XCTFail("no location") }
        XCTAssertFalse(root.hasLoadedChildren)

        try await settle(workspace)
        XCTAssertEqual(root.visibleChildren().map(\.name), ["Desktop", "Obsidian", "Papers", "Shortcut"])
        XCTAssertTrue(workspace.node(for: trip, reading: false)?.hasLoadedChildren ?? false, "read along with the location")
        XCTAssertEqual(workspace.node(for: plan, reading: false)?.name, "Plan")
    }

    /// The sidebar shows a file found by search only once the folders down to it have been read, off the main thread.
    func testFoldersDownToAFileAreReadBeforeItIsShown() async throws {
        let workspace = try await makeWorkspace()
        XCTAssertNil(workspace.node(for: plan, reading: false), "Desktop › Trip isn't open")
        XCTAssertEqual(workspace.folders(to: plan)?.folders.map(\.lastPathComponent), ["com~apple~CloudDocs", "Desktop", "Trip"])
        XCTAssertEqual(workspace.folders(to: desktop)?.folders.map(\.lastPathComponent), ["com~apple~CloudDocs"])
        XCTAssertEqual(workspace.folders(to: drive)?.folders, [])

        var shown = false
        workspace.readFolders(to: plan) { shown = true }
        XCTAssertFalse(shown)
        try await TestRun.wait(while: { !shown })
        XCTAssertTrue(shown)
        XCTAssertEqual(workspace.node(for: plan, reading: false)?.name, "Plan")
    }

    /// Files that change elsewhere (the Finder, iCloud) show up in folders already read.
    func testChangesElsewhereShowInFoldersRead() async throws {
        let workspace = try await makeWorkspace()
        let papers = drive.appendingPathComponent("Papers")
        guard let node = workspace.node(for: papers, reading: false) else { return XCTFail("Papers") }
        workspace.read([node])
        try await settle(workspace)
        XCTAssertEqual(node.visibleChildren().map(\.name), [])

        await TestRun.watching()
        try "# New\n".write(to: papers.appendingPathComponent("New.md"), atomically: true, encoding: .utf8)
        try await TestRun.wait(while: { node.visibleChildren().isEmpty })
        XCTAssertEqual(node.visibleChildren().map(\.name), ["New"])
    }

    /// Only the newest reading of a folder counts: an older one finishing later doesn't put old files back.
    func testAnOlderReadingOfAFolderIsDropped() async throws {
        UserDefaults.standard.set(0.2, forKey: "NotebookSlowFolders")
        let reader = FolderReader()
        var first: [FolderReader.Result]?
        var second: [FolderReader.Result]?
        reader.read([.init(url: drive)]) { first = $0 }
        reader.read([.init(url: drive)]) { second = $0 }
        XCTAssertTrue(reader.isReading(drive))
        try await TestRun.wait(while: { first == nil || second == nil })
        XCTAssertEqual(first?.count, 0)
        // Folders first; the hidden link to Desktop isn't read as a file of iCloud Drive's.
        XCTAssertEqual(second?.first?.listing?.map(\.url.lastPathComponent), ["Papers", "Shortcut"])
        XCTAssertTrue(reader.isIdle)
    }

    /// A folder read again after something you did in it, such as a rename, drops the readings of it
    /// still under way: they began before and could bring back the old name.
    func testReadingAgainDropsOlderReadings() async throws {
        UserDefaults.standard.set(0.2, forKey: "NotebookSlowFolders")
        let reader = FolderReader()
        var results: [FolderReader.Result]?
        reader.read([.init(url: drive)]) { results = $0 }
        // File events name it /private/var/…, the sidebar /var/….
        reader.dropReadings(of: URL(fileURLWithPath: "/private" + drive.path))
        XCTAssertFalse(reader.isReading(drive))
        try await TestRun.wait(while: { results == nil })
        XCTAssertEqual(results?.count, 0)
    }

    /// A folder you open is read next, before the ones read ahead of time that were waiting already.
    func testAnOpenedFolderIsReadBeforeTheOnesReadAhead() async throws {
        let folders = (1...6).map { drive.appendingPathComponent("Folder \($0)") }
        try folders.forEach(make)
        let reader = FolderReader()
        // Each read takes this long, whatever another test run on the Mac sets `-NotebookSlowFolders` to meanwhile.
        reader.delay = 0.3
        var order: [String] = []
        for folder in folders {
            reader.read([.init(url: folder)], ahead: true) { results in order += results.map { URL(fileURLWithPath: $0.path).lastPathComponent } }
        }
        reader.hurry(folders[5])
        try await TestRun.wait(while: { order.count < 6 })
        XCTAssertEqual(order.count, 6, "\(order)")
        XCTAssertLessThan(order.firstIndex(of: "Folder 6") ?? 6, order.firstIndex(of: "Folder 5") ?? -1, "\(order)")
    }

    /// Search follows changes folder by folder: new notes come in with their text, and a folder that went takes
    /// everything in it along.
    func testSearchFollowsChangesFolderByFolder() async throws {
        let workspace = try await makeWorkspace()
        let index = workspace.index
        try await TestRun.wait(while: { index.isBuilding || index.entry(for: plan) == nil })
        let papers = drive.appendingPathComponent("Papers")
        let old = papers.appendingPathComponent("Old")
        try make(old)
        try "# Paper\nAbout quantum foam.\n".write(to: papers.appendingPathComponent("Paper.md"), atomically: true, encoding: .utf8)
        try "# Deep\n".write(to: old.appendingPathComponent("Deep.md"), atomically: true, encoding: .utf8)
        let before = index.count

        index.refresh(folders: [papers, old], locations: workspace.locations)
        try await TestRun.wait(while: { index.entry(for: old.appendingPathComponent("Deep.md")) == nil })
        XCTAssertEqual(index.count, before + 3)
        XCTAssertEqual(index.textHits("quantum").map(\.item.name), ["Paper"])
        XCTAssertEqual(index.resolve("Deep", from: plan)?.lastPathComponent, "Deep.md")

        try FileManager.default.removeItem(at: old)
        index.refresh(folders: [papers], locations: workspace.locations)
        try await TestRun.wait(while: { index.entry(for: old) != nil })
        XCTAssertNil(index.entry(for: old.appendingPathComponent("Deep.md")), "went with its folder")
        XCTAssertEqual(index.count, before + 1)
    }

    func testSearchAndMoveToReachLinkedFolders() async throws {
        let workspace = try await makeWorkspace()
        try await TestRun.wait(while: { workspace.index.isBuilding || workspace.index.entry(for: plan) == nil })
        XCTAssertEqual(workspace.index.entry(for: plan)?.place, "iCloud Drive › Desktop › Trip")
        XCTAssertFalse(workspace.index.entries.contains { $0.url.path == drive.appendingPathComponent("Desktop").path },
                       "the hidden link isn't a file of its own")
        let targets = workspace.moveTargets(for: plan).first { $0.location.isICloudDrive }?.folders
        XCTAssertEqual(targets?.map(\.name), ["iCloud Drive", "Desktop", "Trip", "Obsidian", "Vault", "Papers"])
        XCTAssertEqual(targets?.map(\.depth), [-1, 0, 1, 0, 1, 0])
    }
}

/// A drag of files from the Finder, held over the sidebar at a point in the window.
@MainActor
private final class FakeDrag: NSObject, @preconcurrency NSDraggingInfo {
    let draggingPasteboard = NSPasteboard(name: NSPasteboard.Name("notebook-test-\(UUID().uuidString)"))
    let draggingLocation: NSPoint

    init(_ urls: [URL], at point: NSPoint) {
        draggingLocation = point
        draggingPasteboard.clearContents()
        draggingPasteboard.writeObjects(urls as [NSURL])
    }

    var draggingDestinationWindow: NSWindow? { nil }
    var draggingSourceOperationMask: NSDragOperation { .every }
    var draggedImageLocation: NSPoint { .zero }
    var draggedImage: NSImage? { nil }
    var draggingSource: Any? { nil }
    var draggingSequenceNumber: Int { 1 }
    var draggingFormation: NSDraggingFormation = .default
    var animatesToDestination = false
    var numberOfValidItemsForDrop = 1
    var springLoadingHighlight: NSSpringLoadingHighlight { .none }
    func slideDraggedImage(to screenPoint: NSPoint) {}
    func enumerateDraggingItems(options: NSDraggingItemEnumerationOptions, for view: NSView?, classes: [AnyClass],
                                searchOptions: [NSPasteboard.ReadingOptionKey: Any],
                                using block: (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {}
    func resetSpringLoading() {}
}
