#if os(macOS)
import AppKit
#else
import UIKit
#endif
import SwiftUI

/// The app's state: the locations, the file that is open, where you have been, and everything you can do with files.
@MainActor
@Observable
public final class Workspace: NSObject {
    public static let shared = Workspace()

    public private(set) var locations: [Location] = []
    private(set) var roots: [UUID: FileNode] = [:]
    /// Locations whose folder is there but can't be read: Notebook has no access to it. They say so, with a way to
    /// choose the folder again, rather than "Empty" (`LocationSurvey.isUnreadable`).
    private(set) var unreadableLocations: Set<UUID> = []
    /// The file shown on the right.
    public private(set) var currentURL: URL?
    /// The To-dos list is shown on the right, in place of a file.
    public private(set) var showsTodos = false
    /// To-dos lists only what is in this folder and the folders in it. Nil: every to-do.
    private(set) var todosFolder: URL?
    /// Your favourites are shown on the right, in place of a file: from their tile at the top of the sidebar on iPad and
    /// Mac. The iPhone has a screen of its own for them.
    public private(set) var showsFavorites = false
    public private(set) var note: NoteDocument? {
        // Versions of the note left aren't restored into the next.
        didSet { if note !== oldValue { closeVersions() } }
    }
    @ObservationIgnored public let editor = EditorController()
    let index = SearchIndex()

    private(set) var history: [URL] = []
    private(set) var historyIndex = -1
    #if os(macOS)
    /// Back and Forward by swiping.
    @ObservationIgnored let pages = PageSwiper()
    #endif
    /// Where you were in each note, to come back to.
    @ObservationIgnored private var places: [URL: EditorController.Place] = [:]
    private(set) var favorites: [String] = []
    /// Files kept on their own, outside every location, with the bookmarks that open them again (`Workspace+KeptFiles`).
    /// Search reads them too.
    var keptFiles: [KeptFile] = [] {
        didSet { if keptFiles.map(\.path) != oldValue.map(\.path) { index.setFiles(indexedKeptFiles) } }
    }
    private(set) var recents: [String] = []
    /// `recents` in the order Recent's cards show them: a file you open moves to the front of the cards a moment later,
    /// and not while the pointer is on them (`holdRecentCards`), so the card you click stays where you clicked it.
    private(set) var recentCards: [String] = []
    /// Cards of notes that went while the pointer was on Recent's cards: they fade where they are, and the others close
    /// up once it has left, as they take a new order then.
    private(set) var fadedCards: Set<String> = []
    @ObservationIgnored private var recentCardsHeld = false
    @ObservationIgnored private var recentCardsUpdate: Task<Void, Never>?
    /// The folder chosen in Settings for new notes made outside a folder, by its path. Without one they go to the Inbox.
    private(set) var chosenDefaultFolder: String?
    /// The folders hidden from the sidebar: kept in iCloud, or only for this run with locations given on the command line.
    private(set) var hidden = HiddenFolders(defaults: nil, cloud: nil)
    /// The reminders of notes: kept in iCloud too, or only for this run with locations given on the command line.
    private(set) var reminders = Reminders(defaults: nil, cloud: nil)
    /// Every open to-do in the notes, read from what search knows, and those in no note.
    let todos = TodoList()
    /// The to-dos in no note, added in To-dos: one checklist in Notebook's own iCloud folder.
    @ObservationIgnored let looseTodos = LooseTodos(place: LooseTodos.defaultPlace)
    /// New To-do in the toolbar, for To-dos to add one for today.
    var newTodoRequest = 0
    /// The notes in Spotlight, fed from what search knows; nil when Spotlight doesn't get them (`startSpotlight`).
    @ObservationIgnored var spotlight: SpotlightIndex?
    /// Words to search for in ⌘K as it opens: Spotlight's Search in App.
    var paletteStart: (query: String, id: UUID)?
    /// Counts the reminders whose time came, so what shows them turns red then, without anything else changing.
    var remindersDue = 0
    @ObservationIgnored var dueTimer: Timer?
    /// The to-dos' notifications, scheduled a moment after the to-dos changed.
    @ObservationIgnored var todoScheduling: DispatchWorkItem?
    /// What was last written for the widgets, and the writing (`Workspace+Widgets`).
    @ObservationIgnored let widgets = WidgetKeeping()
    #if os(macOS)
    /// Reports waiting for Notebook to come to the front (`reportInFront`).
    @ObservationIgnored var reportsWaiting: [() -> Void] = []
    @ObservationIgnored var reportsObservers: [NSObjectProtocol] = []
    #endif
    /// Locations found to be files, told about once a launch (`LocationSurvey.isFile`).
    @ObservationIgnored private var reportedFiles: Set<UUID> = []
    /// The last change to a to-do's file, which the next waits for, and what to-dos' lines became (`current(_:)`).
    @ObservationIgnored var lastTodoWrite: Task<Void, Never>?
    @ObservationIgnored var todoWritesPending = 0
    /// The to-do being edited in To-dos, whose words are written with the notes when the app goes away.
    @ObservationIgnored weak var todoEditing: TodoEditing?
    @ObservationIgnored var todoRewrites: [String: TodoReference] = [:]
    /// To-dos that repeat, ticked in To-dos or from a notification, by the line they were ticked to (`takeBackTick`).
    @ObservationIgnored var todoTicks: [String: TodoTick] = [:]
    #if DEBUG
    /// What `remindOfNext` was asked for, for tests: the next one's line, and whether as it will be.
    @ObservationIgnored var remindedOfNext: [(source: String, asItWillBe: Bool)] = []
    /// Runs while Move to Note… has put a to-do into the note and not yet taken it out of those in no note, for tests.
    @ObservationIgnored var betweenMoveSteps: (@MainActor () async -> Void)?
    #endif
    #if DEBUG
    /// The sample notes' reminders, shown but never scheduled: a run on the sample notes leaves no notification behind.
    @ObservationIgnored var unscheduledReminders = Set<UUID>()
    #endif

    #if os(iOS)
    /// Search on iPhone and iPad: one field is out at a time. The Mac searches in ⌘K.
    @ObservationIgnored lazy var searchSession = SearchSession(workspace: self)
    #endif
    /// Reads the text in pictures, scans and drawings for search.
    @ObservationIgnored lazy var recognizer = TextRecognizer(index: index)
    /// ⌘K, over the window.
    var palette: PaletteMode?
    /// What ⌘K finds.
    @ObservationIgnored lazy var paletteSearch = SearchSession(workspace: self)
    /// A PDF opened from search, with the words to show in it.
    private(set) var pdfFind: (url: URL, find: PDFFind)?
    /// Where to take a note opened from search once its text is there.
    @ObservationIgnored private var pendingPlace: (url: URL, place: NotePlace)?
    var columnVisibility: NavigationSplitViewVisibility = .all
    var isSidebarVisible: Bool {
        get { columnVisibility != .detailOnly }
        set { columnVisibility = newValue ? .all : .detailOnly }
    }
    #if os(iOS)
    /// The iPad's sidebar was put away for want of room, so it comes back once the window is wide again, also after the
    /// window was as narrow as a phone and showed the iPhone's screens.
    @ObservationIgnored var sidebarHiddenForWidth = false
    #endif
    /// The outline of the open note, on the right. On the iPad it starts hidden, leaving the note the room.
    var isOutlineVisible = UserDefaults.standard.object(forKey: "showsOutline") as? Bool ?? Workspace.showsOutlineAtFirst {
        didSet { UserDefaults.standard.set(isOutlineVisible, forKey: "showsOutline") }
    }
    /// The outline as the window shows it: To-dos has none, so the inspector makes way for it and comes back with the
    /// next note.
    var showsOutline: Bool {
        get { isOutlineVisible && !showsTodos && !showsFavorites }
        set { if !showsTodos, !showsFavorites { isOutlineVisible = newValue } }
    }
    #if os(macOS)
    /// The month beside To-dos on the Mac (`CalendarPanel`), shown and hidden on its own: closed at first, so To-dos
    /// looks as it always has until the month is asked for, and then kept open or closed as it was left.
    var isTodosCalendarVisible = UserDefaults.standard.bool(forKey: "showsTodosCalendar") {
        didSet { UserDefaults.standard.set(isTodosCalendarVisible, forKey: "showsTodosCalendar") }
    }
    /// The Mac's inspector as the window shows it: the note's outline, or on To-dos the month. Favorites has neither.
    var showsInspector: Bool {
        get { showsTodos ? isTodosCalendarVisible : showsOutline }
        set { if showsTodos { isTodosCalendarVisible = newValue } else { showsOutline = newValue } }
    }
    /// What ⌃⌘I, the View menu, ⌘K and the inspector's button do: the month on To-dos, the outline anywhere else.
    func toggleInspector() {
        withAnimation(Theme.spring) {
            if showsTodos { isTodosCalendarVisible.toggle() } else { isOutlineVisible.toggle() }
        }
    }
    /// The inspector's name in the View menu, ⌘K and its button: Show or Hide, Outline or Calendar.
    var inspectorTitle: String {
        if showsTodos { return isTodosCalendarVisible ? "Hide Calendar" : "Show Calendar" }
        return isOutlineVisible ? "Hide Outline" : "Show Outline"
    }
    var inspectorSymbol: String { showsTodos ? "calendar" : "sidebar.right" }
    /// The button's tooltip, in the sentence case of the other tooltips: "Show calendar (⌃⌘I)".
    var inspectorHelp: String {
        let showing = showsTodos ? isTodosCalendarVisible : isOutlineVisible
        return "\(showing ? "Hide" : "Show") \(showsTodos ? "calendar" : "outline") (⌃⌘I)"
    }

    private static let showsOutlineAtFirst = true
    #else
    private static let showsOutlineAtFirst = false
    #endif

    /// The open note's headings and length, and where in it you are.
    private(set) var outline: [OutlineHeading] = []
    private(set) var stats = NoteStats()
    private(set) var currentHeading: Int?
    /// True once the note's title has scrolled up under the toolbar, which then shows it.
    private(set) var isTitleScrolledAway = false
    /// The note is in drawing mode: the pencil in the toolbar is on and the drawing tools are out.
    private(set) var isDrawing = false
    /// While drawing: whether Undo and Redo have strokes to take back or bring again.
    private(set) var canUndoDrawing = false
    private(set) var canRedoDrawing = false
    /// The folder selected in the sidebar, where ⌘N puts a note when no note is open.
    var selectedFolder: URL?
    /// Locations given on the command line for this run only (tests, the demo library).
    @ObservationIgnored private(set) var temporaryLocations = false
    /// Plain bookmarks to each location's folders, made when it was last looked at, for Quick Look (QuickLookAccess).
    @ObservationIgnored private var quickLookFolders: [UUID: [String: Data]] = [:]
    @ObservationIgnored private(set) var isStarted = false
    /// Brings the main window up (set by the window, which SwiftUI opens).
    @ObservationIgnored var showWindow: (() -> Void)?
    /// The PDF drawn on, while the pencil above it is on.
    var drawsOnPDF: URL?

    #if os(macOS)
    /// The PDF in the main window, which Format › Highlight highlights in.
    @ObservationIgnored weak var shownPDF: NotebookPDFView?
    /// Text is selected in it, to highlight.
    var canHighlightPDF = false
    /// The main window is open: it can be closed while Notebook keeps running. Open until it says it closed: at launch
    /// it is on its way, and tests have a window of their own.
    var isMainWindowOpen = true
    /// Commands for the main window given while it was closed (⌘N, ⌘K): they run once it is there again.
    @ObservationIgnored private var waitingForWindow: [() -> Void] = []
    /// The note in its own window that you are working in, for Revert To; nil while it's the main window.
    var keyFileNote: NoteDocument?
    @ObservationIgnored weak var keyFileWindow: FileWindowController?
    /// Another window, such as Settings, is the one you are working in: the File and Edit menus have no note there.
    var isOtherWindowInFront = false
    @ObservationIgnored weak var sidebar: SidebarController?
    /// Remind Me… while it is open, so another one takes its place.
    @ObservationIgnored weak var reminderPopover: NSPopover?
    /// Customize Folder… while it is open, the same.
    @ObservationIgnored weak var folderIconPopover: NSPopover?
    #else
    /// Counts changes to the folders that have been read, so the lists showing them read them again.
    private(set) var treeVersion = 0
    /// A folder to show, opened from search or a link: the iPhone goes into it, the iPad's sidebar opens down to it.
    private(set) var folderRequest: (url: URL, id: UUID)?
    /// A file or folder to show in the sidebar, and to select there.
    private(set) var revealRequest: (url: URL, select: Bool, id: UUID)?
    /// A new folder to name, or a file to rename, asked for in an alert.
    var renaming: URL?
    /// The PDF drawn on, while the pen above it is on: its pages, for the Page menu.
    let pdfEditing = PDFEditing()
    /// A new note made a moment ago with nothing in it yet, which can still become the other kind (`switchNewNote`).
    var freshNote: URL?
    /// The new note being switched for one of the other kind: it goes, whatever Settings say about empty new notes.
    @ObservationIgnored var switchingFrom: URL?
    /// The iPhone shows the next file opened in place of the one on its screen, as for a new note switched.
    @ObservationIgnored var replacesScreen = false
    /// The file shown in Quick Look over everything.
    var quickLookURL: URL?
    /// Something that couldn't be done, for an alert.
    var problem: Problem?
    #if os(iOS)
    /// Notes left that couldn't be written, for alerts one after another: kept in Notebook's folder, or asking what to
    /// do (`Workspace+UnsavedNotes`).
    var unsavedReports: [UnsavedReport] = []
    #endif
    /// Counts Search (⌥⌘F), which puts the caret in the search field.
    var searchRequest = 0
    #if os(iOS)
    /// Counts the times ⌘K asked for Settings and Open Folder, and ⌘K or the menu bar for New Folder, which the screens
    /// show.
    var settingsRequest = 0
    var locationRequest = 0
    var newFolderRequest = 0
    /// The window is as narrow as a phone and shows the iPhone's screens, which have no sidebar or outline to show.
    var showsPhoneScreens = false
    /// The folder Import from Apple Notes puts the notes in, while the Files app's picker asks for them.
    var appleNotesImportFolder: URL?
    #endif
    /// The files to delete once you said so, notes with something in them, and where there is no Recently Deleted to
    /// put them in, for good: asked about one at a time.
    var deleteQuestions = DeleteQuestions()
    /// The file asked about now.
    var deleting: URL? { deleteQuestions.asking }
    /// A note to set a reminder for, in a sheet.
    var reminderRequest: ReminderRequest?
    /// A to-do to set a reminder for, in a sheet.
    var todoReminderRequest: TodoReference?
    /// A to-do whose date or place to change, in a sheet, as from its pill in a note.
    var todoPickRequest: TodoPickRequest?
    /// A folder to customize, in a sheet.
    var folderIconRequest: FolderIconRequest?
    /// A file or folder to move, in the sheet that asks where to.
    var moving: MovingFile?
    /// The open note's earlier versions, in the Version History sheet.
    var versionBrowser: VersionBrowser?
    /// What each note looked like when you went on from it, shown while the screen of the note you go on to slides
    /// over it, and while you swipe back to it. There is only one editor, and it is on the screen in front.
    @ObservationIgnored var pageSnapshots: [URL: UIView] = [:]
    /// True while the keyboard is up for the note or its title.
    private(set) var isEditing = false
    #endif
    /// The file Copy File copied a moment ago, which a capsule over the window says: observed on its own, as the
    /// capsule is all that shows it.
    @ObservationIgnored let copied = CopiedNotice()
    /// The last file or folder renamed or moved, so screens showing it follow it to its new place.
    private(set) var relocation: (from: URL, to: URL, id: UUID)?
    @ObservationIgnored private var watcher: FileWatcher?
    /// Reads folders off the main thread.
    @ObservationIgnored let reader = FolderReader()
    /// Counts the lookups of the locations (`survey`), and what waits until the newest is done.
    @ObservationIgnored private var surveys = 0
    @ObservationIgnored private var surveysDone = 0
    @ObservationIgnored private var afterSurvey: [() -> Void] = []
    /// The lookup that follows the locations' bookmarks, which finds where they moved, until it is applied: what waits
    /// on the lookups waits on it too, also when a later one, for a location added meanwhile, is done first.
    @ObservationIgnored private var bookmarkSurvey: Int?
    #if DEBUG
    /// Tests: the lookup with the bookmarks takes this much longer, as it can with many locations.
    nonisolated(unsafe) static var bookmarkLookupDelay: TimeInterval = 0
    #endif
    #if os(iOS)
    /// The first launch of a version that keeps where the app's Documents folder is: a location the survey finds moved
    /// says where it was before.
    @ObservationIgnored private var learnsFormerDocuments = false
    #endif
    /// The file to show in the sidebar once the folders down to it have been read.
    @ObservationIgnored private var revealing: URL?
    @ObservationIgnored private var pendingFolders = Set<String>()
    @ObservationIgnored private var refreshScheduled = false
    /// `.assets` files the open note used, so the ones it drops can go to the Trash when you leave it.
    @ObservationIgnored private var assetsInUse = Set<String>()
    /// Saved as the app quits: asking the app to quit, and then quitting, both say so.
    @ObservationIgnored private(set) var hasQuit = false
    /// Every folder Move To offers, in order (`prepareMoveFolders`).
    @ObservationIgnored private var moveFolders: MoveFolders?
    @ObservationIgnored private var preparingMoveFolders: MoveFolders.Key?
    /// Counts the times Move To's folders were sorted again in the background, for the menus that show them.
    private var moveFoldersVersion = 0
    /// The last change to files asked for, which the next one waits for (`changeFiles`), and how many are under way.
    @ObservationIgnored private var lastChange: Task<Void, Never>?
    @ObservationIgnored private var changesUnderWay = 0
    /// Files renamed or moved while changes were under way, for those asked for meanwhile to find them.
    @ObservationIgnored private var relocations: [(from: URL, to: URL)] = []
    /// Files renamed or moved a moment ago, which the index may not have read again yet: links are worked out with
    /// them where they went (`linkSnapshot`).
    @ObservationIgnored var recentMoves: [(move: LinkUpdate.Move, date: Date)] = []
    /// The text Notebook gave notes a moment ago when links in them followed a file, by their paths, for the index to
    /// catch up with the same way.
    @ObservationIgnored var recentLinkTexts: [String: (text: String, date: Date)] = [:]
    /// The last rewriting of links after a rename or move, which the next one waits for (`followLinks`).
    @ObservationIgnored var lastLinkChange: Task<Void, Never>?
    /// The names files get while they are renamed, by path: shown until the rename is done, so a row never shows the
    /// old name again in between.
    private(set) var newNames: [String: String] = [:]
    /// Files on their way to the Trash, by path: gone from the lists on iPhone and iPad as soon as you ask, with the
    /// swipe or the menu that asked, as in Notes, rather than once the disk has done it. Counted, as the same file can
    /// be asked to go twice.
    private(set) var leaving: [String: Int] = [:]
    /// Files Notebook put in the Trash or deleted, by path, which search may still find until it has read their
    /// folders again.
    @ObservationIgnored var thrownAwayPaths = Set<String>()
    /// The changes to files Undo and Redo would take next, in order (`Workspace+Undo`).
    @ObservationIgnored let fileUndoLog = FileUndoLog()
    /// Where those changes are kept without a window to keep them (tests).
    @ObservationIgnored lazy var ownUndoManager = UndoManager()
    /// The new note that is open, made a moment ago: left empty, it goes away, and so does its New Note in Undo.
    @ObservationIgnored weak var newNoteChange: FileChange?
    /// The notes being looked at or asked about before they go to the Trash, by path.
    @ObservationIgnored var askingBeforeTrashing = Set<String>()
    #if os(iOS)
    /// What Notebook knew about files it couldn't put in the Trash, before it closed them, by path: for deleting them
    /// for good.
    @ObservationIgnored var rememberedForDeleting: [String: FileChange.Remembered] = [:]
    /// What takes the focus after a change to files, for Shake to Undo and ⌘Z to reach it (`FileUndoFocus`).
    @ObservationIgnored weak var fileUndoView: FileUndoView?
    #endif

    public override init() {
        super.init()
        editor.delegate = self
        index.onBuilt = { [weak self] in
            self?.refreshLinks()
            // Notes moved in the Finder can be found by their names now.
            self?.scheduleReminders()
            self?.indexChanged()
            self?.spotlight?.setNeedsUpdate()
        }
        index.onFoldersChanged = { [weak self] in self?.prepareMoveFolders() }
        index.onChanged = { [weak self] in
            self?.indexChanged()
            self?.spotlight?.setNeedsUpdate()
        }
        todos.onChange = { [weak self] in self?.todosChanged() }
        looseTodos.onRead = { [weak self] in self?.todos.update(loose: $0) }
        looseTodos.onUnread = { [weak self] in self?.todos.looseUnread() }
        index.onRefreshed = { [weak self] in self?.refreshLinks() }
        index.onIndexed = { [weak self] entries in self?.recognizer.consider(entries) }
        #if os(macOS)
        pages.workspace = self
        #else
        editor.undoStack.files = fileUndoLog
        #endif
    }

    /// Search knows other notes now: links to them show as links, in this window and in notes open on their own.
    private func refreshLinks() {
        editor.refreshLinks(changed: [])
        #if os(macOS)
        FileWindows.shared.refreshLinks(changed: [])
        #endif
    }

    // MARK: - Starting

    /// Reads the locations, once: when the window first appears, or before that when a folder is opened from the Dock.
    public func start() {
        guard !isStarted else { return }
        isStarted = true
        #if os(macOS)
        MoveToSubmenu.fillSwiftUIMenus(for: self)
        #else
        Task.detached(priority: .utility) { FileOperations.emptyDeleted() }
        #endif
        #if DEBUG
        // The welcome screen, for screenshots, without touching the locations you added.
        if UserDefaults.standard.bool(forKey: "NotebookWelcome") {
            temporaryLocations = true
            return
        }
        #endif
        favorites = UserDefaults.standard.stringArray(forKey: "favorites") ?? []
        recents = UserDefaults.standard.stringArray(forKey: "recents") ?? []
        recentCards = recents
        chosenDefaultFolder = UserDefaults.standard.string(forKey: "defaultFolder")
        if let path = UserDefaults.standard.string(forKey: "NotebookLibrary") {
            // A folder given on the command line (tests, screenshots): used for this run, not remembered.
            temporaryLocations = true
            let url = URL(fileURLWithPath: (path as NSString).expandingTildeInPath, isDirectory: true).standardizedFileURL
            // Its notes' earlier versions stay with it on this device, apart from those of your own notes.
            if let store = SearchIndex.storeURL(library: url.path, name: "History", in: .cachesDirectory) {
                NoteHistory.shared.keepOnDevice(in: store.appendingPathComponent("History.noindex", isDirectory: true))
            }
            // So do its to-dos in no note, and what was typed in its notes that couldn't be written.
            if let store = SearchIndex.storeURL(library: url.path, name: "To-dos", in: .cachesDirectory) {
                looseTodos.keepOnDevice(in: store.appendingPathComponent("To-dos.noindex", isDirectory: true))
            }
            if let store = SearchIndex.storeURL(library: url.path, name: "Unsaved Notes", in: .applicationSupportDirectory) {
                UnsavedNotes.keep(in: store)
            }
            #if DEBUG
            if UserDefaults.standard.bool(forKey: "NotebookDemo"), DemoLibrary.create(at: url) {
                // Versions of earlier sample notes at the same place go with them.
                NoteHistory.shared.forget(url)
                DemoLibrary.keepVersions(at: url)
                if let store = SearchIndex.storeURL(library: url.path, name: "To-dos", in: .cachesDirectory) {
                    DemoLibrary.createLooseTodos(in: store.appendingPathComponent("To-dos.noindex", isDirectory: true))
                }
            }
            // YES: next to the library; a path: there, such as On My iPhone for the UI tests.
            if let export = UserDefaults.standard.string(forKey: "NotebookDemoExport"), export != "NO" {
                let path = (export as NSString).expandingTildeInPath
                DemoLibrary.createAppleNotesExport(at: path.hasPrefix("/") ? URL(fileURLWithPath: path, isDirectory: true)
                                                   : url.deletingLastPathComponent().appendingPathComponent("From Notes", isDirectory: true))
            }
            #endif
            locations = [Location(id: Location.id(for: url.path), name: UserDefaults.standard.string(forKey: "NotebookLibraryName") ?? url.lastPathComponent, path: url.path, bookmark: nil)]
            favorites = []
            recents = []
            recentCards = []
            chosenDefaultFolder = nil
        } else {
            locations = LocationStore.load()
            keptFiles = KeptFileStore.load()
            hidden = HiddenFolders()
            reminders = Reminders()
            // Your own notes: the days you use Notebook on count towards asking for a rating.
            if !ProcessInfo.isTesting { AppReview.shared.start() }
            #if os(iOS)
            followMovedFolder()
            #endif
            // Versions a year old go, also those of notes not written in since, and those of notes gone from the
            // locations go to the History's Trash; not while the app is starting.
            DispatchQueue.main.asyncAfter(deadline: .now() + 30) { [weak self] in
                NoteHistory.shared.tidyUp(notesIn: self?.locations.map(\.url) ?? [])
            }
        }
        // What the History does by itself, as it sets aside copies a new note isn't to have, says which device did it.
        _ = NoteHistory.thisDevice
        #if DEBUG
        if temporaryLocations, UserDefaults.standard.bool(forKey: "NotebookDemo"), let library = locations.first {
            for path in DemoLibrary.hiddenFolders { hidden.set(hiddenKey(for: library.url.appendingPathComponent(path)), hidden: true) }
            for (path, date) in DemoLibrary.reminders() {
                unscheduledReminders.insert(reminders.set(note: hiddenKey(for: library.url.appendingPathComponent(path)), date: date).id)
            }
        }
        #endif
        // The index kept from the last run is read while the locations are looked up, for search to have it all at once.
        index.storeURL = SearchIndex.storeURL(library: temporaryLocations ? locations.first?.url.path : nil)
        index.loadKept(for: locations)
        startSpotlight()
        todos.waitsForLoose = true
        looseTodos.start()
        hidden.onChange = { [weak self] in self?.hiddenFoldersChanged() }
        reminders.onChange = { [weak self] in self?.remindersChanged() }
        readTextInPictures(NotebookSettings.shared.readsTextInPictures)
        watchForDueReminders()
        tellAboutUnsavedNotes()
        let last = temporaryLocations ? nil : UserDefaults.standard.string(forKey: "lastOpened").map(Self.rerooted)
        locationsChanged(resolving: true, reading: last.map { [$0] } ?? [])
        // A kept file opens once its bookmark has given access to it again (`resolveKeptFiles`).
        let keptLast = last.map { URL(fileURLWithPath: $0) }.flatMap { isKept($0) ? $0 : nil }
        resolveKeptFiles(thenOpen: keptLast)
        if keptLast != nil {
            return
        } else if let last, FileManager.default.fileExists(atPath: last) {
            open(URL(fileURLWithPath: last))
        } else if let last {
            #if os(iOS)
            // Updated from a version that didn't keep where the app's folder was: the survey finds out, from a location
            // in it, and the note opens then, unless you opened another.
            whenSurveyed { [weak self] in
                guard let self, currentURL == nil else { return }
                let moved = Self.rerooted(last)
                if moved != last, FileManager.default.fileExists(atPath: moved) { open(URL(fileURLWithPath: moved)) }
            }
            #endif
        }
    }

    /// Shows the locations at once, by name and with the files already read, and looks at them again off the main
    /// thread (`survey`).
    private func locationsChanged(resolving: Bool = false, reading files: [String] = [], new: UUID? = nil) {
        var fresh: [UUID: FileNode] = [:]
        for location in locations {
            fresh[location.id] = roots[location.id] ?? FileNode(url: location.url, kind: .folder, parent: nil)
        }
        roots = fresh
        // First, so the sidebar doesn't read a new location's top itself, without its linked folders.
        survey(resolving: resolving, reading: files, new: new)
        sidebarReloadAll()
    }

    /// Looks at every location off the main thread: where a saved one is now (`resolving`), its bookmark if it is
    /// `new`, iCloud Drive's linked folders, and the files at its top, with the folders that were open and those down
    /// to `files` for a location not read yet. Then shows it all at once, starts watching and builds the index. Reading
    /// folders meanwhile waits for it, so nothing is read twice or without its linked folders.
    private func survey(resolving: Bool, reading files: [String], new: UUID?) {
        surveys += 1
        let count = surveys
        if resolving { bookmarkSurvey = count }
        var folders = UserDefaults.standard.stringArray(forKey: "expandedFolders") ?? []
        for file in files {
            var folder = URL(fileURLWithPath: file).deletingLastPathComponent()
            while folder.pathComponents.count > 1 {
                folders.append(folder.path)
                folder = folder.deletingLastPathComponent()
            }
        }
        let jobs = locations.map { location in
            LocationSurvey.Job(id: location.id, url: location.url, bookmark: resolving ? location.bookmark : nil, isNew: location.id == new,
                               hasBookmark: location.bookmark != nil, linked: location.linked, isRead: roots[location.id]?.hasLoadedChildren ?? false, folders: folders)
        }
        #if DEBUG
        let delay = resolving ? Self.bookmarkLookupDelay : 0
        #endif
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            #if DEBUG
            if delay > 0 { Thread.sleep(forTimeInterval: delay) }
            #endif
            let surveys = jobs.map(LocationSurvey.run)
            DispatchQueue.main.async {
                MainActor.assumeIsolated { self?.surveyed(surveys, count: count) }
            }
        }
    }

    private func surveyed(_ surveys: [LocationSurvey], count: Int) {
        var changed: [FileNode] = []
        var reloadsAll = false
        var saves = false
        for survey in surveys {
            guard let index = locations.firstIndex(where: { $0.id == survey.id }) else { continue }
            if survey.url.path != locations[index].path {
                #if os(iOS)
                // In the app's Documents folder, which the update from a version that didn't keep where it was moved.
                if learnsFormerDocuments, let former = Self.movedByUpdate(locations[index].path, to: survey.url.path, documents: Self.documentsPath) {
                    follow(movedDocuments: former)
                }
                #endif
                // Moved since last time: the bookmark found it.
                locations[index].path = survey.url.path
                roots[survey.id] = FileNode(url: locations[index].url, kind: .folder, parent: nil)
                reloadsAll = true
                saves = true
            }
            if let bookmark = survey.bookmark {
                locations[index].bookmark = bookmark
                saves = true
            }
            // On My iPhone is known by its bookmark, which a new location has only now.
            if let name = Location.placeName(for: locations[index].url, bookmark: locations[index].bookmark, among: locations) ?? survey.name,
               name != locations[index].name {
                locations[index].name = name
                saves = true
                reloadsAll = true
            }
            locations[index].linked = survey.linked
            quickLookFolders[survey.id] = survey.quickLook
            if let unreadable = survey.isUnreadable, unreadable != unreadableLocations.contains(survey.id) {
                if unreadable { unreadableLocations.insert(survey.id) } else { unreadableLocations.remove(survey.id) }
            }
            if survey.isFile, reportedFiles.insert(survey.id).inserted { reportInFront(unreadable(locations[index])) }
            guard let root = roots[survey.id] else { continue }
            root.linked = survey.linked
            if let top = survey.top, root.apply(top) { changed.append(root) }
            for folder in survey.folders {
                if let node = node(for: URL(fileURLWithPath: folder.path), reading: false), node.isFolder, node.apply(folder.listing) {
                    changed.append(node)
                }
            }
        }
        // On My iPhone itself, known only now, renames Notebook's own folder, another location.
        if nameLocations() {
            saves = true
            reloadsAll = true
        }
        if saves, !temporaryLocations { LocationStore.save(locations) }
        keepForQuickLook()
        // An older lookup's files are as good as any, but only the newest knows every location, and only the one with the
        // bookmarks where they moved.
        surveysDone = max(surveysDone, count)
        let followedBookmarks = count == bookmarkSurvey
        if followedBookmarks { bookmarkSurvey = nil }
        if reloadsAll { sidebarReloadAll() } else if !changed.isEmpty { sidebarReload(changed) }
        guard count == self.surveys || followedBookmarks, !isSurveying else { return }
        watcher = FileWatcher(paths: locations.flatMap { $0.folders.map(\.url.path) }) { [weak self] paths in
            MainActor.assumeIsolated { self?.filesChanged(paths) }
        }
        updateHiddenPaths()
        index.rebuild(locations, files: indexedKeptFiles)
        scheduleReminders()
        #if os(iOS)
        if learnsFormerDocuments {
            // Known from now on, also if no location said where it was before.
            learnsFormerDocuments = false
            UserDefaults.standard.set(Self.documentsPath, forKey: "documentsFolder")
        }
        #endif
        let waiting = afterSurvey
        afterSurvey = []
        waiting.forEach { $0() }
    }

    /// True while the locations are being looked up (`survey`).
    var isSurveying: Bool { surveysDone < surveys || bookmarkSurvey != nil }

    /// Does something once the locations have been looked up, with iCloud Drive's linked folders: at once if they have.
    func whenSurveyed(_ action: @escaping () -> Void) {
        if isSurveying { afterSurvey.append(action) } else { action() }
    }

    /// True once they have been, and their tops read.
    var hasReadLocations: Bool { surveysDone > 0 && !isSurveying }

    /// Adds a folder to the sidebar at once, by its name; its files show a moment later, read off the main thread
    /// like everything inside it, so even all of iCloud Drive never makes you wait. `bookmark` is one made from the URL
    /// the folder picker gave (`addChosenFolder`).
    public func addLocation(_ url: URL, bookmark: Data? = nil) {
        let url = url.standardizedFileURL
        guard !locations.contains(where: { $0.path == url.path }) else { return }
        let location = LocationStore.make(for: url, bookmark: bookmark, besides: locations)
        locations.append(location)
        nameLocations()
        if !temporaryLocations { LocationStore.save(locations) }
        locationsChanged(new: location.id)
        #if os(macOS)
        // At the end of a long sidebar it would be out of sight: once its files show, it scrolls into view.
        reveal(url, select: false)
        #endif
    }

    /// A folder chosen in the Files app's folder picker, added once it is known to be a folder on disk. One from an app
    /// that gives other apps no folders (`Location.found`) would show as a folder that stays empty: it isn't added, and
    /// an alert says why. Looked at off the main thread, as a file provider can take a moment; `done` says whether it
    /// was added, for tests.
    ///
    /// The access the picker gives comes with the URL it hands over, and only that URL can start it: it starts here and
    /// stays on, and the bookmark for the next runs is made from that URL while it is on. A URL made from it later
    /// (`standardizedFileURL`, the location's path) gets no access once this one has stopped, and every folder chosen
    /// on iPhone and iPad showed empty (#404). A folder in the sidebar already gets the new access and bookmark: this
    /// is also how one Notebook can't read is chosen again (`chooseAgain`).
    func addChosenFolder(_ url: URL, then done: ((Bool) -> Void)? = nil) {
        Task {
            let (found, bookmark) = await Task.detached(priority: .userInitiated) { () -> (Location.Found, Data?) in
                let accessing = LocationStore.keepAccess(through: url)
                let found = Location.found(at: url)
                guard found == .folder else {
                    if accessing { url.stopAccessingSecurityScopedResource() }
                    return (found, nil)
                }
                return (found, LocationStore.bookmark(for: url).bookmark)
            }.value
            if found == .nothing {
                reportUnavailable(url.lastPathComponent)
            } else if found != .folder {
                reportNoFolder(url.lastPathComponent)
            } else if let shown = locations.first(where: { $0.path == url.standardizedFileURL.path }) {
                renewAccess(to: shown.id, bookmark: bookmark)
            } else {
                addLocation(url, bookmark: bookmark)
            }
            done?(found == .folder)
        }
    }

    /// A location's folder chosen again: its new bookmark replaces the old one, which may carry no access, and its files
    /// are read again with the access it has now.
    private func renewAccess(to id: UUID, bookmark: Data?) {
        guard let index = locations.firstIndex(where: { $0.id == id }) else { return }
        if let bookmark {
            locations[index].bookmark = bookmark
            if !temporaryLocations { LocationStore.save(locations) }
        }
        unreadableLocations.remove(id)
        // Read anew, the folders in it too: what was read without access holds nothing.
        roots[id] = nil
        locationsChanged()
    }

    /// Whether a location's folder is there but can't be read, for lists that say so instead of "Empty".
    func isUnreadable(_ location: Location) -> Bool {
        unreadableLocations.contains(location.id)
    }

    #if os(iOS)
    /// Opens the folder picker at a location Notebook can't read, to give it access again: choosing the folder there
    /// (Open) renews its bookmark (`addChosenFolder`). Choosing another folder adds that one.
    func chooseAgain(_ location: Location) {
        Task {
            guard let chosen = await FolderAccess.pickFolder(at: location.url) else { return }
            addChosenFolder(chosen)
        }
    }
    #endif

    /// Says why a folder from another app can't be shown: that app gave Notebook no folder for it.
    private func reportNoFolder(_ name: String) {
        #if os(macOS)
        let device = "on this Mac"
        #else
        let device = Location.onDeviceName
        #endif
        reportInFront("Notebook can’t open “\(name)”.", Self.noFolderReason + " Choose a folder in iCloud Drive or \(device) instead."
                      + Self.singleFilesHint)
    }

    /// Says that what was chosen isn't there to open: deleted or moved meanwhile, or in an app that wants you to sign
    /// in first. Not the reason above, which would send you to another app for nothing.
    private func reportUnavailable(_ name: String) {
        reportInFront("Notebook can’t open “\(name)”.", "It isn’t there any more, or the app it is in needs you to sign in first. "
                      + "Check it in the Files app, then choose it again.")
    }

    /// The same for a location in the sidebar from before Notebook looked, with a button that takes it out of the
    /// sidebar there and then, rather than sending you to its menu.
    func unreadable(_ location: Location) -> Problem {
        Problem(title: "Notebook can’t read “\(location.name)”.", message: Self.noFolderReason + " Removing it from the sidebar deletes nothing."
                + Self.singleFilesHint, removableLocation: location.id)
    }

    private static let noFolderReason = "The app it comes from gives other apps only single files, not folders, so Notebook can’t "
        + "see what’s in it. Nextcloud is one of these apps."

    /// What such an app does give: its files, which Open File keeps on their own (`Workspace+KeptFiles`).
    #if os(iOS)
    private static let singleFilesHint = " To keep its notes in Notebook one by one, use Open File."
    #else
    private static let singleFilesHint = ""
    #endif

    /// Of folders dragged onto the sidebar, the ones it could add: folders it doesn't show yet. Nil when the drag
    /// has anything else in it, such as a file or a folder already in a location.
    func newLocations(in urls: [URL]) -> [URL]? {
        let urls = urls.map(\.standardizedFileURL)
        let fresh = urls.filter { url in
            var isDirectory: ObjCBool = false
            return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue
                && !isPackage(url) && location(containing: url) == nil
        }
        return !fresh.isEmpty && fresh.count == urls.count ? fresh : nil
    }

    /// Folders dropped on the sidebar, each a location of its own, as folders dropped in the Finder's sidebar are.
    @discardableResult
    func addLocations(_ urls: [URL]) -> Bool {
        guard let fresh = newLocations(in: urls) else { return false }
        fresh.forEach { addLocation($0) }
        return true
    }

    /// Names the folders that are places of their own again, as `Location.placeName` names them by the others: a
    /// location added or removed can rename another. True when a name changed.
    @discardableResult
    private func nameLocations() -> Bool {
        var changed = false
        for index in locations.indices {
            guard let name = Location.placeName(for: locations[index].url, bookmark: locations[index].bookmark, among: locations),
                  name != locations[index].name else { continue }
            locations[index].name = name
            changed = true
        }
        return changed
    }

    public func removeLocation(_ id: UUID) {
        locations.removeAll { $0.id == id }
        unreadableLocations.remove(id)
        nameLocations()
        if !temporaryLocations { LocationStore.save(locations) }
        // Quick Look no longer reads next to its notes.
        quickLookFolders[id] = nil
        keepForQuickLook()
        locationsChanged()
        // Its notes leave the widgets, and Edit Widget.
        publishWidgetNotes()
    }

    /// Keeps the bookmarks to every location's folders for Quick Look in the App Group, on the Mac (QuickLookAccess).
    private func keepForQuickLook() {
        #if os(macOS)
        QuickLookAccess.keep(quickLookFolders.values.reduce(into: [:]) { $0.merge($1) { kept, _ in kept } }, in: NotebookSettings.groupDefaults)
        #endif
    }

    #if os(macOS)
    /// Asks for iCloud Drive (or another folder) and adds it.
    public func chooseLocation(iCloud: Bool) {
        let start = iCloud ? URL(fileURLWithPath: Location.iCloudDrivePath, isDirectory: true) : FileManager.default.homeDirectoryForCurrentUser
        guard let url = LocationStore.choose(startingIn: start, message: iCloud ? "Click Open to show iCloud Drive in Notebook." : nil) else { return }
        addLocation(url)
    }

    /// Asks where to put the sample notes, since the sandbox writes only where you chose, and makes them there.
    func chooseSampleNotesFolder() {
        guard let url = LocationStore.choose(startingIn: FileManager.default.homeDirectoryForCurrentUser,
                                             message: "Choose where to put the sample notes. Notebook makes a folder Sample Notes there.",
                                             prompt: "Make Sample Notes") else { return }
        addSampleNotes(in: url)
    }
    #endif

    /// Try Sample Notes: made-up notes, pictures, a drawing and PDFs in a new folder Sample Notes in `folder`, which
    /// becomes a location of its own. They are written off the main thread and show once they are there.
    func addSampleNotes(in folder: URL) {
        let url = folder.appendingPathComponent("Sample Notes", isDirectory: true)
        Task {
            let made = await Task.detached(priority: .userInitiated) { DemoLibrary.create(at: url) }.value
            if made { DemoLibrary.keepVersions(at: url) }
            addLocation(url)
        }
    }

    /// A folder from File › Open or the Dock icon: shown where it is in the sidebar, or added as a location of its own
    /// (iCloud Drive, say) when no location has it yet.
    public func openFolder(_ url: URL) {
        start()
        let url = url.standardizedFileURL
        if location(containing: url) == nil { addLocation(url) }
        showWindow?()
        isSidebarVisible = true
        open(url)
    }

    func root(for location: Location) -> FileNode? { roots[location.id] }

    func location(containing url: URL) -> Location? {
        locations.first { $0.contains(url) }
    }

    /// iCloud Drive's Desktop and the like: shown in a location, but not to be renamed, moved or thrown away from it.
    func isLinkedFolder(_ url: URL) -> Bool {
        locations.contains { $0.isLinkedFolder(url) }
    }

    /// A folder's name as the sidebar shows it: a location's, a linked folder's, or the folder's own.
    func folderName(_ url: URL) -> String {
        if let location = locations.first(where: { FileNode.samePath($0.url, url.standardizedFileURL) }) { return location.name }
        if let linked = locations.lazy.flatMap(\.linked).first(where: { FileNode.samePath($0.url, url.standardizedFileURL) }) { return linked.name }
        return url.lastPathComponent
    }

    /// The nodes from a location's top down to a file, as far as they go: reading folders on the way, or with
    /// `reading` false only through folders already read. `complete` says whether they reach the file.
    func nodes(to url: URL, reading: Bool = true) -> (location: Location, nodes: [FileNode], complete: Bool)? {
        let path = url.standardizedFileURL.path
        guard let location = location(containing: url), let root = roots[location.id], let folder = location.folder(containing: path) else { return nil }
        var nodes = [root]
        func children(of node: FileNode) -> [FileNode] {
            reading || node.hasLoadedChildren ? node.loadedChildren() : []
        }
        if let linked = folder.linked {
            guard let top = children(of: root).first(where: { $0.isLinked && $0.url.path == linked.url.path }) else { return (location, nodes, false) }
            nodes.append(top)
        }
        for component in path.dropFirst(folder.url.path.count).split(separator: "/") {
            guard let next = children(of: nodes[nodes.count - 1]).first(where: { !$0.isLinked && $0.url.lastPathComponent == component }) else {
                return (location, nodes, false)
            }
            nodes.append(next)
        }
        return (location, nodes, true)
    }

    /// The node for a file: reading folders on the way to it, or with `reading` false only if they have been read.
    func node(for url: URL, reading: Bool = true) -> FileNode? {
        guard let found = nodes(to: url, reading: reading), found.complete else { return nil }
        return found.nodes.last
    }

    /// The folders from a location's top down to the one a file is in, worked out from its address alone.
    func folders(to url: URL) -> (location: Location, folders: [URL])? {
        let path = url.standardizedFileURL.path
        guard let location = location(containing: url), let folder = location.folder(containing: path) else { return nil }
        guard path != location.url.path else { return (location, []) }
        var folders = [location.url]
        if folder.linked != nil, path != folder.url.path { folders.append(folder.url) }
        var current = folder.url
        for component in path.dropFirst(folder.url.path.count).split(separator: "/").dropLast() {
            current = current.appendingPathComponent(String(component), isDirectory: true)
            folders.append(current)
        }
        return (location, folders)
    }

    // MARK: - Reading folders

    /// Reads folders off the main thread and shows what they hold: those not read yet, or with `again` (files changed
    /// in them) all of them. A folder already waiting to be read ahead of time is read next instead.
    func read(_ nodes: [FileNode], again: Bool = false, ahead: Bool = false) {
        guard !isSurveying else {
            afterSurvey.append { [weak self] in self?.read(nodes, again: again, ahead: ahead) }
            return
        }
        var folders: [FileNode] = []
        for node in nodes where node.isFolder && (again || !node.hasLoadedChildren) {
            if !again, reader.isReading(node.url) {
                if !ahead { reader.hurry(node.url) }
            } else {
                folders.append(node)
            }
        }
        guard !folders.isEmpty else { return }
        read(folders.map { FolderReader.Request(url: $0.url, linked: $0.linked) }, ahead: ahead, then: nil)
    }

    /// Reads a folder's contents ahead of time, after everything else, so they are there when you open it.
    func prefetch(_ node: FileNode) {
        guard node.isFolder, !node.hasLoadedChildren else { return }
        read([node], ahead: true)
    }

    func prefetch(_ folder: URL) {
        if let node = node(for: folder, reading: false) { prefetch(node) }
    }

    /// Reads the folders down to a file that haven't been read yet (with the file itself, if it is a folder and
    /// `including`), then does `done`: at once when there is nothing to read. Without `done`, folders already being
    /// read are left to that.
    func readFolders(to url: URL, including: Bool = false, then done: (() -> Void)? = nil) {
        guard !isSurveying else {
            afterSurvey.append { [weak self] in self?.readFolders(to: url, including: including, then: done) }
            return
        }
        guard let found = folders(to: url) else { done?(); return }
        var folders = found.folders
        if including { folders.append(url.standardizedFileURL) }
        let missing = folders.filter { node(for: $0, reading: false)?.hasLoadedChildren != true && (done != nil || !reader.isReading($0)) }
        guard !missing.isEmpty else { done?(); return }
        let root = roots[found.location.id]
        read(missing.map { FolderReader.Request(url: $0, linked: $0 == root?.url ? root?.linked ?? [] : []) }, then: done)
    }

    private func read(_ requests: [FolderReader.Request], ahead: Bool = false, then done: (() -> Void)?) {
        reader.read(requests, ahead: ahead) { [weak self] results in
            guard let self else { return }
            var changed: [FileNode] = []
            var firstRead = false
            for result in results {
                guard let listing = result.listing, let node = node(for: URL(fileURLWithPath: result.path), reading: false), node.isFolder else { continue }
                let wasRead = node.hasLoadedChildren
                if node.apply(listing) {
                    changed.append(node)
                    firstRead = firstRead || !wasRead
                }
            }
            if !changed.isEmpty { sidebarReload(changed, animated: !firstRead) }
            done?()
        }
    }

    /// Whether a folder's contents have been read, for lists that say "Empty" only when it is.
    func hasRead(_ folder: URL) -> Bool {
        node(for: folder, reading: false)?.hasLoadedChildren ?? false
    }

    // MARK: - Files changing

    private func filesChanged(_ paths: [String]) {
        for path in paths {
            let url = URL(fileURLWithPath: path)
            pendingFolders.insert(url.deletingLastPathComponent().standardizedFileURL.path)
            pendingFolders.insert(url.standardizedFileURL.path)
        }
        guard !refreshScheduled else { return }
        refreshScheduled = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            MainActor.assumeIsolated { self?.applyFileChanges() }
        }
    }

    /// Reads the folders where files changed again, off the main thread: iCloud changes thousands of files while it
    /// syncs, and the sidebar and search follow without the window waiting.
    private func applyFileChanges() {
        refreshScheduled = false
        let folders = pendingFolders
        pendingFolders = []
        var changed: [FileNode] = []
        var seen = Set<ObjectIdentifier>()
        func add(_ node: FileNode) {
            if node.isFolder, node.hasLoadedChildren, seen.insert(ObjectIdentifier(node)).inserted { changed.append(node) }
        }
        var indexFolders: [URL] = []
        for path in folders {
            let url = URL(fileURLWithPath: path)
            if url.lastPathComponent == ".assets" { continue }
            indexFolders.append(url)
            guard let node = existingNode(for: url), node.isFolder else { continue }
            add(node)
            // A folder's own dates change with what is in it (saving a note puts a new file in its place), so the folder
            // it is in is read again too, whatever the order: they are right when you choose to sort by date. A folder
            // iCloud Drive links in (Desktop) is in the location's top.
            if let parent = node.parent { add(parent) }
        }
        read(changed, again: true)
        index.refresh(folders: indexFolders, locations: locations)
        remindersMayHaveChanged(in: indexFolders)
        // Only the links that show one of these files, or whose note came or went, are styled again: the note's own
        // save, or iCloud bringing in other files, mustn't restyle every link while you type.
        ImageStore.shared.forget(folders)
        editor.refreshLinks(changed: folders)
        if let current = currentURL, !FileManager.default.fileExists(atPath: current.path), note == nil {
            currentURL = nil
        }
    }

    /// A node that is already in the tree, without reading anything.
    private func existingNode(for url: URL) -> FileNode? {
        guard let found = nodes(to: url, reading: false), found.complete else { return nil }
        return found.nodes.last
    }

    // MARK: - Opening

    /// Opens what search found: a file, or a note or PDF at the words, heading or picture found in it.
    func open(_ result: SearchResult) {
        switch result {
        case .file(let url): open(url)
        case .text(let url, let words, let page): open(url, at: .words(words), page: page)
        case .heading(let url, let title): open(url, at: .heading(title))
        case .picture(let url, let asset):
            if let asset { open(url, at: .asset(asset)) } else { open(url) }
        case .newNote(let title): newNote(title: title)
        }
    }

    /// Opens a note scrolled to a place in it, with that selected; a PDF at the words on their page.
    func open(_ url: URL, at place: NotePlace, page: Int? = nil) {
        let target = url.standardizedFileURL
        if FileKind(url: target, isDirectory: false) == .pdf {
            if case .words(let words) = place { pdfFind = (target, PDFFind(words: words, page: page)) }
            open(target)
            return
        }
        if target == currentURL, let note, note.isLoaded {
            editor.reveal(place)
            return
        }
        pendingPlace = (target, place)
        open(target)
    }

    /// The words to show in the PDF that is open, if it was opened from search.
    func find(in url: URL) -> PDFFind? {
        guard let pdfFind, pdfFind.url == url.standardizedFileURL else { return nil }
        return pdfFind.find
    }

    /// Reading the text in pictures, scans and drawings, or not, from Settings.
    func readTextInPictures(_ reads: Bool) {
        // Never in tests: they make pictures of their own and look at search before it could have read them.
        guard reads, !ProcessInfo.isTesting else {
            recognizer.stop()
            return
        }
        recognizer.start()
        if !index.isBuilding { recognizer.consider(index.byPathSnapshot) }
    }

    public func open(_ url: URL, recordHistory: Bool = true, focusTitle: Bool = false) {
        let target = url.standardizedFileURL
        // Words found by search show in the PDF opened for them, not when you come back to it later.
        if let pdfFind, !FileNode.samePath(pdfFind.url, target) { self.pdfFind = nil }
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: target.path, isDirectory: &isDirectory) || target.lastPathComponent.hasSuffix(".icloud") else { return }
        if isDirectory.boolValue, !isPackage(target) {
            selectedFolder = target
            reveal(target, select: true)
            #if os(iOS)
            folderRequest = (target, UUID())
            #endif
            return
        }
        if target == currentURL {
            if focusTitle { editor.focusTitle() }
            return
        }
        let wrote = wroteInOpenFile
        // Another file: the PDF's drawing is saved as it goes (`PDFDrawingSession`).
        drawsOnPDF = nil
        showsTodos = false
        showsFavorites = false
        #if os(macOS)
        pages.willOpen(target)
        #else
        keepSnapshot()
        #endif
        keepPlace()
        leaveCurrentNote()
        if (try? target.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey]).ubiquitousItemDownloadingStatus) == .notDownloaded {
            try? FileManager.default.startDownloadingUbiquitousItem(at: target)
        }
        currentURL = target
        selectedFolder = nil
        if FileKind(url: target, isDirectory: false) == .note {
            // A note still in iCloud shows its title at once and its text when it has come down; the window doesn't
            // wait for it.
            let document = NoteDocument(url: target)
            // Opened with its title to type: a new note, which goes away again if it is left empty.
            document.isNew = focusTitle
            let place = recordHistory ? nil : places[target]
            document.onExternalChange = { [weak self] text in self?.editor.reload(text: text) }
            // Only while it is open: put in the Trash, a closed note can still hear that it went there.
            document.onMove = { [weak self, weak document] url in
                guard let self, self.note === document else { return }
                self.noteMoved(to: url)
            }
            document.onDelete = { [weak self, weak document] in
                guard let self, self.note === document else { return }
                self.currentNoteDeleted()
            }
            document.onSave = { [weak self, weak document] in
                guard let self, let document else { return }
                self.noteSaved(document.url)
                // No location watches a file kept on its own: search reads it again here.
                if self.isKept(document.url) { self.index.refreshFiles([document.url]) }
            }
            document.onLoad = { [weak self, weak document] _ in
                guard let self, let document, self.note === document else { return }
                self.show(document, focusTitle: focusTitle, place: place)
            }
            note = document
            show(document, focusTitle: focusTitle, place: place)
        } else {
            note = nil
            outline = []
            stats = NoteStats()
            currentHeading = nil
            isTitleScrolledAway = false
        }
        if recordHistory {
            if historyIndex < history.count - 1 { history.removeSubrange((historyIndex + 1)...) }
            history.append(target)
            historyIndex = history.count - 1
        }
        recents.removeAll { $0 == target.path }
        recents.insert(target.path, at: 0)
        recents = Array(recents.prefix(8))
        updateRecentCards()
        if !temporaryLocations {
            UserDefaults.standard.set(recents, forKey: "recents")
            UserDefaults.standard.set(target.path, forKey: "lastOpened")
        }
        #if os(macOS)
        sidebar?.recentsChanged()
        #endif
        // Only the selection moves in the sidebar: nothing above it changes, so nothing jumps.
        reveal(target, select: true)
        // Not for a new note, which you start typing in at once.
        if wrote, !focusTitle { leftWhatYouWrote() }
    }

    /// You wrote in the file that is open: typed in the note, or drew on the PDF.
    private var wroteInOpenFile: Bool {
        if note?.isChangedSinceOpening == true { return true }
        #if os(iOS)
        if let session = pdfEditing.session, let currentURL, FileNode.samePath(session.url, currentURL), session.isTouched { return true }
        #endif
        return false
    }

    /// You left a file you wrote in, for another, the folder or To-dos: done with it, a moment to ask for a rating. Not
    /// once you are writing again: in a new handwritten note, which you start writing in at once, or in the next note.
    private func leftWhatYouWrote() {
        AppReview.shared.finishedSomething { [weak self] in
            guard let self else { return false }
            #if os(iOS)
            if freshNote != nil { return false }
            #endif
            return note?.isChangedSinceOpening != true && !editor.isEditingTitle
        }
    }

    /// Puts the open note in the editor: its text, or only its title while the text is on its way. Back and Forward
    /// come back to `place` once the text is there.
    private func show(_ document: NoteDocument, focusTitle: Bool, place: EditorController.Place?) {
        assetsInUse = FileOperations.assetNames(in: document.text)
        editor.load(text: document.isLoaded ? document.text : nil, folder: document.url.deletingLastPathComponent(),
                    title: focusTitle ? "" : document.url.deletingPathExtension().lastPathComponent, meta: meta(for: document), focusTitle: focusTitle,
                    syntax: NoteSyntax(url: document.url))
        updateReminderLine()
        if document.isLoaded, let place { restore(place) }
        if document.isLoaded, let pending = pendingPlace {
            pendingPlace = nil
            if FileNode.samePath(pending.url, document.url) { editor.reveal(pending.place) }
        }
        // The editor only reports changes, and a Quick Look file in between cleared the outline here.
        editorOutlineDidChange(editor)
        editorPositionDidChange(editor)
    }

    /// Remembers where you are in the note you leave, to come back there. A note whose text hasn't come yet keeps the
    /// place it had.
    private func keepPlace() {
        guard let note, note.isLoaded, let current = currentURL else { return }
        places[current] = editor.place
    }

    #if os(iOS)
    /// Leaves the file that is open, for the folder it is in: the iPhone's Back.
    public func closeFile() {
        guard currentURL != nil else { return }
        let wrote = wroteInOpenFile
        keepSnapshot()
        keepPlace()
        leaveCurrentNote(goingBack: true)
        currentURL = nil
        outline = []
        stats = NoteStats()
        currentHeading = nil
        isTitleScrolledAway = false
        if wrote { leftWhatYouWrote() }
    }

    /// Opens a note again, where you left it: going back to it on the iPhone.
    public func reopen(_ url: URL) {
        open(url, recordHistory: false)
    }

    /// The folder Notebook keeps on this device, shown in the Files app under On My iPhone › Notebook.
    nonisolated public static var onDeviceFolder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    /// A file or folder handed over by another app (the Files app's Open With, a share): a folder becomes a location,
    /// a file opens, from its folder if Notebook shows that, or else kept on its own, to find again under Files.
    public func openFromOutside(_ url: URL) {
        start()
        guard url.isFileURL else { return }
        _ = url.startAccessingSecurityScopedResource()
        if (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true {
            if location(containing: url) == nil { addLocation(url) }
        } else {
            keep(url)
        }
        open(url)
    }

    /// Reads the folders on screen again: when Notebook comes back to the front and when you pull a list down. Pulling
    /// down (`thoroughly`) reads every folder for search again too. The to-dos in no note are read again too.
    public func refresh(thoroughly: Bool = false) {
        guard isStarted else { return }
        looseTodos.read()
        guard !locations.isEmpty else {
            // Only files kept on their own: the app they come from may have changed them meanwhile.
            index.refreshFiles()
            return
        }
        var loaded: [FileNode] = []
        func visit(_ node: FileNode) {
            guard let children = node.children else { return }
            loaded.append(node)
            children.filter(\.isFolder).forEach(visit)
        }
        roots.values.forEach(visit)
        let folders = loaded.map(\.url)
        read(loaded, again: true)
        if thoroughly {
            index.rebuild(locations, files: indexedKeptFiles)
        } else {
            index.refresh(folders: folders, locations: locations)
            // The app a kept file comes from may have changed it meanwhile.
            index.refreshFiles()
        }
        editor.refreshLinks()
    }

    /// Keeps a picture of the note on screen, for its screen to show once the editor has moved on.
    private func keepSnapshot() {
        guard note != nil, let current = currentURL, editor.isInWindow,
              let snapshot = editor.view.snapshotView(afterScreenUpdates: false) else { return }
        pageSnapshots[current] = snapshot
        if pageSnapshots.count > 12, let old = pageSnapshots.keys.first(where: { $0 != current }) { pageSnapshots[old] = nil }
    }
    #endif

    /// Where a file kept by its path is now. On iPhone and iPad iOS gives the app a new folder with each update of the
    /// app and moves the notes in its Documents along: what was in one of this device's earlier Documents folders is in
    /// the same place in the one now. Anything else stays where it was: another app's folder, or another device's.
    nonisolated static func rerooted(_ path: String) -> String {
        #if os(iOS)
        rerooted(path, from: formerDocuments, into: documentsPath)
        #else
        path
        #endif
    }

    /// A to-do kept by its note's path, where it is now.
    nonisolated static func rerooted(_ todo: TodoReference) -> TodoReference {
        TodoReference(url: URL(fileURLWithPath: rerooted(todo.url.path)), line: todo.line, source: todo.source)
    }

    /// `path`, when it is in one of the folders `former`, in the same place in `documents`; otherwise as it is.
    nonisolated static func rerooted(_ path: String, from former: [String], into documents: String) -> String {
        let plain = HiddenFolders.withoutPrivate(path)
        for folder in former.map(HiddenFolders.withoutPrivate) where plain == folder || plain.hasPrefix(folder + "/") {
            return documents + plain.dropFirst(folder.count)
        }
        return path
    }

    /// The earlier Documents folder a location was in, when the bookmark found it at `new` in this device's `documents`
    /// where it was at `old`: in the same place in an app's Documents folder.
    nonisolated static func formerDocuments(moved old: String, to new: String, documents: String) -> String? {
        let old = HiddenFolders.withoutPrivate(old), new = HiddenFolders.withoutPrivate(new), documents = HiddenFolders.withoutPrivate(documents)
        guard new == documents || new.hasPrefix(documents + "/") else { return nil }
        let inside = new.dropFirst(documents.count)
        guard old.hasSuffix(inside) else { return nil }
        let folder = String(old.dropLast(inside.count))
        // …/Data/Application/<an app's folder>/Documents
        let inApps = folder.range(of: "/Data/Application/").map { folder[$0.upperBound...].split(separator: "/") }
        guard folder != documents, let inApps, inApps.count == 2, inApps[1] == "Documents" else { return nil }
        return folder
    }

    /// The earlier Documents folder of the location that is Notebook's own folder, when its bookmark found it at `new`,
    /// this device's `documents` now: only an update moves that folder. A folder moved in from another app's teaches
    /// nothing.
    nonisolated static func movedByUpdate(_ old: String, to new: String, documents: String) -> String? {
        guard HiddenFolders.withoutPrivate(new) == HiddenFolders.withoutPrivate(documents) else { return nil }
        return formerDocuments(moved: old, to: new, documents: documents)
    }

    /// `path` as it stays when an update of the app moves its Documents folder (`documents`): from there, when it is in
    /// it.
    nonisolated static func lastingPath(_ path: String, documents: String) -> String {
        let plain = HiddenFolders.withoutPrivate(path), documents = HiddenFolders.withoutPrivate(documents)
        guard plain == documents || plain.hasPrefix(documents + "/") else { return plain }
        return "Documents" + plain.dropFirst(documents.count)
    }

    #if os(iOS)
    /// The app's Documents folder, where it is while the app runs.
    nonisolated static let documentsPath = onDeviceFolder.standardizedFileURL.path

    /// This device's Documents folders before the updates of the app that moved it, the last one first. Kept in this
    /// device's settings only: another iPhone or iPad has folders of its own.
    nonisolated static var formerDocuments: [String] {
        UserDefaults.standard.stringArray(forKey: "formerDocuments") ?? []
    }

    /// At launch: the Documents folder isn't where it was last time when an update of the app moved it. Before 1.1
    /// nothing kept where it was, and a location in it says it once its bookmark finds it (`surveyed`), which then
    /// keeps where it is.
    private func followMovedFolder() {
        guard let last = UserDefaults.standard.string(forKey: "documentsFolder") else {
            learnsFormerDocuments = true
            return
        }
        follow(movedDocuments: last)
        UserDefaults.standard.set(Self.documentsPath, forKey: "documentsFolder")
    }

    /// What is kept by path in `former`, an earlier Documents folder of this device, follows it to the one now: the
    /// favourites, the files opened last, the default folder and the folders open in the sidebar, and the folders hidden
    /// and notes with reminders, which iCloud keeps for every device. Without looking at the disk.
    private func follow(movedDocuments former: String) {
        let documents = Self.documentsPath
        guard HiddenFolders.withoutPrivate(former) != HiddenFolders.withoutPrivate(documents), !Self.formerDocuments.contains(former) else { return }
        let moved = { (path: String) in Self.rerooted(path, from: [former], into: documents) }
        if favorites.contains(where: { moved($0) != $0 }) {
            favorites = favorites.map(moved)
            UserDefaults.standard.set(favorites, forKey: "favorites")
        }
        if recents.contains(where: { moved($0) != $0 }) {
            recents = recents.map(moved)
            recentCards = recentCards.map(moved)
            UserDefaults.standard.set(recents, forKey: "recents")
        }
        if let folder = chosenDefaultFolder, moved(folder) != folder {
            chosenDefaultFolder = moved(folder)
            UserDefaults.standard.set(chosenDefaultFolder, forKey: "defaultFolder")
        }
        if let expanded = UserDefaults.standard.stringArray(forKey: "expandedFolders"), expanded.contains(where: { moved($0) != $0 }) {
            UserDefaults.standard.set(expanded.map(moved), forKey: "expandedFolders")
        }
        for folder in Set([former, HiddenFolders.withoutPrivate(former)]) {
            hidden.move(folder, to: HiddenFolders.withoutPrivate(documents))
            reminders.move(folder, to: HiddenFolders.withoutPrivate(documents))
        }
        // Last: stopped before here, the next launch does it all again.
        UserDefaults.standard.set(Array(([former] + Self.formerDocuments).prefix(8)), forKey: "formerDocuments")
        NotificationCenter.default.post(name: Self.documentsMoved, object: self)
    }

    /// What was read by path before the move was known follows it (`rerooted`): the folders open in the iPad's sidebar.
    static let documentsMoved = Notification.Name("NotebookDocumentsMoved")
    #endif

    /// Back and Forward come back to where you were, once the note is in the window again.
    private func restore(_ place: EditorController.Place) {
        if editor.isInWindow {
            editor.restore(place)
        } else {
            DispatchQueue.main.async { [weak self] in self?.editor.restore(place) }
        }
    }

    private func isPackage(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isPackageKey]).isPackage) ?? false
    }

    /// Saves the note being left; a note left empty goes away, and pictures it no longer uses go to the Trash.
    /// `goingBack`: the iPhone's Back, to the screen under the note.
    private func leaveCurrentNote(goingBack: Bool = false) {
        #if os(iOS)
        leaveNewHandwrittenNote()
        #endif
        guard let note else { return }
        #if os(iOS)
        if freshNote.map({ FileNode.samePath($0, note.url) }) == true { freshNote = nil }
        #endif
        editor.endDrawing()
        note.update(text: editor.text)
        let goes = isLeftEmpty(note)
        // Back or ⌘N while typing a new name: the name counts, as it would once the title is left, unless the note
        // goes, empty.
        if editor.isEditingTitle, !goes { editor.commitTitle() }
        // Saved off the main thread; the note is kept until it is written.
        note.close()
        let folder = note.url.deletingLastPathComponent()
        let dropped = assetsInUse.subtracting(FileOperations.assetNames(in: note.text))
        if !dropped.isEmpty {
            Task {
                // It reads the notes in the folder, this one as it is written now; in a large folder that takes a while.
                await note.saved()
                Task.detached(priority: .utility) { FileOperations.cleanUpAssets(in: folder, candidates: dropped) }
            }
        }
        if goes { throwAwayLeftEmpty(note, goingBack: goingBack) }
        self.note = nil
    }

    /// A note left with no text in it, or only spaces and empty lines, whatever its name, unless Settings keep those.
    /// Not one whose text hasn't come (still in iCloud, or unreadable), which only looks empty; nor one with a reminder
    /// or a star, kept for something; nor one open in a window of its own as well; nor one kept on its own, from another
    /// app, whose folder Notebook doesn't have.
    private func isLeftEmpty(_ note: NoteDocument) -> Bool {
        #if os(iOS)
        // Switched for one of the other kind, it goes whatever Settings say.
        let goes = NotebookSettings.shared.deletesEmptyNotes || switchingFrom.map { FileNode.samePath($0, note.url) } == true
        #else
        let goes = NotebookSettings.shared.deletesEmptyNotes
        #endif
        guard goes, note.isLoaded, note.conflict == nil, note.isEmpty else { return false }
        if reminder(for: note.url) != nil || isFavorite(note.url) || isKept(note.url) { return false }
        return !NoteDocument.documents(atOrInside: note.url).contains { $0 !== note && !$0.isClosed }
    }

    /// A note left empty goes once what was typed is written: to the Trash, or on iPhone and iPad, where a place has no
    /// Recently Deleted, for good, as nothing is lost. It leaves Recent and the lists at once, and comes back to them if
    /// it can't go, or was written in meanwhile on another device. One made a moment ago with New Note goes as if it had
    /// never been made; any other, Undo brings back.
    private func throwAwayLeftEmpty(_ note: NoteDocument, goingBack: Bool) {
        let url = note.url
        let change: FileChange?
        if let made = newNoteChange, made.after.map({ FileNode.samePath($0, url) }) == true {
            // Nothing was made that Undo could take back.
            dropFromUndo(made)
            change = nil
        } else {
            change = keepForUndo(FileChange(.trash, "Delete Empty Note", from: url))
        }
        // Out of Recent, the folder's count and search; on iPhone and iPad out of the lists too. At once, or back on the
        // iPhone once the screen under the note is in view: what changes while it is out of sight just is so when it
        // comes, and you wouldn't see the note go. The changes to files after it wait that moment.
        func leaveLists(_ url: URL) {
            takeOutOfRecent(url)
            beginLeaving(url)
        }
        if !goingBack { leaveLists(url) }
        changeFiles { [self] follow in
            if goingBack {
                try? await Task.sleep(for: Self.backTransition)
                leaveLists(follow(url))
            }
            await note.saved()
            let url = follow(url)
            // Written in meanwhile, on another device or in another app, it stays.
            let isEmpty = await Task.detached(priority: .userInitiated) { FileOperations.isEmptyNote(url) }.value
            var gone: (done: Bool, place: URL?) = (false, nil)
            let remembered = remembered(url)
            // Opened again meanwhile, from its card before it went, say: it stays.
            let isOpen = NoteDocument.documents(atOrInside: url).contains { !$0.isClosed }
            if isEmpty, !isOpen {
                gone = await trashNow(url)
                #if os(iOS)
                if !gone.done { gone = await deleteNow(url) }
                #endif
            }
            endLeaving(url, animated: !gone.done)
            guard gone.done else {
                if let change { dropFromUndo(change) }
                putBackInRecent(url)
                return
            }
            // Copies of what was typed and taken away again go along, and come back with it.
            NoteHistory.shared.trash(url, as: remembered.history)
            if let change {
                change.remembered = remembered
                changeDone(change, from: url, to: gone.place)
            }
            forgetRecent(url)
        }
    }

    #if os(iOS)
    /// A new handwritten note left before anything was written in it goes, as a new note left empty does, and its New
    /// Handwritten Note with it.
    private func leaveNewHandwrittenNote() {
        guard let url = currentURL, FileKind(url: url, isDirectory: false) == .pdf,
              freshNote.map({ FileNode.samePath($0, url) }) == true else { return }
        freshNote = nil
        let switching = switchingFrom.map { FileNode.samePath($0, url) } == true
        guard switching || NotebookSettings.shared.deletesEmptyNotes else { return }
        // Written in a moment ago, and not told yet: it stays.
        if let session = pdfEditing.session, FileNode.samePath(session.url, url), session.isTouched { return }
        if let change = newNoteChange, change.after.map({ FileNode.samePath($0, url) }) == true { dropFromUndo(change) }
        changeFiles { [self] follow in
            let url = follow(url)
            let thrownAway = await Task.detached(priority: .userInitiated) {
                // As an empty note: where there is no Recently Deleted, it goes for good, and nothing is lost.
                FileOperations.trash(url) || FileOperations.delete(url).done
            }.value
            if thrownAway {
                forgetRecent(url)
                showChanges(in: [url.deletingLastPathComponent()], removing: [url])
            }
        }
    }

    /// A new note with nothing in it yet becomes the other kind: one of that kind is made in its folder and shown in its
    /// place, and it goes.
    public func switchNewNote(to kind: NoteKind) {
        guard let url = currentURL, freshNote.map({ FileNode.samePath($0, url) }) == true,
              (FileKind(url: url, isDirectory: false) == .note) != (kind == .typed) else { return }
        switchingFrom = url
        replacesScreen = true
        let folder = url.deletingLastPathComponent()
        let made = kind == .typed ? newNote(in: folder) : newHandwrittenNote(in: folder)
        Task { [weak self] in
            let made = await made.value
            guard let self else { return }
            switchingFrom = nil
            replacesScreen = false
            // It took the other's place: Back goes to where you were before either.
            if made != nil {
                while let index = history.firstIndex(where: { FileNode.samePath($0, url) }), index != historyIndex {
                    history.remove(at: index)
                    if index < historyIndex { historyIndex -= 1 }
                }
            }
        }
    }

    /// New Note from the keyboard or ⌘K: the kind Settings say, a typed note where they say to ask (the switch at the
    /// top of a new note changes it).
    public func newNoteOfSetKind(in folder: URL? = nil) {
        if NotebookSettings.shared.newNoteKind == .handwritten { newHandwrittenNote(in: folder) } else { newNote(in: folder) }
    }
    #endif

    #if os(macOS)
    /// Quitting leaves the note too: one left empty goes to the Trash before the app does, which waits a moment for it
    /// at most.
    private func trashAsQuitting(_ note: NoteDocument) {
        guard isLeftEmpty(note) else { return }
        note.close()
        let url = note.url
        let history = NoteHistory.trashedName()
        let done = DispatchSemaphore(value: 0)
        DispatchQueue.global(qos: .userInitiated).async {
            if FileOperations.trash(url) { NoteHistory.shared.trash(url, as: history) }
            done.signal()
        }
        _ = done.wait(timeout: .now() + 1)
    }
    #endif

    func meta(for document: NoteDocument) -> String { Self.meta(modified: document.modified) }

    /// The line under a note's title, here and in Quick Look (NotePreview).
    static func meta(modified: Date?) -> String {
        guard let modified else { return "" }
        return "Edited " + relative(modified)
    }

    static func relative(_ date: Date) -> String {
        let calendar = Calendar.current
        let time = date.formatted(date: .omitted, time: .shortened)
        if calendar.isDateInToday(date) { return "today at \(time)" }
        if calendar.isDateInYesterday(date) { return "yesterday at \(time)" }
        if let days = calendar.dateComponents([.day], from: date, to: Date()).day, days < 7 {
            return date.formatted(.dateTime.weekday(.wide)) + " at \(time)"
        }
        return date.formatted(date: .abbreviated, time: .shortened)
    }

    var canGoBack: Bool { historyIndex > 0 }
    var canGoForward: Bool { historyIndex < history.count - 1 }

    public func goBack() {
        while canGoBack {
            historyIndex -= 1
            if goTo(history[historyIndex]) { return }
        }
    }

    public func goForward() {
        while canGoForward {
            historyIndex += 1
            if goTo(history[historyIndex]) { return }
        }
    }

    /// Back or Forward to a place in the history, if it is still there.
    private func goTo(_ url: URL) -> Bool {
        if Self.isTodos(url) {
            guard NotebookSettings.shared.showsTodos else { return false }
            let folder = Self.todosFolder(of: url)
            if let folder, !FileManager.default.fileExists(atPath: folder.path) { return false }
            showTodos(in: folder, recordHistory: false)
            return true
        }
        if url == Self.favoritesURL {
            showFavorites(recordHistory: false)
            return true
        }
        guard FileManager.default.fileExists(atPath: url.path) else { return false }
        open(url, recordHistory: false)
        return true
    }

    /// The To-dos list's place in the history, among the files you opened.
    static let todosURL = URL(string: "notebook:to-dos")!
    /// The place of To-dos limited to a folder; without one, of To-dos.
    static func todosURL(in folder: URL?) -> URL {
        guard let folder else { return todosURL }
        var parts = URLComponents()
        parts.scheme = todosURL.scheme
        parts.path = "to-dos"
        parts.queryItems = [URLQueryItem(name: "folder", value: folder.standardizedFileURL.path)]
        return parts.url ?? todosURL
    }

    /// The folder a place of To-dos is limited to.
    static func todosFolder(of list: URL) -> URL? {
        guard list.scheme == todosURL.scheme, let parts = URLComponents(url: list, resolvingAgainstBaseURL: false), parts.path == "to-dos",
              let path = parts.queryItems?.first(where: { $0.name == "folder" })?.value else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    /// Whether a place in the history is To-dos, of every to-do or of a folder.
    static func isTodos(_ url: URL) -> Bool { url == todosURL || todosFolder(of: url) != nil }

    /// The favourites' place in the history.
    static let favoritesURL = URL(string: "notebook:favorites")!

    /// To-dos or Favorites: a list shown in place of a file, with a place in the history but not on disk.
    static func isList(_ url: URL) -> Bool { isTodos(url) || url == favoritesURL }

    /// Shows the To-dos list with every to-do in place of the file that is open, which is saved and left as when you
    /// open another.
    public func showTodos(recordHistory: Bool = true) {
        showTodos(in: nil, recordHistory: recordHistory)
    }

    /// Shows the To-dos list limited to a folder and the folders in it, or with every to-do. Already showing, it only
    /// changes what it lists, which is a step in the history too.
    func showTodos(in folder: URL?, recordHistory: Bool = true) {
        guard NotebookSettings.shared.showsTodos else { return }
        let list = Self.todosURL(in: folder)
        guard !showsTodos || list != Self.todosURL(in: todosFolder) else { return }
        todosFolder = Self.todosFolder(of: list)
        if !showsTodos {
            showList(list, recordHistory: recordHistory)
        } else if recordHistory {
            addToHistory(list)
        }
        sidebarSelectList()
        checkTodosFolder()
    }

    /// To-dos lists every to-do again, where it is: no step in the history, as a filter taken off isn't. From the ×
    /// next to the folder, and when the folder is gone.
    func stopLimitingTodos() {
        guard todosFolder != nil else { return }
        todosFolder = nil
        if showsTodos, history.indices.contains(historyIndex), Self.isTodos(history[historyIndex]) { history[historyIndex] = Self.todosURL }
    }

    /// Shows your favourites in place of the file that is open, as To-dos is shown.
    public func showFavorites(recordHistory: Bool = true) {
        guard !showsFavorites else { return }
        showList(Self.favoritesURL, recordHistory: recordHistory)
        sidebarSelectList()
    }

    private func showList(_ list: URL, recordHistory: Bool) {
        #if os(macOS)
        if currentURL != nil { pages.willOpen(list) }
        #else
        keepSnapshot()
        #endif
        let wrote = wroteInOpenFile
        keepPlace()
        leaveCurrentNote()
        currentURL = nil
        note = nil
        outline = []
        stats = NoteStats()
        currentHeading = nil
        isTitleScrolledAway = false
        selectedFolder = nil
        showsTodos = Self.isTodos(list)
        showsFavorites = list == Self.favoritesURL
        if recordHistory { addToHistory(list) }
        if wrote { leftWhatYouWrote() }
    }

    private func addToHistory(_ list: URL) {
        if historyIndex < history.count - 1 { history.removeSubrange((historyIndex + 1)...) }
        history.append(list)
        historyIndex = history.count - 1
    }

    /// To-dos turned off or on in Settings. Off, the list goes back to what was open before it, and the notifications
    /// of to-dos go; on, they come back.
    func todosSettingChanged() {
        if !NotebookSettings.shared.showsTodos, showsTodos {
            goBack()
            if showsTodos { showsTodos = false }
        }
        scheduleTodoNotifications()
        #if os(macOS)
        editor.updateTodoBellForPointer()
        #endif
    }

    #if os(iOS)
    /// Leaves the To-dos list: the iPhone's Back.
    public func closeTodos() {
        showsTodos = false
        todosFolder = nil
    }
    #endif

    /// The open note was renamed or moved somewhere else, in the Finder or on another device: its reminder follows.
    private func noteMoved(to url: URL) {
        if let old = currentURL {
            relocation = (old, url.standardizedFileURL, UUID())
            reminderMoved(from: old, to: url.standardizedFileURL)
        }
        currentURL = url.standardizedFileURL
        editor.setTitle(url.deletingPathExtension().lastPathComponent)
        reveal(url, select: true)
    }

    private func currentNoteDeleted() {
        note?.close()
        note = nil
        currentURL = nil
    }

    // MARK: - Favourites and recents

    func isFavorite(_ url: URL) -> Bool { favorites.contains(url.standardizedFileURL.path) }

    func toggleFavorite(_ url: URL) {
        let path = url.standardizedFileURL.path
        if let index = favorites.firstIndex(of: path) { favorites.remove(at: index) } else { favorites.append(path) }
        if !temporaryLocations { UserDefaults.standard.set(favorites, forKey: "favorites") }
        #if os(macOS)
        sidebar?.reloadSections()
        #endif
    }

    var favoriteURLs: [URL] {
        favorites.map { URL(fileURLWithPath: $0) }.filter(isListable)
    }

    /// The files opened last, newest first, without the one that is open: for File › Open Recent and search.
    var recentURLs: [URL] { recentURLs(includingOpen: false) }

    /// What you opened last, newest first. Without the open note, which a menu or search has no need to offer, unless
    /// it is `includingOpen`.
    func recentURLs(includingOpen: Bool) -> [URL] {
        recents.map { URL(fileURLWithPath: $0) }.filter { isListable($0) && (includingOpen || $0 != currentURL) }
    }

    /// Recent's cards, the open file's among them: the iPhone's first screen shows it while you are in it, so the screen
    /// you go back to has its card already. A file you open joins them, or moves to their front, a moment later.
    var recentCardURLs: [URL] {
        recentCards.compactMap { path in
            let url = URL(fileURLWithPath: path)
            return fadedCards.contains(path) || isListable(url) ? url : nil
        }
    }

    /// A card that stays faded in its place until the pointer leaves Recent (`takeOutOfRecent`).
    func isFadedCard(_ url: URL) -> Bool {
        !fadedCards.isEmpty && fadedCards.contains(url.path)
    }

    /// A favourite or recent file that is still there to open: in one of the locations, or kept on its own, which
    /// Notebook can read. One from a location you took out stays on the list, and comes back if you add the folder
    /// again, but the app can no longer read it (on the Mac the sandbox lets it see that the file is there, not what is
    /// in it).
    private func isListable(_ url: URL) -> Bool {
        (location(containing: url) != nil || isKept(url)) && FileManager.default.fileExists(atPath: url.path) && !isLeaving(url)
    }

    func clearRecents() {
        recents = []
        recentCardsUpdate?.cancel()
        recentCards = []
        fadedCards = []
        if !temporaryLocations { UserDefaults.standard.set(recents, forKey: "recents") }
        recentCardsChanged()
    }

    /// A note thrown away as it was left leaves the files opened last, which the iPhone shows without looking again.
    private func forgetRecent(_ url: URL) {
        recents.removeAll { FileNode.samePath(URL(fileURLWithPath: $0), url) }
        takeOutOfRecent(url)
        if !temporaryLocations { UserDefaults.standard.set(recents, forKey: "recents") }
    }

    /// A note left empty leaves Recent as it goes: its card fades and the others close up. While the pointer is on the
    /// cards it only fades, and they close up once the pointer has left, so the card you clicked stays under it.
    private func takeOutOfRecent(_ url: URL) {
        guard let card = recentCards.first(where: { FileNode.samePath(URL(fileURLWithPath: $0), url) }) else { return }
        if recentCardsHeld {
            withAnimation(.easeOut(duration: 0.25)) { _ = fadedCards.insert(card) }
        } else {
            withAnimation(HomeStyle.reordering) { recentCards.removeAll { $0 == card } }
            recentCardsChanged()
        }
    }

    /// The note left empty stays after all: its card comes back, as a moved card does, once the pointer isn't on them.
    private func putBackInRecent(_ url: URL) {
        if fadedCards.contains(where: { FileNode.samePath(URL(fileURLWithPath: $0), url) }) {
            withAnimation(.easeOut(duration: 0.25)) { fadedCards = fadedCards.filter { !FileNode.samePath(URL(fileURLWithPath: $0), url) } }
        }
        scheduleRecentCards()
    }

    /// Recent's cards came or went: the Mac's sidebar has a section for them only while there are some.
    private func recentCardsChanged() {
        #if os(macOS)
        sidebar?.recentsChanged()
        #endif
    }

    /// How long the iPhone takes to go back from a note to the screen under it, for a note left empty to go from there
    /// in view (`throwAwayLeftEmpty`).
    static var backTransition = Duration.milliseconds(500)

    /// How long a file you opened waits to move to the front of Recent's cards, after you opened it or the pointer left
    /// them: long enough that clicking through cards doesn't shuffle them under the pointer. Shorter in tests.
    static var recentCardsDelay = Duration.seconds(2)

    /// The files opened last changed: the cards follow in a moment. The first card shows at once, as Recent comes with it.
    private func updateRecentCards() {
        guard !recentCardURLs.isEmpty else {
            recentCards = recents
            return
        }
        scheduleRecentCards()
    }

    private func scheduleRecentCards() {
        recentCardsUpdate?.cancel()
        guard recentCards != recents else { return }
        recentCardsUpdate = Task { [weak self] in
            try? await Task.sleep(for: Self.recentCardsDelay)
            guard let self, !Task.isCancelled, !self.recentCardsHeld else { return }
            self.recentCards = self.recents
            self.fadedCards = []
            self.recentCardsChanged()
        }
    }

    /// The pointer is on Recent's cards (`true`) or left them: while it is there they keep their order, and they take the
    /// new one a moment after it leaves.
    func holdRecentCards(_ hold: Bool) {
        guard hold != recentCardsHeld else { return }
        recentCardsHeld = hold
        if hold { recentCardsUpdate?.cancel() } else { scheduleRecentCards() }
    }

    func replacePath(_ old: URL, with new: URL) {
        func fix(_ path: String) -> String { Self.relocated(path, from: old.path, to: new.path) }
        func fix(_ url: URL) -> URL { Self.relocated(url, from: old, to: new) }
        hiddenFolderMoved(from: old, to: new)
        reminderMoved(from: old, to: new)
        defaultFolderMoved(from: old, to: new)
        widgetNoteMoved(from: old, to: new)
        keptFileMoved(from: old, to: new)
        favorites = favorites.map(fix)
        recents = recents.map(fix)
        recentCards = recentCards.map(fix)
        history = history.map { place in Self.todosFolder(of: place).map { Self.todosURL(in: fix($0)) } ?? fix(place) }
        if let folder = todosFolder { todosFolder = fix(folder) }
        relocation = (old.standardizedFileURL, new.standardizedFileURL, UUID())
        if let current = currentURL { currentURL = fix(current) }
        #if os(iOS)
        // The pen stays on over a PDF renamed or moved while you write in it, once what was drawn is written there
        // (`PDFDrawingSession.isWriting`).
        if let drawn = drawsOnPDF { drawsOnPDF = fix(drawn) }
        #endif
        // A file deleted while its rename was under way stays out of the lists under its new name.
        if !leaving.isEmpty { leaving = Dictionary(leaving.map { (fix($0.key), $0.value) }, uniquingKeysWith: +) }
        // Else ⌘N would make the folder again under its old name, for the note.
        if let folder = selectedFolder { selectedFolder = fix(folder) }
        #if os(iOS)
        pageSnapshots = Dictionary(pageSnapshots.map { (fix($0.key), $0.value) }, uniquingKeysWith: { a, _ in a })
        #endif
        if !temporaryLocations {
            UserDefaults.standard.set(favorites, forKey: "favorites")
            UserDefaults.standard.set(recents, forKey: "recents")
        }
    }

    // MARK: - Making and changing files

    /// Where a new note goes: next to the open one, into the folder selected in the sidebar, or the default folder.
    var folderForNewNote: URL? {
        if let selectedFolder { return noteCreationFolder(selectedFolder) }
        // Not next to a file kept on its own: Notebook has that file, not its folder.
        if let currentURL, !isKept(currentURL) { return noteCreationFolder(currentURL.deletingLastPathComponent()) }
        return defaultFolder
    }

    /// The folder Sort By is about: the one selected in the sidebar, or else the open file's.
    var folderInView: URL? {
        selectedFolder ?? currentURL?.deletingLastPathComponent()
    }

    /// Where new notes made outside a folder go: the folder chosen in Settings while it is in a location, or the Inbox.
    var defaultFolder: URL? {
        if let chosen = chosenDefaultFolder.map({ URL(fileURLWithPath: $0, isDirectory: true) }), location(containing: chosen) != nil {
            return noteCreationFolder(chosen)
        }
        return inboxFolder
    }

    /// The Inbox at the top of the first location, made with the first note put in it. In the app's own iOS
    /// Documents folder, Inbox belongs to the system's document imports and cannot be written: use Notes there.
    var inboxFolder: URL? {
        guard let location = locations.first else { return nil }
        #if os(iOS)
        return Location.defaultNotesFolder(in: location.url, documents: Self.onDeviceFolder)
        #else
        return location.url.appendingPathComponent("Inbox", isDirectory: true)
        #endif
    }

    /// A new note redirected from the app's import Inbox must remain in the sidebar even when that Inbox
    /// was the only folder added. Add just its writable sibling, after creation succeeds, rather than widening
    /// the old location to all of Documents. The documents argument also permits a temporary test library.
    func showCreatedNotesFolder(_ folder: URL, documents: URL) {
        guard Location.isFolder(folder, documents.appendingPathComponent("Notes", isDirectory: true)),
              location(containing: folder) == nil else { return }
        addLocation(folder)
    }

    private func noteCreationFolder(_ folder: URL) -> URL {
        #if os(iOS)
        Location.noteCreationFolder(folder, documents: Self.onDeviceFolder)
        #else
        folder
        #endif
    }

    /// Settings' default folder; the Inbox, or nil, goes back to having none chosen.
    func chooseDefaultFolder(_ folder: URL?) {
        let folder = folder.map { noteCreationFolder($0.standardizedFileURL) }
        chosenDefaultFolder = folder.flatMap { folder in inboxFolder.map { FileNode.samePath($0, folder) } == true ? nil : folder.path }
        if !temporaryLocations { UserDefaults.standard.set(chosenDefaultFolder, forKey: "defaultFolder") }
    }

    /// The default folder renamed or moved in Notebook, or the folder it is in, stays the default; thrown away, the
    /// Inbox is again.
    private func defaultFolderMoved(from old: URL, to new: URL?) {
        guard let chosen = chosenDefaultFolder, FileNode.isSameOrInside(URL(fileURLWithPath: chosen), old) else { return }
        chooseDefaultFolder(new.map { URL(fileURLWithPath: Self.relocated(chosen, from: old.path, to: $0.path), isDirectory: true) })
    }

    /// Where a folder is, as the sidebar leads to it: "iCloud Drive › Projects › Inbox".
    func place(of folder: URL) -> String {
        let path = folder.standardizedFileURL.path
        guard let top = location(containing: folder)?.folder(containing: path) else { return folder.lastPathComponent }
        return ([top.place] + path.dropFirst(top.url.path.count).split(separator: "/").map(String.init)).joined(separator: " › ")
    }

    /// Does a change to files once the changes asked for before it are done, one after another in the order they were
    /// asked for. The writing itself goes off the main thread: in iCloud Drive a coordinated write can wait for iCloud,
    /// and the window never waits with it. `follow` gives where a file the change was asked for is now, when one before
    /// it renamed or moved it (or the folder it is in) meanwhile.
    @discardableResult
    func changeFiles<T: Sendable>(_ change: @escaping @MainActor (_ follow: (URL) -> URL) async -> T) -> Task<T, Never> {
        let previous = lastChange
        let mark = relocations.count
        changesUnderWay += 1
        let task = Task { @MainActor in
            await previous?.value
            let result = await change { url in
                self.relocations[mark...].reduce(url) { Self.relocated($0, from: $1.from, to: $1.to) }
            }
            self.changesUnderWay -= 1
            if self.changesUnderWay == 0 { self.relocations = [] }
            return result
        }
        lastChange = Task { _ = await task.value }
        return task
    }

    /// Where a file is once `from` went to `to`: there too if it is `from` or in it.
    nonisolated static func relocated(_ url: URL, from: URL, to: URL) -> URL {
        guard FileNode.isSameOrInside(url, from) else { return url }
        return URL(fileURLWithPath: relocated(url.path, from: from.path, to: to.path), isDirectory: url.hasDirectoryPath)
    }

    /// The same by path, in the form it was given: "/private/var/…" and "/var/…" are one folder, and the app has
    /// addresses of both kinds.
    nonisolated static func relocated(_ path: String, from: String, to: String) -> String {
        let plain = HiddenFolders.withoutPrivate(path)
        let old = HiddenFolders.withoutPrivate(from)
        guard plain == old || plain.hasPrefix(old + "/") else { return path }
        let target = HiddenFolders.withoutPrivate(to)
        return (path.hasPrefix("/private/") && !target.hasPrefix("/private/") ? "/private" + target : target) + plain.dropFirst(old.count)
    }

    /// Shows what was just done in folders before they have been read again: the files that went from them and those
    /// that came. Then reads them again in the background, for anything else that changed.
    func showChanges(in folders: [URL], removing: [URL] = [], adding: [FileNode.Listing] = [], carrying moved: FileNode? = nil) {
        let folders = folders.reduce(into: [URL]()) { list, folder in
            if !list.contains(where: { FileNode.samePath($0, folder) }) { list.append(folder) }
        }
        var changed: [FileNode] = []
        for folder in folders {
            guard let node = existingNode(for: folder) else { continue }
            let gone = removing.filter { FileNode.samePath($0.deletingLastPathComponent(), folder) }
            let came = adding.filter { FileNode.samePath($0.url.deletingLastPathComponent(), folder) }
            if node.update(removing: gone, adding: came), !changed.contains(node) { changed.append(node) }
        }
        if let moved, let listing = adding.first, let node = loadedNode(listing.url) { node.takeContents(of: moved) }
        if !changed.isEmpty { sidebarReload(changed) }
        readAgain(folders)
    }

    /// Reads folders again in the background, after something was done in them, then does `done`. Readings of them
    /// still under way began before that and could bring back what was there, so they are dropped. Search follows.
    func readAgain(_ folders: [URL], then done: (() -> Void)? = nil) {
        var requests: [FolderReader.Request] = []
        for folder in folders {
            guard let node = existingNode(for: folder), node.isFolder, node.hasLoadedChildren,
                  !requests.contains(where: { FileNode.samePath($0.url, node.url) }) else { continue }
            reader.dropReadings(of: node.url)
            requests.append(FolderReader.Request(url: node.url, linked: node.linked))
        }
        index.refresh(folders: folders, locations: locations)
        guard !requests.isEmpty else { done?(); return }
        read(requests, then: done)
    }

    /// Pulling a list down: its folder is read again, and the list waits until it has been.
    func readAgain(_ folder: URL) async {
        await withCheckedContinuation { continuation in readAgain([folder]) { continuation.resume() } }
    }

    /// A new note, opened with its title ready to type over, or with a title already chosen (search's New Note, a link
    /// to a note that isn't there yet). `text` is what it starts with, from Shortcuts or pasted; pasted from a note in
    /// another folder (`source`), the pictures it shows are copied along. The task gives where it was made.
    @discardableResult
    public func newNote(in folder: URL? = nil, title: String? = nil, text: String = "", assetsFrom source: URL? = nil,
                        actionName: String = "New Note") -> Task<URL?, Never> {
        let folder = folder ?? folderForNewNote
        // The default folder gone from the disk, thrown away in the Finder, say: the note goes to the Inbox instead.
        let inbox = folder.flatMap { folder in chosenDefaultFolder.map { FileNode.samePath(URL(fileURLWithPath: $0), folder) } == true ? inboxFolder : nil }
        let change = keepForUndo(FileChange(.make, actionName))
        return changeFiles { [self] follow in
            guard let chosen = folder.map(follow) else {
                dropFromUndo(change)
                return nil
            }
            let inbox = inbox.map(follow)
            let result = await Task.detached(priority: .userInitiated) { () -> Result<(url: URL, folder: URL, listing: FileNode.Listing?, folderListing: FileNode.Listing?, snapshot: FileSnapshot?), Error> in
                Result {
                    let folder = inbox.flatMap { FileManager.default.fileExists(atPath: chosen.path) ? nil : $0 } ?? chosen
                    var text = text
                    if let source, !FileNode.samePath(source, folder) {
                        text = FileOperations.copyingAssets(in: text, from: source) { file in
                            FileOperations.storeAsset(copying: file, in: folder).map { FileOperations.markdownPath($0.lastPathComponent) }
                        }
                    }
                    // An empty note is written in what the folder's notes are; text from elsewhere is Markdown.
                    let syntax = text.isEmpty ? FileOperations.syntaxForNewNote(in: folder) : .markdown
                    let made = try FileOperations.createNoteResult(in: folder, title: title ?? "Untitled", text: text, syntax: syntax).get()
                    let destination = made.url.deletingLastPathComponent()
                    return (made.url, destination, FileNode.listing(of: made.url), made.madeFolder ? FileNode.listing(of: destination) ?? FileNode.Listing(url: destination, kind: .folder) : nil,
                            FileSnapshot(of: made.url))
                }
            }.value
            let made = try? result.get()
            change.made = made?.snapshot
            changeDone(change, to: made?.url)
            guard let made else {
                if case .failure(let error) = result {
                    report("The note couldn’t be made.",
                           "Notebook can’t write in “\(folderName(chosen))”." + "\n\n" + error.localizedDescription)
                }
                return nil
            }
            #if os(iOS)
            showCreatedNotesFolder(made.folder, documents: Self.onDeviceFolder)
            #endif
            // The Inbox, made for the first note in it, shows too.
            let folder = made.folder
            let parent = folder.deletingLastPathComponent()
            showChanges(in: made.folderListing != nil ? [parent, folder] : [folder],
                        adding: (made.listing.map { [$0] } ?? []) + (made.folderListing.map { [$0] } ?? []))
            open(made.url, focusTitle: title == nil)
            // After opening it: a new note left empty for this one goes, with its own New Note.
            if title == nil { newNoteChange = change }
            #if os(iOS)
            freshNote = title == nil && text.isEmpty ? made.url : nil
            #endif
            return made.url
        }
    }

    /// A new handwritten note: a PDF of a page of paper, in the folder new notes go to, opened with the pen on.
    @discardableResult
    public func newHandwrittenNote(in folder: URL? = nil, paper: PaperStyle? = nil) -> Task<URL?, Never> {
        let folder = folder ?? folderForNewNote
        let inbox = folder.flatMap { folder in chosenDefaultFolder.map { FileNode.samePath(URL(fileURLWithPath: $0), folder) } == true ? inboxFolder : nil }
        let paper = paper ?? NotebookSettings.shared.paper
        let size = NotebookSettings.shared.paperSize.size
        let change = keepForUndo(FileChange(.make, "New Handwritten Note"))
        return changeFiles { [self] follow in
            guard let chosen = folder.map(follow) else {
                dropFromUndo(change)
                return nil
            }
            let inbox = inbox.map(follow)
            let result = await Task.detached(priority: .userInitiated) { () -> Result<(url: URL, folder: URL, listing: FileNode.Listing?, folderListing: FileNode.Listing?, snapshot: FileSnapshot?), Error> in
                Result {
                    let folder = inbox.flatMap { FileManager.default.fileExists(atPath: chosen.path) ? nil : $0 } ?? chosen
                    let made = try FileOperations.createHandwrittenNoteResult(in: folder, paper: paper, size: size).get()
                    let destination = made.url.deletingLastPathComponent()
                    return (made.url, destination, FileNode.listing(of: made.url), made.madeFolder ? FileNode.listing(of: destination) ?? FileNode.Listing(url: destination, kind: .folder) : nil,
                            FileSnapshot(of: made.url))
                }
            }.value
            let made = try? result.get()
            change.made = made?.snapshot
            changeDone(change, to: made?.url)
            guard let made else {
                if case .failure(let error) = result {
                    report("The handwritten note couldn’t be made.",
                           "Notebook can’t write in “\(folderName(chosen))”." + "\n\n" + error.localizedDescription)
                }
                return nil
            }
            #if os(iOS)
            showCreatedNotesFolder(made.folder, documents: Self.onDeviceFolder)
            #endif
            let folder = made.folder
            let parent = folder.deletingLastPathComponent()
            showChanges(in: made.folderListing != nil ? [parent, folder] : [folder],
                        adding: (made.listing.map { [$0] } ?? []) + (made.folderListing.map { [$0] } ?? []))
            open(made.url)
            // A new handwritten note left without anything written in it goes, as a new note left empty does.
            newNoteChange = change
            #if os(iOS)
            // Ready to write in.
            drawsOnPDF = made.url
            freshNote = made.url
            pdfEditing.touched = { [weak self] url in
                if let self, self.freshNote.map({ FileNode.samePath($0, url) }) == true { self.freshNote = nil }
            }
            #endif
            return made.url
        }
    }

    /// A new note in the default folder, asked for from outside the window: the New Note intent, from Shortcuts,
    /// Spotlight or the Action button. When that started the app, the note waits for the locations to be looked up:
    /// in the App Store build their bookmarks are what lets Notebook write in them. Nil when there is nowhere to make it.
    public func newNoteFromOutside(text: String = "") async -> URL? {
        start()
        await withCheckedContinuation { continuation in whenSurveyed { continuation.resume() } }
        showWindow?()
        #if os(macOS)
        NSApp.activate()
        #endif
        return await newNote(in: defaultFolder, text: text).value
    }

    /// A new folder, named "New Folder" to be renamed at once in the sidebar, as in the Finder, or with the name
    /// already chosen (iPhone and iPad ask for it first, as Notes does).
    public func newFolder(in parent: URL? = nil, named name: String? = nil) {
        #if os(macOS)
        // A name still being typed is taken first, as in the Finder: the selected folder may be the one renamed.
        sidebar?.endRenaming()
        #endif
        guard let parent = (parent ?? selectedFolder ?? currentURL?.deletingLastPathComponent() ?? locations.first?.url)?.standardizedFileURL else { return }
        let chosen = name.map(FileOperations.fileName(from:)) ?? ""
        let name = chosen.isEmpty ? "New Folder" : chosen
        let change = keepForUndo(FileChange(.make, "New Folder"))
        changeFiles { [self] follow in
            let parent = follow(parent)
            let made = await Task.detached(priority: .userInitiated) { () -> (url: URL, listing: FileNode.Listing?, snapshot: FileSnapshot?)? in
                FileOperations.createFolder(in: parent, name: name).map { ($0, FileNode.listing(of: $0), FileSnapshot(of: $0)) }
            }.value
            change.made = made?.snapshot
            changeDone(change, to: made?.url)
            guard let made else {
                return report("The folder couldn’t be made.", "Notebook can’t write in “\(folderName(parent))”.")
            }
            let url = made.url
            // In the sidebar at once, however long reading its folder takes in iCloud, with its dates: where the newest
            // come first, it shows at the top straight away, where reading its folder again will keep it.
            showChanges(in: [parent], adding: [made.listing ?? FileNode.Listing(url: url, kind: .folder, modified: .now, created: .now)])
            // Selected, on the Mac with its name ready to type over. Revealing it reads its folder if it hasn't been.
            #if os(macOS)
            selectedFolder = url
            #endif
            reveal(url, select: true) { [weak self] in
                #if os(macOS)
                self?.sidebar?.beginRenaming(url)
                #endif
            }
        }
    }

    /// The name a file is being renamed to, for its row.
    func newName(for url: URL) -> String? {
        newNames.isEmpty ? nil : newNames[HiddenFolders.withoutPrivate(url.path)]
    }

    /// Renames a file or folder. Links to it and to what is in it follow (`followLinks`), unless it is a new note
    /// getting its first name, which nothing links to yet. The task gives the new address, or nil when the name is taken.
    @discardableResult
    func rename(_ url: URL, to name: String, updatingLinks: Bool = true) -> Task<URL?, Never> {
        guard !isLinkedFolder(url) else { beep(); return Task { nil } }
        let key = HiddenFolders.withoutPrivate(url.path)
        let shown = existingNode(for: url).flatMap { node in
            FileOperations.destination(renaming: url, to: name, isDirectory: node.isFolder).map {
                node.kind == .note ? $0.deletingPathExtension().lastPathComponent : $0.lastPathComponent
            }
        }
        if let shown, shown != existingNode(for: url)?.name {
            newNames[key] = shown
            sidebarShowName(of: url)
        }
        let change = keepForUndo(FileChange(.move, "Rename", from: url))
        change.updatesLinks = updatingLinks
        return changeFiles { [self] follow in
            let url = follow(url)
            // Its row has the new name by now, or says the old one again.
            defer {
                if newNames[key] == shown {
                    newNames[key] = nil
                    sidebarShowName(of: url)
                }
            }
            let renamed = await renameNow(url, to: name, updatingLinks: updatingLinks, change: change)
            changeDone(change, from: url, to: renamed)
            return renamed
        }
    }

    /// Renames a file or folder, in a change to files under way: to a name as typed, which keeps the file's extension,
    /// or (`fileName`) to a file name as it is, as Undo does. Nil when the name is taken, which an alert says. The links
    /// it rewrites are kept in `change`, and when `undoing` it, the links its rename rewrote are put back.
    func renameNow(_ url: URL, to name: String, fileName: Bool = false, updatingLinks: Bool, change: FileChange? = nil, undoing: Bool = false) async -> URL? {
        let isNote = FileKind(url: url, isDirectory: false) == .note
        let links = updatingLinks && !undoing ? linkSnapshot() : nil
        let document = noteMoving(with: url)
        // What notes there are writing is written where they are still, and what was drawn in PDFs there.
        let documents = await NoteDocument.beginMoving(url)
        let drawings = await PDFDrawingSession.beginMoving(url)
        let result = await Task.detached(priority: .userInitiated) { () -> (url: URL, listing: FileNode.Listing?)? in
            let renamed = fileName ? FileOperations.rename(url, toFileName: name, presenter: document) : FileOperations.rename(url, to: name, presenter: document)
            guard let renamed else { return nil }
            // Its earlier versions go along, before the note saves or keeps a copy under its new name.
            NoteHistory.shared.follow(from: url, to: renamed)
            return (renamed, FileNode.listing(of: renamed))
        }.value
        guard let renamed = result?.url else {
            NoteDocument.endMoving(documents, from: url, to: nil)
            PDFDrawingSession.endMoving(drawings, from: url, to: nil)
            let shown = fileName && isNote ? (name as NSString).deletingPathExtension : name
            report("The name “\(shown)” is already taken.", "Please choose a different name.")
            return nil
        }
        moved(url, to: renamed, listing: result?.listing, document: document, documents: documents, drawings: drawings)
        if undoing {
            takeBackLinks(change?.links, from: url, to: renamed)
        } else if let links {
            change?.links = followLinks(LinkUpdate.Move(from: url, to: renamed), from: links)
        }
        // A folder selected in the sidebar stays selected under its new name, as in the Finder.
        reveal(renamed, select: isCurrent(renamed) || selectedFolder.map { FileNode.samePath($0, renamed) } == true)
        return renamed
    }

    /// Moves a file or folder into another folder. A note takes the pictures it uses along; for one still in iCloud
    /// that waits until it has come down, and nothing else waits for it. Links to it, to what is in it, and in it
    /// follow (`followLinks`).
    @discardableResult
    func move(_ url: URL, into folder: URL) -> Task<URL?, Never> {
        guard !isLinkedFolder(url) else { beep(); return Task { nil } }
        let change = keepForUndo(FileChange(.move, "Move", from: url))
        return changeFiles { [self] follow in
            let url = follow(url)
            let moved = await moveNow(url, into: follow(folder), change: change)
            changeDone(change, from: url, to: moved)
            return moved
        }
    }

    /// Moves a file or folder into another folder, in a change to files under way: under its own name, or the one Undo
    /// gives it back (`fileName`), with a number when that is taken there. The links it rewrites are kept in `change`,
    /// and when `undoing` it, the links its move rewrote are put back.
    func moveNow(_ url: URL, into folder: URL, fileName: String? = nil, change: FileChange? = nil, undoing: Bool = false) async -> URL? {
        let source = url.deletingLastPathComponent()
        // Already there: nothing to do (rather than a copy of its name with a number).
        guard !FileNode.samePath(source, folder) else { return url }
        let isNote = FileKind(url: url, isDirectory: false) == .note
        let links = undoing ? nil : linkSnapshot()
        let document = noteMoving(with: url)
        let documents = await NoteDocument.beginMoving(url)
        let drawings = await PDFDrawingSession.beginMoving(url)
        let name = fileName ?? url.lastPathComponent
        let result = await Task.detached(priority: .userInitiated) { () -> (url: URL, listing: FileNode.Listing?, assets: (names: Set<String>, renamed: Bool)?)? in
            // Read before it moves only when that is quick: a note still in iCloud would have to come down first.
            let isHere = isNote && NoteDocument.wait(for: url) == nil
            let ext = (name as NSString).pathExtension
            let destination = FileOperations.uniqueURL(in: folder, name: (name as NSString).deletingPathExtension, extension: ext.isEmpty ? nil : ext)
            guard let moved = FileOperations.move(url, to: destination, presenter: document) else { return nil }
            NoteHistory.shared.follow(from: url, to: moved)
            // Its pictures come along before it shows there, when they can.
            let assets = isHere ? FileOperations.copyAssets(of: moved, from: source, renaming: !undoing) : nil
            return (moved, FileNode.listing(of: moved), assets)
        }.value
        guard let result else {
            NoteDocument.endMoving(documents, from: url, to: nil)
            PDFDrawingSession.endMoving(drawings, from: url, to: nil)
            beep()
            return nil
        }
        let moved = result.url
        if isNote {
            Task.detached(priority: .utility) {
                let assets = result.assets ?? FileOperations.copyAssets(of: moved, from: source, renaming: !undoing)
                // Open meanwhile, it shows the pictures that came after it.
                if result.assets == nil, !assets.names.isEmpty { await self.picturesArrived(for: moved) }
                FileOperations.cleanUpAssets(in: source, candidates: assets.names)
            }
        }
        self.moved(url, to: moved, listing: result.listing, document: document, documents: documents, drawings: drawings)
        // A picture whose name another had there came under a name of its own: the open note takes in what it says now.
        if result.assets?.renamed == true { document?.presentedItemDidChange() }
        if undoing {
            takeBackLinks(change?.links, from: url, to: moved)
        } else if let links {
            change?.links = followLinks(LinkUpdate.Move(from: url, to: moved), from: links)
        }
        reveal(moved, select: isCurrent(moved))
        return moved
    }

    private func picturesArrived(for note: URL) {
        if isCurrent(note) { editor.refreshLinks() }
    }

    private func isCurrent(_ url: URL) -> Bool {
        currentURL.map { FileNode.samePath($0, url) } ?? false
    }

    /// The open note, when it is the file or in the folder about to be renamed or moved.
    private func noteMoving(with url: URL) -> NoteDocument? {
        guard let note, FileNode.isSameOrInside(note.url, url) else { return nil }
        return note
    }

    /// A file Notebook renamed or moved, followed everywhere: by the notes open in it (`documents`, the main window's
    /// `document` among them) and the PDFs drawn on there (`drawings`), by what remembers files by their address, and
    /// in the sidebar, at once.
    private func moved(_ old: URL, to new: URL, listing: FileNode.Listing?, document: NoteDocument?, documents: [NoteDocument], drawings: [PDFDrawingSession]) {
        NoteDocument.endMoving(documents, from: old, to: new)
        PDFDrawingSession.endMoving(drawings, from: old, to: new)
        #if os(macOS)
        sidebar?.follow(from: old, to: new)
        #endif
        replacePath(old, with: new)
        relocations.append((old, new))
        recentMoves.append((LinkUpdate.Move(from: old, to: new), Date()))
        if !recentLinkTexts.isEmpty {
            recentLinkTexts = Dictionary(recentLinkTexts.map { (Self.relocated($0.key, from: old.path, to: new.path), $0.value) }) { a, _ in a }
        }
        // The open note in it, or it: its name, and the folder its pictures are in. Nothing else in the editor changes.
        if let note, document === note, let current = currentURL, FileNode.samePath(note.url, current) {
            editor.setTitle(note.url.deletingPathExtension().lastPathComponent)
            editor.folderMoved(to: note.url.deletingLastPathComponent())
            updateReminderLine()
        }
        let node = loadedNode(old)
        let kind = listing?.kind ?? node?.kind ?? .other
        // A file that couldn't be read at its new place keeps the dates it had, and with them its place in a date order.
        let kept = node.map { FileNode.Listing(url: new, kind: kind, isInCloud: $0.isInCloud, modified: $0.modified, created: $0.created, icon: $0.icon) }
        showChanges(in: [old.deletingLastPathComponent(), new.deletingLastPathComponent()], removing: [old],
                    adding: [listing ?? kept ?? FileNode.Listing(url: new, kind: kind)], carrying: node)
        // Search reads what is in a folder again only one folder at a time, as files change in it.
        if kind == .folder { index.refresh(folders: [new], deep: [new], locations: locations) }
    }

    /// A file's node, when its folder has been read: also for one that isn't there any more.
    private func loadedNode(_ url: URL) -> FileNode? {
        existingNode(for: url.deletingLastPathComponent())?.children?.first { FileNode.samePath($0.url, url) }
    }

    /// Files dropped on a folder: moved there from elsewhere in Notebook's locations, copied from anywhere else (or
    /// when `copying`, Option on the Mac).
    func drop(_ urls: [URL], into folder: URL, copying: Bool = false) {
        var moves: [URL] = []
        var copies: [URL] = []
        for url in urls {
            if location(containing: url) != nil, !copying {
                if !FileNode.samePath(url.deletingLastPathComponent(), folder) { moves.append(url) }
            } else {
                copies.append(url)
            }
        }
        let bring = { [self] in
            for url in moves { move(url, into: folder) }
            if !copies.isEmpty { copy(copies, into: folder) }
        }
        // Dropped together, they go back with one Undo.
        if moves.count + copies.count > 1 { undoTogether(bring) } else { bring() }
    }

    /// Files from outside the locations, copied into a folder.
    private func copy(_ copies: [URL], into folder: URL) {
        let changes = copies.map { _ in keepForUndo(FileChange(.make, "Copy")) }
        changeFiles { [self] follow in
            let folder = follow(folder)
            let sources = copies.map(follow)
            let made = await Task.detached(priority: .userInitiated) {
                sources.map { url -> (url: URL, listing: FileNode.Listing?, snapshot: FileSnapshot?)? in
                    let destination = FileOperations.uniqueURL(in: folder, name: url.deletingPathExtension().lastPathComponent, extension: url.pathExtension.isEmpty ? nil : url.pathExtension)
                    let accessing = url.startAccessingSecurityScopedResource()
                    defer { if accessing { url.stopAccessingSecurityScopedResource() } }
                    guard (try? FileManager.default.copyItem(at: url, to: destination)) != nil else { return nil }
                    NoteHistory.shared.made(destination)
                    return (destination, FileNode.listing(of: destination), FileSnapshot(of: destination))
                }
            }.value
            for (change, copy) in zip(changes, made) {
                change.made = copy?.snapshot
                changeDone(change, to: copy?.url)
            }
            if made.contains(where: { $0 == nil }) { beep() }
            showChanges(in: [folder], adding: made.compactMap { $0?.listing })
        }
    }

    /// Where a file can be moved: every folder of every location, in order, with how deep it is.
    func moveTargets(for url: URL) -> [(location: Location, folders: [(url: URL, name: String, depth: Int)])] {
        let source = url.standardizedFileURL.path
        return currentMoveFolders().targets.map { target in
            (target.location, target.folders.compactMap { folder in
                folder.depth >= 0 && (folder.path == source || folder.path.hasPrefix(source + "/")) ? nil : (folder.url, folder.name, folder.depth)
            })
        }
    }

    /// The folders Settings offers as the default folder: Move To's, with the Inbox among the first location's folders
    /// before its first note has made it.
    var defaultFolderChoices: [(location: Location, folders: [(url: URL, name: String, depth: Int)])] {
        defaultFolderChoices(inbox: inboxFolder)
    }

    func defaultFolderChoices(inbox: URL?) -> [(location: Location, folders: [(url: URL, name: String, depth: Int)])] {
        currentMoveFolders().targets.enumerated().map { number, target in
            var folders = target.folders.filter { FileNode.samePath($0.url, noteCreationFolder($0.url)) }
                .map { (url: $0.url, name: $0.name, depth: $0.depth) }
            let isShownElsewhere = inbox.flatMap { location(containing: $0) }.map { $0.id != target.location.id } ?? false
            if number == 0, let inbox, !isShownElsewhere, !folders.contains(where: { FileNode.samePath($0.url, inbox) }) {
                let name = inbox.lastPathComponent == "Notes" ? "Notes" : "Inbox"
                let place = folders.firstIndex { $0.depth == 0 && $0.name.localizedStandardCompare(name) == .orderedDescending } ?? folders.endIndex
                folders.insert((inbox, name, 0), at: place)
            }
            return (target.location, folders)
        }
    }

    /// What the folders Move To lists now were sorted from: when it changes, so do they.
    var moveFoldersInUse: MoveFolders.Key { currentMoveFolders().key }

    private var moveFoldersKey: MoveFolders.Key {
        MoveFolders.Key(folders: index.folderVersion, locations: locations, hidden: index.hiddenPaths)
    }

    /// Move To's folders as they are now. After folders came or went they are as they were for the moment it takes to
    /// sort the new ones, as the index itself is behind the disk for a moment; a folder hidden or a location added
    /// shows at once.
    private func currentMoveFolders() -> MoveFolders {
        _ = moveFoldersVersion
        let key = moveFoldersKey
        if let moveFolders, moveFolders.key.locations == key.locations, moveFolders.key.hidden == key.hidden {
            if moveFolders.key != key { prepareMoveFolders() }
            return moveFolders
        }
        let made = MoveFolders(key, folders: index.allFolders())
        moveFolders = made
        preparingMoveFolders = nil
        return made
    }

    /// Sorts Move To's folders again in the background, after folders came or went: for a whole iCloud Drive that is
    /// thousands of them.
    private func prepareMoveFolders() {
        let key = moveFoldersKey
        guard moveFolders?.key != key, preparingMoveFolders != key else { return }
        preparingMoveFolders = key
        let folders = index.allFolders()
        Task.detached(priority: .utility) {
            let made = MoveFolders(key, folders: folders)
            await MainActor.run {
                guard self.preparingMoveFolders == key else { return }
                self.preparingMoveFolders = nil
                self.moveFolders = made
                self.moveFoldersVersion += 1
            }
        }
    }

    /// Moves a file or folder to the Trash. The task says whether it could. On iPhone and iPad it goes from the lists at
    /// once, and the note you are in closes at once, its screen going back as its row goes; where a place has no
    /// Recently Deleted, you are asked whether to delete it for good, and it stays out of the lists while you are.
    @discardableResult
    /// `next`: the file to show if the one open goes, as the sidebar asks for the next row; else the last one before it.
    func trash(_ url: URL, next: URL? = nil) -> Task<Bool, Never> {
        guard !isLinkedFolder(url) else { beep(); return Task { false } }
        #if os(macOS)
        // Trashed from its own window, which closes: Undo is the main window's, and opens the window again.
        let closing = keyFileWindow.map { FileNode.isSameOrInside($0.url, url) } == true
        let change = keepForUndo(FileChange(.trash, "Move to Trash", from: url), in: closing ? mainUndoManager : nil)
        #else
        let change = keepForUndo(FileChange(.trash, "Move to Trash", from: url))
        let open = currentURL.flatMap { FileNode.isSameOrInside($0, url) ? $0 : nil }
        if open != nil { closeThrownAway() }
        beginLeaving(url)
        #endif
        return changeFiles { [self] follow in
            // Out of the lists under the name a rename before this gave it, too (`replacePath`).
            let url = follow(url)
            var remembered = remembered(url)
            #if os(iOS)
            // Closed already, it opens again with Undo all the same.
            if let open { remembered.openFile = follow(open) }
            #endif
            change.remembered = remembered
            let trashed = await trashNow(url, next: next.map(follow))
            // Its versions wait in the History's Trash, for Undo, and a note made under its name starts without them.
            if trashed.done { NoteHistory.shared.trash(url, as: remembered.history) }
            // Moved to the Trash with nowhere to say it went, it can't be put back.
            changeDone(change, from: url, to: trashed.place)
            if !trashed.done { beep() }
            #if os(iOS)
            if !trashed.done, FileManager.default.fileExists(atPath: url.path) {
                // Deleted for good next, once you say so: Undo brings it back from there as it was now, open.
                rememberedForDeleting[url.path] = change.remembered
                deleteQuestions.ask(url)
            } else {
                endLeaving(url, animated: !trashed.done)
            }
            #endif
            return trashed.done
        }
    }

    /// Moves a file or folder to the Trash, in a change to files under way: closed first when it is open, or the open
    /// note is in it. Says where in the Trash it went.
    func trashNow(_ url: URL, next: URL? = nil) async -> (done: Bool, place: URL?) {
        let wasCurrent = currentURL.map { FileNode.isSameOrInside($0, url) } ?? false
        if wasCurrent { closeThrownAway() }
        #if os(macOS)
        // Their own windows close; what was typed there is saved first.
        FileWindows.shared.close(atOrInside: url)
        #endif
        // What was typed in notes there goes along to the Trash, rather than coming back where they were, and what
        // was drawn in PDFs there, a save under way too: Undo of a new handwritten note looks at it as written.
        await NoteDocument.save(atOrInside: url)
        await PDFDrawingSession.save(atOrInside: url)
        let trashed = await Task.detached(priority: .userInitiated, operation: { FileOperations.moveToTrash(url) }).value
        guard trashed.done else { return trashed }
        thrownAway(url)
        #if os(macOS)
        if wasCurrent, currentURL == nil {
            if let next, !FileNode.isSameOrInside(next, url), FileManager.default.fileExists(atPath: next.path) {
                open(next)
            } else if let previous = history.last(where: { !FileNode.samePath($0, url) && FileManager.default.fileExists(atPath: $0.path) }) {
                open(previous, recordHistory: false)
            }
        }
        #endif
        return trashed
    }

    /// Closes the open note, which goes to the Trash or is deleted, or is in a folder that does: what was typed is
    /// saved first (`NoteDocument.save(atOrInside:)`). On iPhone and iPad its screen keeps a picture of it as it goes.
    private func closeThrownAway() {
        #if os(iOS)
        keepSnapshot()
        #endif
        note?.close()
        note = nil
        currentURL = nil
    }

    #if os(iOS)
    /// Deletes for good, after you agreed to it: only where there is no Recently Deleted. Undo still brings it back
    /// while Notebook is open. It is out of the lists until it is done.
    func deleteImmediately(_ url: URL) {
        let change = keepForUndo(FileChange(.trash, "Delete", from: url))
        change.forGood = true
        beginLeaving(url)
        changeFiles { [self] follow in
            let asked = url
            let url = follow(url)
            let known = rememberedForDeleting.removeValue(forKey: url.path) ?? rememberedForDeleting.removeValue(forKey: asked.path)
            let remembered = known ?? remembered(url)
            change.remembered = remembered
            let deleted = await deleteNow(url)
            if deleted.done { NoteHistory.shared.trash(url, as: remembered.history) }
            changeDone(change, from: url, to: deleted.place)
            if !deleted.done { beep() }
            endLeaving(url, animated: !deleted.done)
        }
    }

    /// Deletes for good, in a change to files under way, and says where it waits for Undo, if anywhere.
    func deleteNow(_ url: URL) async -> (done: Bool, place: URL?) {
        if let current = currentURL, FileNode.isSameOrInside(current, url) { closeThrownAway() }
        await NoteDocument.save(atOrInside: url)
        await PDFDrawingSession.save(atOrInside: url)
        let deleted = await Task.detached(priority: .userInitiated, operation: { FileOperations.delete(url) }).value
        if deleted.done { thrownAway(url) }
        return deleted
    }

    /// The answer to "Delete?", which sends the note to the Trash or leaves it, or to "Delete immediately?": deleted for
    /// good, or back in the lists where it was. Then the next file waiting for a question, once this alert has gone.
    func answerDeleting(_ url: URL, delete: Bool) {
        let confirming = deleteQuestions.isConfirming
        deleteQuestions.answered(url)
        if confirming {
            askingBeforeTrashing.remove(url.standardizedFileURL.path)
            // Where it can't go to the Trash, "Delete immediately?" comes next, after this alert.
            if delete { trash(url) }
        } else {
            if delete { deleteImmediately(url) } else { rememberedForDeleting[url.path] = nil }
            endLeaving(url, animated: !delete)
        }
        Task {
            // Once the alert has gone: one asked for meanwhile wouldn't show.
            try? await Task.sleep(for: .seconds(0.5))
            deleteQuestions.gone()
        }
    }
    #endif

    /// Takes a file out of the lists, with the animation of the swipe or menu that asked, until `endLeaving`.
    func beginLeaving(_ url: URL) {
        let key = HiddenFolders.withoutPrivate(url.standardizedFileURL.path)
        withAnimation { leaving[key, default: 0] += 1 }
    }

    /// The file has gone from where it was, or is to show again, `animated` sliding back in, as it couldn't go.
    func endLeaving(_ url: URL, animated: Bool = false) {
        let key = HiddenFolders.withoutPrivate(url.standardizedFileURL.path)
        guard let count = leaving[key] else { return }
        if animated {
            withAnimation { leaving[key] = count > 1 ? count - 1 : nil }
        } else {
            leaving[key] = count > 1 ? count - 1 : nil
        }
    }

    /// Whether a file is on its way to the Trash, or in a folder that is: the lists leave it out.
    func isLeaving(_ url: URL) -> Bool {
        guard !leaving.isEmpty else { return false }
        let path = HiddenFolders.withoutPrivate(url.standardizedFileURL.path)
        return leaving.keys.contains { path == $0 || path.hasPrefix($0 + "/") }
    }

    /// Whether a file has gone to the Trash or is on its way there, itself or a folder it was in, for lists that don't
    /// follow the folders: search, which may find it until its folder has been read again. One back at its place, put
    /// back from the Trash, is there.
    func isThrownAway(_ url: URL) -> Bool {
        if isLeaving(url) { return true }
        guard !thrownAwayPaths.isEmpty else { return false }
        let path = HiddenFolders.withoutPrivate(url.standardizedFileURL.path)
        return thrownAwayPaths.contains { path == $0 || path.hasPrefix($0 + "/") } && !FileManager.default.fileExists(atPath: url.path)
    }

    /// A file thrown away: forgotten everywhere, and gone from the sidebar at once.
    private func thrownAway(_ url: URL) {
        hiddenFolderMoved(from: url, to: nil)
        reminderMoved(from: url, to: nil)
        defaultFolderMoved(from: url, to: nil)
        favorites.removeAll { HiddenFolders.withoutPrivate($0) == HiddenFolders.withoutPrivate(url.path) }
        if !temporaryLocations { UserDefaults.standard.set(favorites, forKey: "favorites") }
        thrownAwayPaths.insert(HiddenFolders.withoutPrivate(url.standardizedFileURL.path))
        widgetNoteThrownAway(url)
        showChanges(in: [url.deletingLastPathComponent()], removing: [url])
    }

    @discardableResult
    func duplicate(_ url: URL) -> Task<URL?, Never> {
        guard !isLinkedFolder(url) else { beep(); return Task { nil } }
        let change = keepForUndo(FileChange(.make, "Duplicate"))
        return changeFiles { [self] follow in
            let url = follow(url)
            let result = await Task.detached(priority: .userInitiated) { () -> (url: URL, listing: FileNode.Listing?, snapshot: FileSnapshot?)? in
                guard let copy = FileOperations.duplicate(url) else { return nil }
                return (copy, FileNode.listing(of: copy), FileSnapshot(of: copy))
            }.value
            change.made = result?.snapshot
            changeDone(change, to: result?.url)
            guard let copy = result?.url else {
                beep()
                return nil
            }
            showChanges(in: [url.deletingLastPathComponent()], adding: result?.listing.map { [$0] } ?? [])
            reveal(copy, select: false)
            return copy
        }
    }

    func copyLink(_ url: URL) {
        let name = FileKind(url: url, isDirectory: false) == .note ? url.deletingPathExtension().lastPathComponent : url.lastPathComponent
        copyToPasteboard("[[\(name)]]")
    }

    #if os(macOS)
    func revealInFinder(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    /// Opens a file apart from this window, as a double-click in the Finder does: a note in a window of its own, any
    /// other file in the app the Mac has for it (Preview, QuickTime Player).
    func openOnItsOwn(_ url: URL) {
        guard FileKind(url: url, isDirectory: false) != .note else { return FileWindows.shared.open(url) }
        // Without waiting for the app; when there is none, the system says so and offers to choose one.
        NSWorkspace.shared.open(url, configuration: NSWorkspace.OpenConfiguration())
    }

    /// The app a file opens in on its own, by name: "Preview".
    func appName(opening url: URL) -> String? {
        guard let app = NSWorkspace.shared.urlForApplication(toOpen: url) else { return nil }
        let name = FileManager.default.displayName(atPath: app.path)
        return name.hasSuffix(".app") ? String(name.dropLast(4)) : name
    }

    /// Runs a command of the main window in it: brought to the front, or opened again first when it was closed, so what
    /// the command shows (a new note, search) is there, and its Undo is the window's. A new note made behind a note's
    /// own window seemed not to come.
    func inMainWindow(_ action: @escaping () -> Void) {
        if isMainWindowOpen {
            // The sidebar is in the main window whatever it shows.
            if sidebar?.outline.window?.isKeyWindow != true { showWindow?() }
            workingInMainWindow()
            return action()
        }
        waitingForWindow.append(action)
        showWindow?()
    }

    /// The main window opened (again): the commands given while it was closed run, once its views are in it.
    func mainWindowOpened() {
        isMainWindowOpen = true
        DispatchQueue.main.async { [self] in
            moveUndoToMainWindow()
            let waiting = waitingForWindow
            waitingForWindow = []
            if !waiting.isEmpty { workingInMainWindow() }
            waiting.forEach { $0() }
        }
    }

    /// The main window is the one you work in from now, before AppKit says so as it comes to the front: what its
    /// command does (a new note) is kept for Undo there, not in the note's own window it came from.
    private func workingInMainWindow() {
        keyFileWindow = nil
        if keyFileNote != nil { keyFileNote = nil }
        if isOtherWindowInFront { isOtherWindowInFront = false }
        // Then as AppKit has it, in case the main window didn't come to the front after all.
        DispatchQueue.main.async {
            if let window = NSApp.mainWindow { FileWindows.becameMain(window) }
        }
    }

    /// The main window is the one you are working in: open, with no note's own window or Settings in front of it.
    var isMainWindowInFront: Bool { keyFileNote == nil && isMainWindowOpen && !isOtherWindowInFront }

    /// A note you can see, for Print and Export: in a note's own window, or the main window's while that is in front.
    var hasVisibleNote: Bool { keyFileNote != nil || isMainWindowInFront && note != nil }

    /// The window SwiftUI shows this scene in, the one with the sidebar.
    func isMainWindow(_ window: NSWindow) -> Bool {
        window === sidebar?.outline.window || window.identifier?.rawValue.hasPrefix("main") == true
    }

    /// The note in the window you are working in, also with a sheet over it: a note's own window's, or this window's.
    /// None with Settings in front or this window closed.
    func activeEditor() -> (editor: EditorController, title: String, window: NSWindow?)? {
        if keyFileNote != nil, let controller = keyFileWindow {
            return (controller.editor, controller.url.deletingPathExtension().lastPathComponent, controller.window)
        }
        guard isMainWindowInFront, note != nil else { return nil }
        return (editor, currentTitle, editor.textView.window)
    }

    func export(as format: NoteExporter.Format) {
        guard let active = activeEditor() else { NSSound.beep(); return }
        NoteExporter.export(active.editor, title: active.title, as: format, from: active.window)
    }

    func printNote() {
        guard let active = activeEditor() else { NSSound.beep(); return }
        NoteExporter.print(active.editor, title: active.title, from: active.window)
    }
    #endif

    /// The open file's name as you read it: notes without their extension.
    var currentTitle: String {
        if showsTodos { return todosTitle }
        if showsFavorites { return "Favorites" }
        guard let currentURL else { return "Notebook" }
        if let name = newName(for: currentURL) { return name }
        return FileKind(url: currentURL, isDirectory: false) == .note ? currentURL.deletingPathExtension().lastPathComponent : currentURL.lastPathComponent
    }

    /// Saves everything; called when the app goes to the background or (`quitting`) quits, when drawings are written
    /// before it goes on and the notes are left: quitting waits for them to be written (`NoteDocument.isWriting`).
    public func saveAll(quitting: Bool = false) {
        if quitting {
            guard !hasQuit else { return }
            hasQuit = true
        }
        editor.saveDrawingsNow(waiting: quitting)
        // A to-do just added and still without words goes, as it would once done; quitting waits for it.
        if quitting, let editing = todoEditing, editing.added != nil, editing.isEmpty {
            editing.end()
            dropNewTodo(editing.current)
        } else {
            todoEditing?.commit(now: quitting)
        }
        #if os(macOS)
        FileWindows.shared.saveAll(quitting: quitting)
        #endif
        // Not as the app quits, which wouldn't wait for it: the next launch reads what changed.
        if !quitting { index.keepChanges() }
        defer {
            // Versions are written in the background; the app waits for them a moment at most as it quits.
            if quitting { NoteHistory.shared.waitUntilWritten(timeout: 1) }
        }
        guard let note else { return }
        note.update(text: editor.text)
        // You stopped writing for now: what you wrote is kept as a version.
        note.keepCopyOfChanges()
        #if os(macOS)
        if quitting { trashAsQuitting(note) }
        #endif
        // A conflict met as it quits can't be asked about: it keeps both.
        if quitting { note.close() } else { note.saveNow() }
    }

    func resolveConflict(_ resolution: NoteDocument.Resolution) {
        guard let note else { return }
        let text = note.resolve(resolution)
        editor.reload(text: text)
    }

    // MARK: - Quick Look

    func quickLook(_ url: URL) {
        #if os(macOS)
        QuickLookPanel.shared.show(url)
        #else
        quickLookURL = url
        #endif
    }

    // MARK: - What the window shows

    /// Something that couldn't be done: an alert, on the Mac over the window, or over a note's own window when that is
    /// the one in front, where it was asked for.
    func report(_ title: String, _ message: String) {
        report(Problem(title: title, message: message))
    }

    /// The same, with what the alert offers to do about it beside an OK.
    func report(_ problem: Problem) {
        #if os(macOS)
        let alert = NSAlert()
        alert.messageText = problem.title
        alert.informativeText = problem.message
        if problem.removableLocation != nil {
            alert.addButton(withTitle: "Remove from Sidebar").hasDestructiveAction = true
            alert.addButton(withTitle: "Keep")
        }
        present(alert) { [weak self] in self?.answer(problem, removing: problem.removableLocation != nil && $0 == .alertFirstButtonReturn) }
        #else
        self.problem = problem
        #endif
    }

    /// The button chosen in a problem's alert: `removing` takes the location it offers to remove out of Notebook.
    func answer(_ problem: Problem, removing: Bool) {
        #if os(iOS)
        if self.problem?.id == problem.id { self.problem = nil }
        #endif
        if removing, let id = problem.removableLocation, locations.contains(where: { $0.id == id }) { removeLocation(id) }
    }

    #if os(macOS)
    /// Shows an alert where `report` does, and hands over the button chosen.
    func present(_ alert: NSAlert, then answer: ((NSApplication.ModalResponse) -> Void)? = nil) {
        let front = NSApp.orderedWindows.first { $0.isVisible && !($0 is NSPanel) }
        let fileWindow = front?.windowController is FileWindowController ? front : nil
        if let window = fileWindow ?? editor.textView.window ?? NSApp.mainWindow ?? front {
            alert.beginSheetModal(for: window) { answer?($0) }
        } else {
            answer?(alert.runModal())
        }
    }
    #endif

    /// Something that couldn't be done that nobody asked for just now, as what was shared to Notebook while it was
    /// closed: told once Notebook is in front, never as an alert of its own while it runs in the background without a
    /// window, as after a launch at login.
    func reportInFront(_ title: String, _ message: String) {
        reportInFront(Problem(title: title, message: message))
    }

    func reportInFront(_ problem: Problem) {
        inFront { [weak self] in self?.report(problem) }
    }

    /// Does `show` at once when Notebook is in front with a window, else once it is: not as an alert of its own before
    /// the window is up, as at launch.
    func inFront(_ show: @escaping () -> Void) {
        #if os(macOS)
        guard NSApp.isActive, hasWindowInFront else {
            reportsWaiting.append(show)
            if reportsObservers.isEmpty {
                for name in [NSApplication.didBecomeActiveNotification, NSWindow.didBecomeMainNotification] {
                    reportsObservers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                        // Once its window is up.
                        DispatchQueue.main.async {
                            MainActor.assumeIsolated {
                                guard let self, NSApp.isActive, self.hasWindowInFront else { return }
                                self.showReportsWaiting()
                            }
                        }
                    })
                }
            }
            return
        }
        #endif
        show()
    }

    #if os(macOS)
    private var hasWindowInFront: Bool {
        NSApp.windows.contains { $0.isVisible && !($0 is NSPanel) }
    }

    /// What waited for Notebook to come to the front.
    func showReportsWaiting() {
        let waiting = reportsWaiting
        reportsWaiting = []
        for show in waiting { show() }
    }
    #endif

    /// Opens the folders down to a file in the sidebar, and selects it there: once they have been read, then `done`.
    func reveal(_ url: URL, select: Bool, then done: (() -> Void)? = nil) {
        revealing = url
        readFolders(to: url) { [weak self] in
            guard let self, self.revealing == url else { return }
            #if os(macOS)
            sidebar?.reveal(url, select: select)
            #else
            revealRequest = (url, select, UUID())
            #endif
            done?()
        }
    }

    func sidebarReloadAll() {
        #if os(macOS)
        sidebar?.reloadAll()
        #else
        treeVersion += 1
        #endif
    }

    /// A file's row while it is renamed: its new name, and its old one again if it couldn't be renamed. The lists on
    /// iPhone and iPad follow `newNames` by themselves.
    private func sidebarShowName(of url: URL) {
        #if os(macOS)
        sidebar?.showName(of: url)
        #endif
    }

    /// Folders whose files changed. The lists on iPhone and iPad slide rows to their new places, with `animated`: not
    /// for a folder read for the first time, whose files are just there.
    private func sidebarReload(_ nodes: [FileNode], animated: Bool = true) {
        #if os(macOS)
        sidebar?.reload(nodes)
        #else
        if animated {
            withAnimation { treeVersion += 1 }
        } else {
            treeVersion += 1
        }
        #endif
    }
}

/// Something that couldn't be done, and why.
public struct Problem: Identifiable, Equatable {
    public let id = UUID()
    public var title: String
    public var message: String
    /// A location in the sidebar that the alert offers to remove, beside keeping it: one Notebook can't read.
    public var removableLocation: UUID?
}

// MARK: - EditorControllerDelegate

extension Workspace: EditorControllerDelegate {
    public func editorTextDidChange(_ editor: EditorController) {
        // The note takes the text from the editor when it needs it, not with every key.
        note?.typed(in: editor)
        #if os(iOS)
        if freshNote != nil, note?.isEmpty == false { freshNote = nil }
        #endif
    }

    public func editorOutlineDidChange(_ editor: EditorController) {
        outline = editor.outline
        stats = editor.stats
    }

    /// To-dos scrolled its title up under the toolbar, or back.
    func todosTitleScrolled(away: Bool) {
        if showsTodos || showsFavorites, isTitleScrolledAway != away { isTitleScrolledAway = away }
    }

    public func editorPositionDidChange(_ editor: EditorController) {
        if currentHeading != editor.currentHeading { currentHeading = editor.currentHeading }
        if isTitleScrolledAway != editor.isTitleScrolledAway { isTitleScrolledAway = editor.isTitleScrolledAway }
    }

    public func editorDrawingDidChange(_ editor: EditorController) {
        if isDrawing != editor.isDrawing { isDrawing = editor.isDrawing }
        if canUndoDrawing != editor.canUndoDrawing { canUndoDrawing = editor.canUndoDrawing }
        if canRedoDrawing != editor.canRedoDrawing { canRedoDrawing = editor.canRedoDrawing }
    }

    public func editorEditingDidChange(_ editor: EditorController) {
        #if os(iOS)
        // Asked once the focus has settled, so going from the title to the text doesn't count as stopping.
        DispatchQueue.main.async { [weak self] in
            let editing = editor.isFocused || editor.isEditingTitle
            if self?.isEditing != editing { self?.isEditing = editing }
        }
        #endif
    }

    public func editor(_ editor: EditorController, open target: LinkTarget.Kind) {
        switch target {
        case .url(let string):
            if let url = URL(string: string), url.scheme != nil { openExternally(url) }
        case .file(let url):
            if FileManager.default.fileExists(atPath: url.path) { open(url) } else { beep() }
        case .note(let target):
            if let url = index.resolve(target, from: currentURL) {
                open(url)
            } else if let folder = currentURL?.deletingLastPathComponent() ?? folderForNewNote {
                // A link to a note that doesn't exist yet makes it.
                let name = target.components(separatedBy: "#").first ?? target
                Task {
                    if await newNote(in: folder, title: name).value != nil { editor.focusText() }
                }
            }
        }
    }

    public func editor(_ editor: EditorController, quickLook url: URL) {
        quickLook(url)
    }

    #if os(iOS)
    public func editor(_ editor: EditorController, mayWriteIn folder: URL) -> Bool {
        FolderAccess.mayWrite(in: folder)
    }

    public func editor(_ editor: EditorController, askToWriteIn folder: URL) async -> Bool {
        await FolderAccess.ask(for: folder, to: "keep this note's pictures and drawings next to it")
    }
    #endif

    public func editor(_ editor: EditorController, commitTitle title: String) {
        guard let note else { return }
        let current = note.url.deletingPathExtension().lastPathComponent
        // A new note's title left empty keeps its placeholder, rather than "Untitled" to type over.
        if title.isEmpty, note.isNew { return }
        let wanted = title.isEmpty ? current : title
        if wanted.isEmpty || FileOperations.fileName(from: wanted) == current {
            editor.setTitle(current)
            return
        }
        #if os(iOS)
        // A note opened from another app came without its folder, which renaming it needs. The name typed stays
        // while Notebook asks for it.
        let folder = note.url.deletingLastPathComponent()
        if !FolderAccess.mayWrite(in: folder) {
            let url = note.url
            Task {
                let given = await FolderAccess.ask(for: folder, to: "rename this note")
                if self.note === note {
                    if given { self.editor(editor, commitTitle: title) } else { editor.setTitle(current) }
                } else if given {
                    // Named on the way out (Back), it is renamed all the same.
                    rename(url, to: wanted)
                }
            }
            return
        }
        #endif
        let renaming = rename(note.url, to: wanted, updatingLinks: !note.isNew)
        note.isNew = false
        Task {
            // The name typed stays while the file is renamed; it goes back only when the name was taken.
            if await renaming.value == nil, self.note === note { editor.setTitle(note.url.deletingPathExtension().lastPathComponent) }
        }
    }

    public func editor(_ editor: EditorController, suggestionsFor query: String) -> [LinkSuggestion] {
        index.linkSuggestions(query, from: currentURL)
    }

    public func editor(_ editor: EditorController, resolve target: String) -> URL? {
        index.resolve(target, from: currentURL)
    }

    public func editor(_ editor: EditorController, linkTo url: URL) -> FileLink? {
        libraryLink(to: url, from: currentURL)
    }

    public func editorNoteName(_ editor: EditorController) -> String {
        currentURL?.deletingPathExtension().lastPathComponent ?? "Note"
    }

    public func editorShowReminder(_ editor: EditorController) {
        guard let currentURL, note != nil else { return }
        askForReminder(currentURL)
    }

    public func editor(_ editor: EditorController, showTodoReminderOnLine line: Int, part: TodoPart) {
        guard let currentURL, note != nil else { return }
        askForTodoReminder(in: editor, url: currentURL, line: line, part: part)
    }

    public func editor(_ editor: EditorController, tickedRepeatingTodo source: String, line: Int, next: String) {
        guard let currentURL, note != nil else { return }
        repeatingTodoTicked(in: currentURL, line: line, source: source, next: next)
    }
}
