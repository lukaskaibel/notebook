# Changelog

Everything users would notice, newest first. The format follows [Keep a Changelog](https://keepachangelog.com), and
versions follow [semantic versioning](https://semver.org).

## [Unreleased]

### Added

- On the Mac, To-dos can have the month beside it: the calendar button at the end of the toolbar, View › Show Calendar
  or ⌃⌘I opens it on the right. A dot marks every day with an open to-do or a note reminder, `‹`, `›` and Today move
  through the months, and a click on a day lists its to-dos and reminders under the month, to tick or open. Drag a
  to-do from the list onto a day and its date moves in its note, keeping the time it had; ⌘Z puts the old date back.
  With To-dos limited to a folder, the month shows only that folder's. It starts closed and stays as you leave it.

### Changed

- On the Mac, the outline on the right reaches the top of the window, as the sidebar on the left does: the toolbar ends
  at its edge and its button sits above it. With the outline hidden, the button is at the end of the toolbar, where it
  was.

### Fixed

- On the Mac, text dropped next to a table, picture or file card goes in as a paragraph of its own, before or after it.
  It used to end up in the table's last row, or in its first when it was dragged from the same note.
- In tables, the caret in Hebrew or Arabic text sits at the letter you click, and at the start of a word on its
  right, also beside vowel points and emoji.
- In the outline, a title or heading in Hebrew or Arabic lines up on the right and is indented from there, while
  English ones stay on the left, also within one note.
- On iPhone and iPad, a folder chosen with Choose a Folder or Open Folder shows its notes again. Since 1.3.0 Notebook
  gave up the access the Files app's picker gives right after you chose the folder, so it couldn't read it and showed
  it as Empty, also after Notebook was quit. A folder Notebook can't read now says so, with Choose Again…, which opens
  the picker at it: tap Open there and its notes show, also for a folder you chose with 1.3.0 or 1.4.0.
- On iPhone and iPad, with your notes kept on the iPhone or iPad itself, a new note made outside a folder goes to a
  Notes folder there instead of Inbox. iOS keeps that Inbox for the files other apps send Notebook, from Mail or
  AirDrop, and an app can't add files to it. In iCloud Drive or a folder you chose, Inbox stays where they go.
- When a new note can't be made, the alert says why, such as no permission or a full disk, where it only said that
  Notebook couldn't write in the folder. A new note never takes the place of a file that came under the same name at
  the same moment, from another device, say.
- In the outline on iPhone and iPad, Remind Me opens in a sheet, as it does from a note's menu, so its times and buttons
  stay inside the window.
- On iPhone and iPad, a folder chosen in the picker that isn't there any more, or is in an app that wants you to sign in
  first, says so, rather than that its app gives other apps only single files.

## [1.4.0] – 2026-11-29

A question before a note with something in it is deleted; on iPad, Apple Pencil starting a drawing anywhere in a
note; To-dos for one folder; single files from apps such as Nextcloud on iPhone and iPad; and writing on PDFs that
stays ink, and sharp, in Preview and Files.

### Added

- Deleting a note with something in it now asks first, on the Mac, iPhone and iPad, from a menu, a swipe, ⌘⌫ or ⌘K, and
  the note stays where it is until you answer. An empty note, or one with only spaces, goes right away as before, and
  so does a handwritten note with nothing on its page. Turn off Ask before deleting notes in Settings to delete every
  note at once.
- On iPad, write with Apple Pencil anywhere in a note and a drawing starts there, without pressing the pencil first:
  on an empty line, below the line or table you wrote on, or in the drawing you touched. A tap with Apple Pencil still
  puts the caret in the text. Scribble no longer turns writing in a note's text into typed text, or pulls a stroke
  into the text while you draw; it still works in the title.
- Show To-dos in a folder's menu lists only the to-dos in that folder and the folders in it, by day as To-dos always
  does, on the Mac, iPhone and iPad. The folder's name shows under the title, each row says which folder and note it is
  in, and the × next to the name, the To-dos tile, ⇧⌘R and ⌘K show every to-do again. New To-do there adds to a note
  called To-dos in the folder, made the first time.
- Open File on iPhone and iPad, in the ⋯ menu, as Open a File on the first screen, and with ⌘O on a keyboard, opens
  one file or several from anywhere the Files app reaches, for apps such as Nextcloud that give other apps their files
  but not their folders. A file in no folder you opened is kept under Files, below the folders, and in Recent, and
  opens again after Notebook is quit; one handed over by another app is kept the same way. Its menu has Remove from
  Notebook, which leaves the file where it is, instead of Rename, Move To, Duplicate and Delete, which need its
  folder, and a new note made while it is open goes to the default folder. Notebook shows them even with no folder
  opened, and when a folder you choose turns out to be such an app's, the alert now says to use Open File.
- Search and ⌘K on iPhone and iPad find the files kept under Files, by name and by what is in them, under Files, and
  a `[[link]]` to one of them finds it, so Copy Link is back in their menus. What you write in one, or the app it
  comes from changes, is read again: as Notebook saves it, and as Notebook comes back to the front. To-dos still lists
  only the notes in your folders.
- Delete in an empty row of a table marks the row in red, with a Delete Row button in it; Delete again, or the button,
  deletes it, and the caret goes to the end of the row above, as Delete on an empty line takes you to the line above.
  In a row that holds something, an empty column is marked instead, and in a table with nothing in it the whole table.
  Typing, moving the caret, a click or Escape leaves it. On the Mac, iPhone and iPad; on the Mac, holding Delete down
  doesn't go on to delete it.
- ⌥⌘⌫ deletes the row you're in and ⌃⌘⌫ the column, as in Numbers, on the Mac and on an iPad with a keyboard. The
  menus of a row's and a column's handle have Clear, which empties its cells and keeps the table as it is.
- Arrows and dashes in Markdown notes look like what they stand for, as they already did in AsciiDoc notes: `->` shows
  as →, `<-` as ←, `<->` as ↔, `-->` as a long ⟶, `=>` as ⇒ and `<=>` as ⇔; `--` between words as an en dash (–) and
  `---` as an em dash (—); `...` as an ellipsis (…); and `<=`, `>=`, `!=` and `+-` as ≤, ≥, ≠ and ±. The file keeps
  what you typed, and next to the caret it shows. Not in code, maths or a link's address, nor in a longer run such as
  `--->` or an option like `--force`; a backslash in front keeps one as it is. `->` can start a line: the `>` takes
  back the bullet that the `-` made.

### Changed

- A note you leave with no text in it, or only spaces and empty lines, is deleted, whatever its name and however
  long it has been there, not only a new note left as it came. A new one goes as if you had never made it; any other
  goes to the Trash, or Recently Deleted on iPhone and iPad, and Undo brings it back. Its card fades out of Recent as
  you leave it, and the others close up; while the pointer is on the cards they wait until it has left, so the card
  you clicked stays under it. A note with a reminder or a star stays, and so does one written in on another device
  meanwhile. The switch in Settings is now Delete notes left empty, on as before.
- What you write on a PDF in Notebook is ink in Preview, Files and Quick Look as well, as their own Markup's is: there
  you can erase it stroke by stroke, and they draw it sharp. Before, they took it for a picture. Strokes written with
  an earlier version become ink there with the next change you make to the PDF in Notebook.

### Fixed

- In Dark Mode, the notes in Recent's cards are dark too, as the notes themselves are, instead of bright white pages.
  On iPhone and iPad the cards also follow a switch between light and dark at once, where they kept the look they had.
- On iPhone, a tap on the To-dos tile opened Favorites; it opens To-dos now.
- On iPhone, going back to the first screen with a swipe no longer makes Recent's cards grow and shrink as the finger
  moves: they keep their size and slide in with the screen.
- With a mouse connected, or scroll bars set to always show, Recent in the Mac's sidebar no longer has a scroll bar
  under its cards, and the tops of the cards are no longer cut off.
- Handwriting no longer gets blurrier each time a PDF goes back and forth between Notebook and Preview. When Preview
  saved, it kept only the look of what Notebook had written and dropped the strokes, so Notebook showed that writing
  blurry when zoomed and couldn't change it any more; and a save in Notebook could leave only a picture of what
  Preview had written. Now Notebook keeps its strokes where Preview keeps its own, and both stay strokes on both
  sides, on iPhone, iPad and the Mac.
- Writing done with Notebook 1.3 or earlier, on a PDF that was then saved in Preview on iPhone or iPad, is sharp in
  Notebook again and can be erased and changed with the pen. Preview had dropped the strokes and kept only how they
  look, so Notebook showed that writing blurry when zoomed, couldn't change it, and put new writing on that page next
  to it. Notebook now reads the strokes back from that look, as they were, in their colours and widths, and the next
  change you make to the PDF stores them so Preview keeps them. What can't be read back is which pen drew them, and
  the pressure and tilt.
- Broad marker and fountain pen strokes at the outer edge of your writing on a PDF are no longer cut off in other PDF
  apps. Writing already in a PDF is put right with the next change you make to the PDF in Notebook.
- Handwriting that Preview on iPhone and iPad adds to a PDF shows in Notebook as sharp as the text, at any zoom, and
  can be erased and changed with the pen. Notebook showed Preview's picture of it, a little blurry, and couldn't change
  it.
- Adding or deleting a table's row or column no longer moves the note: deleting the last row or column with the caret
  in it scrolled the note by about the table's height, on the Mac, iPhone and iPad. The table's top now stays where it
  is on the screen.
- Recent starts at its first card again when the note you opened last has moved to the front, also when that
  happened out of sight, as you read the note on the iPhone. Before, the row came back scrolled one card in, with the
  note's card hidden before the edge.
- On iPhone and iPad, touching and holding a card in Recent lifts only that card for its menu, as Files and Notes do,
  and leaves the others in place behind it. Before, the whole row of cards came out with it, though the menu was the
  one card's.

## [1.3.0] – 2026-11-13

Tables you type in as in Notes; AsciiDoc notes; Quick Look and thumbnails that show a note as Notebook does; the
toolbar, the first screen and the icon laid out as in Apple's own apps; and typing that stays light in long notes.

### Added

- Tables stay tables while you type in them, as in Notes, on the Mac, iPhone and iPad. You type in a table's cells:
  the one you're in has a ring, and only the marks of what you write there show, next to the caret. A handle on top of
  the column you're in and one beside the row open their menus, to add a column left or right of it, align it or
  delete it, and to add a row above or below or delete it; on iPhone and iPad they are the system's edit menu. With the
  pointer over a table, a + along its right and bottom edges adds a column or a row. ⌥⌘↑ and ⌥⌘↓ add a row, ⌥⌘← and
  ⌥⌘→ a column, and the arrow keys go from cell to cell; Format › Table, Table in the toolbar and the right-click menu
  have the same. On iPhone and iPad, Table is in the bar above the keyboard, and Next Cell next to it while you're in a
  table. A `|` typed or pasted in a cell stays in it, and the file stays plain Markdown.
- Settings › Text › Edit tables as Markdown, off unless you turn it on: a table you click into shows its Markdown, the
  bars between its cells and the dashes under its header, as it did before.
- Table, in the toolbar and in Format › Table › Insert Table (⌥⌘T, also on an iPad with a keyboard), puts an empty
  table of two columns in a note, a header and one row, with the caret in its first cell, as in Notes: on an empty
  line, or under the line you're on, with empty lines around it so other apps read it as a table too. In a note you
  haven't clicked into, it goes at the end, as Checklist does. AsciiDoc notes don't have it; their tables are typed.
- Notebook asks for a rating on the App Store, with the system's own prompt, once you have used it on three days: only
  as you finish something, when you leave a note you wrote in or a to-do you ticked in To-dos has gone, never as it
  opens or as you start a new note, and at most once a version and two months apart (the system shows it at most three
  times a year). Rate Notebook on the App Store is always there too, in the app menu on the Mac and at the end of
  Settings on iPhone and iPad.
- On the Mac, a caret shows where what you drag over a note will go, as in Notes. A picture, drawing or file card of the
  note goes on a line of its own, so its caret sits at the start of the line it will go before, or at the end of the
  one it will go after, and next to a picture or table as tall as it; files, pictures and text from the Finder, other
  apps or another note show it where the pointer is.
- AsciiDoc notes. A `.adoc` file is a note like a Markdown one, on the Mac, iPhone and iPad: shown as it reads while
  you type, its marks next to the caret. Section titles, lists and checklists, terms and their descriptions, `NOTE:`
  and `[WARNING]` blocks as callouts, examples and sidebars as boxes, tables with their column widths and cells over
  several lines, source blocks with highlighting, pictures, and `include::` as a card of the file. The header's
  attributes fold into one line, a block's `[source,python]` until the caret comes to it, lines wrapped by hand run on
  as one paragraph, and ` -- ` reads as a dash. Typing writes AsciiDoc: ⌘B makes `*bold*`, Return goes on with `*` and
  `.` lists and starts a new paragraph with a blank line, Tab nests as `**`, ⇧Return breaks the line with ` +`, and
  Return and Tab work in `|===` tables. Its to-dos are in To-dos, its headings in search and the outline, its `xref:`
  and `include::` links follow files that move, and `<<id>>` scrolls to its section. Quick Look and thumbnails show it
  as Notebook does. A new note in a folder of AsciiDoc files is AsciiDoc too.
- Quick Look shows a note as Notebook does: press Space on a note in the Finder, or look at it in the Finder's column
  view or Get Info, and you see its headings, to-dos, tables, maths and diagrams, with its title and when it was last
  edited on top, instead of its Markdown. It is set in the typeface, size, line spacing and width chosen in Settings ›
  Text, in Notebook's ink blue. Its text can be selected and copied. A note in a folder you opened in Notebook shows its
  pictures and drawings too, once Notebook has been opened since the Mac started; a note elsewhere shows them by their
  names, and links as links. A tip at the bottom of the sidebar shows the way, with a button to Quick Look's settings,
  where another app that previews Markdown can be turned off.
- Quick Look on iPhone and iPad shows a note as Notebook does too: tap a note in the Files app, or one attached in
  another app that shows files with Quick Look, and you see its headings, to-dos, tables and maths in your typeface
  and size instead of its Markdown. iOS lets Quick Look read only the note itself, so its pictures show by their
  names, and links show as links. Seen working on iOS 27.2; earlier versions of iOS 27 may still show the Markdown.
- Notes have thumbnails as Notebook shows them: the Finder's icon and gallery views, Open panels and the Files app on
  iPhone and iPad show the top of a note with its title, headings, to-dos, tables and maths, on a white page like other
  documents, instead of a page of Markdown. They are set in the typeface and size chosen in Settings › Text. Only the
  note itself is read, so browsing Documents or Downloads never makes the Mac ask whether Notebook may read them;
  pictures and attached files show by their names.
- Tables grow as you type them. Type a first row like `| Day | Area |` and press Return: the `| --- | --- |` row goes
  in under it, with an empty row and the caret in its first cell. Tab goes to the next cell with its text selected,
  ⇧Tab to the one before, and Tab in the last cell makes a new row. A `| --- |` row you type yourself, with its `:` for
  alignment, takes the place of the one Notebook put in.
- Paste a whole Markdown file into a new note and its `# Heading` becomes the note's title, with the rest as its text,
  instead of the title showing twice. A note you've already named keeps its name, and the pasted heading is left out.
  Paste it into the title and the first line goes in the title, without its #s, and the rest into the note, where the
  caret goes on to.
- Paste in the sidebar on the Mac (⌘V), as in the Finder: what you copied goes into the selected folder, or the folder
  of the selected file. Copied files are copied there; copied text becomes a new note, named after a Markdown file's
  `# Heading`, or with its title ready to type. Pictures in text copied from a note in another folder come along.

### Changed

- Add Location is now Open Folder, and Settings lists your Folders instead of Locations: what Notebook shows are
  folders, and Location means only a to-do's or reminder's place, as in Reminders. On the Mac, File › Open Folder… sits
  under Open…, and Open Folder in the sidebar comes after the last folder, as on the iPhone, instead of staying at the
  bottom of the window: it shows once you scroll to the end.
- Menus on the Mac are one glass panel, as in Linear and Issues: a symbol beside each entry, its keys on the right and a
  soft highlight. Every right-click menu (the sidebar's, the note's with Format added, To-dos', a PDF's) and the
  toolbar's Aa and ⋯ open this way, and the symbols show again, which macOS menus no longer draw; the menu bar stays as
  it was. Longer menus have a field on top to type in, which finds any entry, also inside a submenu (typing "pdf" in the
  ⋯ menu finds Export As › PDF…). Move To is a list of your folders with their own symbols and colours, the one the
  file is in ticked: type a folder's name and press Return. On iPhone and iPad every menu stays the system's own, with a
  symbol beside each entry.
- The first screen on the iPhone and the sidebar on the iPad and the Mac are laid out alike, as Reminders and Notes do
  on each device. To-dos and Favorites are tiles at the top, each with its count, and a tap or click shows the list:
  on the iPhone on a screen of its own, on the iPad and the Mac in the note's place, as To-dos is shown. Favorites is
  there before you have starred anything, and says how to, and no longer has a section of its own in the sidebar. Under
  the tiles, Recent is a row of cards you swipe through, each with a picture of the top of a note, PDF or picture you
  opened last, the note's pictures in it, its name and its folder. The cards are as wide as the tiles, two under
  To-dos and Favorites, and the next one peeks in at the edge, so you see that the row scrolls; it stops at a card each
  time. A card you click stays where it is: a moment after the pointer has left the row, the file you opened slides to
  the front over the others, which make way. On the Mac, the tile or card under the pointer is shaded, not its whole
  row, and Search's magnifying glass and ⌘K line up with the tiles' symbols and counts. Every folder says how many files are in it. On the iPhone, a folder with folders in it has an
  arrow that unfolds them below it, greyed, so University › Linear algebra is one tap.
- The toolbar is laid out as in Notes. On the Mac and the iPad, Aa, Checklist, Table, Attach and the pencil sit
  together in the middle, over the note; Back, Forward and New Note are on the left, and Share, ••• and the outline on
  the right. On the iPad, New Note is in the note's toolbar too while the sidebar is hidden. On the Mac, Checklist and
  Attach in the toolbar work at the end of a note you haven't clicked into, as on the iPad.
- On the Mac, search moved from the toolbar to the top of the sidebar: Search, above To-dos, opens ⌘K, which finds all
  the search field found, and ⌥⌘F opens it too. The toolbar's search field is gone, so the note's tools have room.
- The app icon fills its square, as Apple's own book icons do: the leather cover is the whole icon, with the elastic
  band near its edge and the gold ribbon hanging from the top. It keeps its band and ribbon in the tinted and clear
  looks too. Settings › App Icon colours the leather, the band and the ribbon as before; with nothing showing around
  the notebook, its Background row is gone.
- Quick Look and thumbnails take next to no room: they show notes with the editor the app carries, instead of each
  bringing a copy of it, so with them the app is about 15 MB to download on the Mac and 20 MB on iPhone and iPad, not
  35 and 40 MB.
- Return in a table makes a new empty row under the one you're in, its cells lined up with the others and the caret in
  the first, instead of a line break that cut the table in two. From the header it makes the first row; at the start
  of a row, a row above it. Return in an empty last row leaves the table, as an empty item leaves a list, and a row
  typed by hand from its first `|` replaces the empty one.
- The Mac sidebar has more room and borrows some of Notion's manners while keeping the Mac's look. A folder's icon no
  longer touches its arrow, which is a little quieter; names sit further from their icons; and what is inside a folder
  steps further in. The row under the pointer gets a soft fill and ••• for its right-click menu, and a folder also + for
  a new note in it; on a note or other file, which has no +, ••• sits at the row's end, so its name has more room. A
  section's name, such as iCloud Drive, has ••• and + too: ••• holds New Folder, Show Hidden Folders, Show in Finder and
  Remove from Sidebar, + makes a note at its top, and a click on the name folds the section. The eye shows by the name
  only while hidden folders show, and hides them again.

### Fixed

- On the Mac, Notebook could stop with the spinning wait cursor as you added a note, and had to be forced to quit. It
  happened with scroll bars that take room (a mouse attached, or scroll bars set to show always) once the sidebar's
  files reached the bottom of the window: Recent's cards made room for the scroll bar, which made the files short
  enough for it to go, which made the cards wider again, without end. Recent now keeps its height whether the scroll
  bar shows or not.
- A note from a folder you took out of the sidebar no longer stays in File › Open Recent, ⌘K's recent notes, Recent
  and Favorites, where it could open as an empty page: Notebook can no longer read it. It comes back if you open the
  folder again.
- Writing at the bottom of what shows keeps the line you write on in view, without scrolling by hand. On iPhone and
  iPad, a new bullet point, a sentence running on to the next line, Return, a to-do, a quote, a table's next row and
  lines you paste could go under the keyboard; now the note moves up with them and the line stays just above the bar
  over the keyboard. On the Mac, lines pasted at the bottom of the window could leave the caret below it.
- On iPhone, New Note set to ask which kind showed the typed note and the papers side by side, as on the iPad, so they
  ran off both sides of the screen and couldn't be scrolled to. They are now one above the other, and where the papers
  still don't fit, with Display Zoom or very large text, they scroll.
- A picture dragged to another place in its note no longer goes into a table, code block, quote or callout and breaks
  it in two: it goes before or after the whole of it. Dropped on the right of another picture, a file card or a table,
  it goes after it rather than before, and a file dropped there from the Finder no longer goes into a table's Markdown.
- On iPhone and iPad, a Nextcloud folder chosen with Open Folder showed in the sidebar but stayed empty. Nextcloud
  gives other apps only single files, not its folders, so Notebook can't show what's in them; it now says so instead of
  adding the folder. A folder like this added before is pointed out once, with a button that takes it out of the
  sidebar.
- On iPhone and iPad, touching and holding the name over a folder's files, such as iCloud Drive or a folder you
  opened, did nothing, though a file or folder in the list brings up its menu that way. It now brings up the same menu
  as a tap on the name: New Note, New Folder, Add to Favorites, Share, Show Hidden Folders and Remove from Notebook.
- Pictures that only a note with the `.markdown` extension shows are no longer taken for unused and put in the Trash
  when another note in its folder lets go of them.
- On the Mac, Undo after typing over a selected `*`, `_`, `` ` ``, `~` or `=` wrapped what you had typed in that mark
  instead of putting the mark back, so a few Undos could leave marks strewn through the line.
- Emoji, Chinese and Japanese characters and signs the typeface hasn't, such as `⋯` and `⇄`, showed as nothing when a
  note was opened, until you typed next to them.
- A code block or callout could come apart into separate boxes after some edits inside it, when only part of it was
  styled again.
- Notes with long tables open several times faster: each table was set up again for every one of its rows. A note of
  20 tables of 30 rows opens about seven times as fast.
- Typing no longer stops for a moment when files change while you write, such as when the note saves or iCloud brings
  in other files. Every link in the open note was set up again each time; now only a link whose note came or went, or
  a picture or embed whose file changed, is. In a note with 150 links that took a fifth of a second.
- Typing is lighter when pictures, tables or embedded notes are on screen: each key drew the whole window again,
  measuring every table again, asking the disk about every picture and reading every embedded note anew. Now it draws
  only the lines around the caret, a third of the drawing it was, and a key takes a quarter less time.
- Typing in long notes is lighter: each key copied the note's whole text and compared it twice, one to three
  milliseconds for every key in a note of 45,000 characters. Now the note takes what you typed only when it saves, a
  moment after you stop, or when you leave it.
- Keys in a long note no longer read the whole note again, which in a note of 45,000 characters was most of what a key
  took. Only the lines around the edit are read, up to where they read as before, and a key in that note takes about a
  fifth of the time it did. Laying out a note's text, which looks for the marks it hides, takes a sixth of the time.

## [1.2.0] – 2026-11-04

Handwritten notes on iPhone and iPad, with All Pages and pictures on the page; drawing and highlighting PDFs on the Mac;
Copy File; VoiceOver reading a note as it shows; and nothing you write lost when a save fails.

### Added

- Draw on PDFs on the Mac too, right where you are on the page: click the pencil in the toolbar (or Format › Drawing),
  and the palette from drawing in notes comes up at the bottom. The mouse, the trackpad or a tablet's pen draws on the
  pages with a pen, pencil or marker, the eraser takes strokes away, ⌘Z takes them back, and two fingers still scroll
  and zoom. Done or Escape puts what you drew into the PDF itself, saved the way the iPad saves it, so either can change
  it later; leaving the PDF, switching to another app or quitting saves it too.
- Highlight text in a PDF on the Mac: select it and press ⌃⌘H (Format › Highlight), or right-click it and pick
  Highlight or one of five colours. Right-click a highlight to give it another colour or remove it. Highlights go into
  the PDF as Preview's do, so every PDF app shows them, and ⌘Z takes each one back.
- Hold Shift while drawing on the Mac, in a note or on a PDF, for a straight line; nearly level or upright, it is level
  or upright.
- Handwritten notes, on iPhone and iPad, as in GoodNotes: a PDF of blank, lined, squared, dotted or Cornell paper in
  the folder, opened with the pen on, ready to write in with Apple Pencil or a finger. On the iPad, New Note asks
  whether to type or write by hand, and on which paper, showing each as its first page looks; on the iPhone it makes a
  typed note. Settings › New Notes says what New Note makes (typed, handwritten or asked), and the paper and page size,
  A4 or US Letter, of handwritten ones. A folder's menu, ⌥⌘N and ⌘K make one too. On the Mac you write on them as on
  any PDF.
- Typed or handwritten, changed after all: until you write in a new note, Typed and Handwritten at the top turn it into
  the other kind with one tap. A new handwritten note left without anything written in it goes away again, as an empty
  new note does.
- Pages for any PDF you write on, on iPhone and iPad: pull past the last page and let go for a new one, of the paper
  and size of the page before it, so you can write on after the last slide of a lecture. Page in the toolbar adds a
  page after the one in view, gives a page other paper with what is on it, or deletes it; Undo puts it back.
- All Pages, on iPhone and iPad: every page of a handwritten note, or of any PDF you write on, small and side by side,
  as Files shows files. Drag a page to another place, touch and hold one to duplicate or delete it, or tap one to go to
  it. What you wrote and the pictures go with their page, Undo and Redo take back each change, and the PDF has its
  pages in the new order in every app. On the iPad it is the grid in the toolbar while you write; on the iPhone it is
  in Add.
- Pictures on PDF pages, on iPhone and iPad: Add, in the toolbar and in the tool picker, puts photos, pictures from
  the camera, scans or pictures from Files on the page in view, picked, to drag where you want them. The lasso picks
  them up again later to move, resize, turn, duplicate or delete them, with the strokes around them. Notebook draws
  them as sharp as the handwriting however far you zoom in, and every PDF app shows them where you put them.
- Copy a whole file, as in the Finder: right-click it in the sidebar and choose Copy, or press ⇧⌘C for the file that's
  open, whatever it is, a note, a PDF, a picture or a video (in the sidebar, ⌘C copies the one selected). Paste it in the
  Finder for a copy, in Mail or Messages to send it, or in an app for pictures. A small capsule says what was copied.
  On iPhone and iPad, Copy is in a file's menu, and ⇧⌘C works with a keyboard.

### Changed

- A file pasted or dropped in a note that's already in one of your folders goes in as a link to it where it is, such as
  `![[Kyoto.jpg]]`, and shows as before: the picture, or the file's card. It isn't stored a second time next to the
  note, and the link follows the file when you rename or move it. Files from anywhere else, such as Downloads, are still
  copied next to the note, so the note keeps them when Downloads is emptied; drop with Option held for a copy of one
  from your folders too. A folder goes in as a link to it, never as a copy, and only from your folders.
- On iPhone and iPad, what you write on a PDF is saved a moment after you stop, not only when you put the pen away,
  leave the PDF or leave Notebook. Drawing on a PDF there uses the canvas Markup has, so pictures on a page can be picked
  and moved.

### Fixed

- Undo right after typing in a new to-do in To-dos takes it out of the list at once. It could stay there, though gone
  from its file, until the list was read again.
- On iPhone and iPad, VoiceOver reads a note as it shows, line by line, rather than as one text with its Markdown
  ("dash, left bracket, space, right bracket, Buy milk"). Headings are headings, a to-do says whether it is completed
  and a double-tap ticks it, as a tap on its circle does, links are links, pictures and drawings are read by their
  names, a table row by row, and a to-do's date or place is a button that changes it. A double-tap on a line starts
  writing at its end, and "Write at the end", last in the note ("Write in the note" in an empty one), on a line of its
  own after it all; while you write, the note is one text field as before, and the to-do the caret is in can be ticked
  from VoiceOver's actions. VoiceOver stays on a to-do when lines come in above it from another device or it is ticked
  there, and a double-tap on one that was written over there reads it as it is now rather than ticking it. Switch
  Control, Voice Control and Full Keyboard Access go through the note the same way (#214, #279).
- Putting the pen away on a PDF, or taking it up, no longer makes the pages flash empty for a moment.
- A PDF you draw in on iPhone or iPad no longer grows a little with every save: it is written anew with only what its
  pages use (#244).
- On iPhone and iPad, where a place has no Recently Deleted, Undo of a new note, a new folder, a copy or an import from
  Apple Notes no longer deletes it for good once you have written in it or changed it since: it asks first, as Delete
  does there. One left as Notebook made it still goes without a question (#169).
- A note that can't be saved as you leave it (a full disk, a read-only disk, a folder Notebook may no longer write to)
  no longer takes what you typed with it. Notebook tries again a few seconds later; if it still can't, it keeps what
  you typed as a note in its folder Unsaved Notes (on iPhone and iPad in On My iPhone › Notebook) and says so, with
  Show in Finder or Open. If even that can't be written, it asks you to copy the text or try again, and quitting waits
  for your answer. On iPhone and iPad, switching to another app with such a note open keeps what you typed there at
  once, so it is safe if iOS closes Notebook or you swipe it away, and Notebook tells you the next time you open it;
  once the note can be saved after all, the copy goes again (#165, #273).
- On iPhone and iPad, Undo of a new handwritten note you wrote in and left a moment ago no longer deletes it while what
  you wrote is still being saved: it waits for the save and, where there is no Recently Deleted, asks first. A PDF moved
  to the Trash or deleted waits for its drawing to be saved too, and what you wrote just before leaving a PDF still goes
  in when an earlier change was still being saved (#275).
- On iPhone and iPad, a page you duplicate, give other paper, delete or bring back with Undo or Redo while the PDF also
  changes on another device keeps what is under your writing, its slide or its paper, and what is written on it,
  rather than coming back on blank paper or on another page; a picture you take off and put back with Undo meanwhile
  is in the PDF again too (#277, #291).
- All Pages, on iPhone and iPad, draws the small pages in the background, so opening and scrolling it no longer
  stutters while the pages of a long scanned PDF are drawn (#278).
- Renaming or moving a PDF right after writing in it keeps what you wrote in it: it is saved into the PDF under its
  new name or in its new folder, rather than into a new file with the old name next to it, and the pen stays on
  (#288).

## [1.1.0] – 2026-10-29

Widgets, Share to Notebook, version history, repeating to-dos, to-dos in no note and import from Apple Notes; on iPhone
and iPad, drawing on PDFs right on the page. It came to the App Store for the Mac on 29 October 2026 and for iPhone and
iPad on 1 November.

### Added

- Draw and write on PDFs right on the page, on iPhone and iPad: tap the pen above a PDF, and Apple Pencil (or a
  finger) draws on its pages with the system's tools, the eraser and the lasso included; two fingers scroll. Tap the pen
  again and what you drew is in the PDF itself, in its folder; leaving the PDF or Notebook saves it too. It is saved as
  lines, which every PDF app shows sharp, and Notebook can change it again later, also handwriting added with Markup in
  Files or Preview.
- Markup for pictures on iPhone and iPad: the pen above a picture opens it ready to draw on, as Markup in Files does,
  and what you add is saved into the picture itself. (Markup in the share sheet asks where to save a copy.)
- Rename a PDF, picture or any other file by tapping its name at the top, as in Files.
- New Note as a widget and a control: the widget on the Home Screen and the Lock Screen of iPhone and iPad and on the
  Mac's desktop, the control in Control Center, on the Lock Screen and on the iPhone's Action button. A tap opens
  Notebook with a new note in your default folder and the caret in its title, as New Note in Shortcuts does. The
  widget shows Notebook's icon and the pencil in its ink; on the Lock Screen it is the pencil alone, or with its name.
- Share to Notebook, on the Mac, iPhone and iPad: text, links, pictures and PDFs from any app's share sheet become a
  new note in your default folder, named after the page or the first line, or go at the end of the note you opened
  last. Pictures and files go into the note's `.assets` folder, as when you add them in a note. Notebook writes them
  into your notes as soon as it's open; when that note is open in Notebook, they go in as one step of Undo.
- A Today widget, as Reminders has one: the to-dos for today and the overdue ones, overdue first and in red as in
  To-dos, on the Home Screen and the Lock Screen of iPhone and iPad and on the Mac's desktop. Tick a to-do in the
  widget and it shows ticked at once, its reminder gone; Notebook writes the tick into its note as To-dos would the
  next time it opens, and keeps it until it can. Tap again to untick it before then. A to-do changed meanwhile, on
  another device say, is left as it is, and Notebook tells you. A tap anywhere else opens To-dos or the to-do's note.
  It moves on by itself at midnight and when a to-do's time passes.
- A Note widget that shows a note of your choice, its title and as much of it as fits, with its headings, lists,
  to-dos, links and bold or struck text as in the note. Pick the note under Edit Widget, from the notes you opened
  last or by searching their names. It follows the note when you rename or move it in Notebook, and a tap opens it.
  A note in a folder you hid isn't shown or offered there, and one you throw away says so.
- Sort the notes and files in a folder by date edited or date created, newest first, as well as by name: View › Sort By
  on the Mac, Sort By in the ⋯ menu on iPhone and iPad, where it says how a folder is sorted now, in Settings › Sidebar
  (Settings › Files on iPhone and iPad), and in ⌘K. The order goes for every folder, the sidebar and the lists alike;
  Keep Folders on Top stays a choice of its own, next to it. When the newest come first, the note you write in moves to
  the top of its folder once what you typed is saved, and its folder moves up among the others, as in the Finder: the
  row slides there and stays selected, and the sidebar goes with it if it was on screen. On iPhone and iPad a note's
  date in a list is the one it is sorted by.
- To-dos that repeat, as with Obsidian's Tasks plugin: tick off a to-do with `🔁 every week` (or `every weekday`,
  `every 2 weeks on Friday`, `every month on the last`, `every year`, `… when done` and the other rules Tasks reads), in
  the note, in To-dos or in its notification, and the next one is written above it with its dates moved on, while the
  one you ticked gets the day it was done, `✅ 2026-10-26`, as Tasks writes them. Its due date, time, scheduled and
  start dates keep their distances, a day the next month doesn't have becomes its last day (31 January, every month,
  is next due on 28 February), and its reminder moves to the next one. One Undo takes both back, and unticking it in
  To-dos while it still shows ticked does too; unticking it in the note doesn't make another.
- Import from Apple Notes, on the Mac, iPhone and iPad. Export notes from Notes as Markdown first: on the Mac, select
  the notes of a folder and choose File › Export as › Markdown; on iPhone and iPad, Share › Export as Markdown, one note
  at a time. Then choose File › Import from Apple Notes… in Notebook, or Import from Apple Notes in the ⋯ menu, and pick
  the folder Notes made. Its notes come into the folder you're in, each with its pictures and files in the `.assets`
  folder next to it, so they move with it, as Notebook's own do. Files Notes wrote without an extension get one, links
  between the notes you exported keep finding them, the title Notes repeats as the first line goes, and the folders you
  put the exports in come along. Notes' export itself is only read, nothing in your folders is written over, what
  couldn't come over is listed, and one Undo takes the whole import back.
- Version history: Notebook keeps earlier versions of your notes as you write. It keeps the note as it was when you
  start changing it, a version every ten minutes while you write, and one when you stop. On the Mac, File › Revert To ›
  Browse All Versions… shows them by day next to the one you pick, as the note looks. Show Changes marks what was added
  since then in green and what was taken out in red, word by word where a line changed. Restore puts a version back as
  one change Undo takes back, and keeps the text you had as a version first; Revert To › Last Opened goes back to the
  note as you opened it. On iPhone and iPad, Version History is in the note's ⋯ menu.
  - **Where they're kept:** the versions are plain Markdown copies. Those of notes in iCloud are in Notebook's own
    iCloud folder, which iCloud Drive doesn't show, so they reach your other devices. The rest stay on the device.
  - **How long:** everything from the last hour, then one an hour for a day, one a day for a month and one a week for
    a year.
  - **Merges and conflicts:** before a change from elsewhere is merged in or a conflict is settled, both texts are
    kept, so the one you didn't keep can be brought back.
- Delete a to-do in To-dos, as in Reminders: swipe it to the left on iPhone and iPad and tap Delete, or swipe it all
  the way across; on the Mac, click beside its words to select it and press Delete, and ↑, ↓ and Return move the
  selection and edit; and Delete in its menu everywhere. Its line goes from its note with the lines under it, and one
  Undo puts them back where they were.
- Shake the iPhone in To-dos to undo what you did to a to-do last, a deletion, a tick or a new date, as in Reminders.
- To-dos that aren't in a note, as reminders are: New To-do at the end of a group in To-dos adds one for that day, or
  without a date under No Date, and New To-do in the toolbar (at the bottom on iPhone and iPad) adds one for today, as
  New Reminder does. Type its words and press Return for the next; one left without words goes again. It is ticked,
  dated, reminded of, repeated, deleted and undone like any other to-do, and shows no note's name. Move to Note… in its
  menu puts it, with the lines under it, into a note you pick by name or from those with checklists and those you
  opened last: after the note's last to-do, or at its end. One Undo takes it back out. Notebook keeps these to-dos as
  one Markdown checklist in its own iCloud folder, next to the versions of notes, so your other devices have them too;
  it never shows among your notes, in search or in Spotlight.

- The Mac's Edit menu has what Notes' has for writing. Edit › Find finds in the note you're in, in a find bar under the
  toolbar: Find (⌘F), Find and Replace (⇧⌘F), Find Next and Previous (⌘G, ⇧⌘G), Use Selection for Find and Jump to
  Selection (⌘J). Searching every note, as Notes searches its list, moved to ⌥⌘F. On the iPad too: ⌘F finds in the
  note you're typing in, and ⌥⌘F searches while you aren't typing (while you are, it is the system's Find and Replace).
  Spelling and Grammar checks the note (⌘;), shows the spelling panel, and turns checking as you type, grammar and
  correcting as you go on or off for every note; Transformations makes words upper case, lower case or capitalized, and
  Speech reads the note aloud. Replace, Transformations and Speech take the words you see: a picture's file, a link's
  address and the Markdown around them stay as they are. Edit › Attach File… (⇧⌘A) puts pictures, PDFs and other
  files in at the caret, stored next to the note as if dropped there.
- File › Duplicate (⌘D), Rename and Move to Trash on the Mac, as in Notes, for the note in the window you're working in.
  Move to Trash closes a note's own window, and Undo in the main window opens it again. With Settings in front or the
  main window closed, these and Edit's commands for the note are dimmed rather than acting on a note you can't see.

### Changed

- PDFs, pictures and other files are no longer greyed out in the sidebar and the lists. They open in Notebook, and you
  can draw on PDFs on iPhone and iPad, so greyed out they looked as if they didn't. Dim Files That Aren't Notes, in
  Settings and in the Mac's View menu, still greys them for those who want notes to stand out.
- Every file's icon is in the accent colour now, as folders are and as in the Finder's sidebar, with a symbol of its
  own for each kind: notes, PDFs, pictures, videos, audio and other files. Icon Colours in Settings › Sidebar (Settings
  › Files on iPhone and iPad) gives a kind a colour of its own, from the colours of the Finder's tags.
- A PDF or picture that changes while it's open, marked up in another app or on another device, shows the change at
  once, on the page you were on, as in Preview.
- In To-dos on iPhone and iPad, Date, Time and Location in the bar above the keyboard no longer open a sheet that takes
  the keyboard away. The bar becomes a field to type in, with the keyboard still up, and the choices rise above it on
  glass: type "next week on Thursday", "fri 9am" or a place's name and tap what it reads, or Return; × leaves it as it
  was. The keyboard goes straight back to the to-do. Home and Work, when their address is still to choose, and Choose
  a Day… slide in as a page of their own, with the way back at the top, as a menu's submenu does.
- A to-do being edited in To-dos stays where it is when you give it another day; it moves to that day's group once
  you're done, as in Reminders.
- To-dos on iPhone and iPad follows the text size you choose in Settings, as Reminders does.
- On iPhone and iPad, a note's text follows the system's text size (Display & Brightness › Text Size, or Larger Text in
  Accessibility), as the text of Notes and other apps does: the size you chose in Settings › Text is the size at the
  standard text size, and the note is larger or smaller from there. The title, headings, checkboxes, maths and the line
  with the date grow with it, and a note that is open follows a change at once, keeping your place. A PDF or a printout
  of a note stays at the size from Settings › Text.
- Notes are saved in the background, on the Mac, iPhone and iPad: a slow disk, or iCloud holding a note while it puts
  in another device's version, no longer makes the window wait when you pause typing, leave a note or switch apps.
  What you type meanwhile is saved right after. A note you have just left is still written, and quitting, renaming,
  moving or putting it in the Trash waits for it, so what you typed goes along.
- Search and ⌘K find names loosely, as Spotlight does, and put the best first: by the starts of their words ("kytr"
  finds Kyoto trip), and with a letter or two wrong ("ryokna" finds Getting to the ryokan, "seting" finds Settings).
  In a big library, names that only have the letters typed somewhere in them ("kyo" in Workout family notes) no longer
  crowd the files above the notes with the words in them: they come last, under Similar Names, and such commands
  under Similar Commands. Suggestions for a link after [[ take only names with what was typed in them, so they keep
  up as you type in any library.
- On iPhone and iPad, the bar above the keyboard has the size of Notes': its symbols are as big as Notes' tools, its
  glass is 48 points tall and sits 12 points above the keyboard, and on an iPhone a page holds one more tool. The note
  fades out under it, as under Notes', while the line you write stays clear above the fade. On an iPad with a keyboard
  attached it steps aside, as Notes' does, leaving the keyboard's own shortcuts; Format, attachments and the pencil are
  in the toolbar at the top. It comes back with the touch keyboard.

### Fixed

- Handwriting and drawings added to a PDF with Markup (in Files, Preview or the share sheet) are as sharp as the text
  around them, at any zoom. They were blurred, as Markup saves a small picture of them in the PDF; Notebook now draws
  the strokes that Markup keeps beside it.
- On iPad, folders in the search results open: search ends and the folder shows open in the sidebar. A tap did
  nothing before.
- Folders in the search results, in ⌘K and in ⌘K's Move To show the symbol or emoji and colour you chose with
  Customize Folder, as in the sidebar, not the plain blue folder.
- On iPhone and iPad, To-dos no longer scrolls when you tap a to-do to edit it, or a line under it, unless the keyboard
  would cover it; then it scrolls just far enough. The new to-do's circle sits on the line of its words rather than
  above them, and so does a new sub-to-do's, which now opens smoothly under the others.
- Choosing a date by typing reads "next week on Thursday" and "Thursday next week", as next Thursday.
- To-dos opens at once with hundreds of open to-dos, rather than after a few seconds: only the rows that show are made.
- A picture no longer goes to the Trash when its link in the note changes case, say after editing the note in another
  app: the Mac's disk finds the picture whatever the case, and now Notebook does too.
- A to-do ticked in To-dos stays in its place for the three seconds it shows ticked, rather than jumping to the end of
  its group.
- VoiceOver reads a to-do's date, place and repeat in To-dos as words, such as "Overdue, Yesterday", rather than the
  names of their symbols, "Calendar" and "Notifications".
- On iPhone and iPad, after Notebook is updated, the notes kept in its own folder (On My iPhone › Notebook) keep their
  favourites, reminders, hidden folders and places in Recent, and the default folder stays chosen. iOS moves an app's
  folder with each update, and Notebook looked for them where they had been. A reminder's notification from before the
  update opens its note, the note you left open opens again, and text shared to the end of the last note goes there.
  From the next update on, a to-do that has reminded you at a place doesn't do it again.
- On the iPhone, Checklist in the bar at the bottom of a note you haven't tapped into starts a new to-do at the end of
  the note, as in Notes, rather than making its first paragraph a to-do; and a photo, scan or file from Attach goes at
  the end of the note rather than above its first line. On the iPad, and on a large iPhone held sideways, a style from
  Aa in the toolbar of such a note is for its last line, where Attach adds. A picker you cancel leaves the note as it
  was.
- Maths on a line of its own grows and shrinks with the size chosen in Settings › Text, as maths within a line does.
  It stayed at one size.
- On iPhone and iPad, a note fades out under the bars at the top and bottom as you scroll, as in Notes, rather than
  running sharp under the toolbar's buttons and stopping at a hard line under the title.
- A note open in the main window and in a window of its own no longer makes Notebook hang as you type in one of them.
  Each window now shows what was typed in the other, and quitting with both open quits.
- Leaving a note a moment after another device changed the same lines no longer loses what you typed since the last
  save. Notebook can't ask any more, so it keeps both: the note keeps the other device's version, and what you typed
  goes into a copy next to it, named after your Mac or device, such as "Gift ideas (Anna's iPhone)". The same goes for
  closing a note's own window on the Mac and for quitting.
- A note whose file another app replaces with a new version, the way some apps save, stays open and takes the new
  version in, rather than closing as if it had been deleted.
- Leaving a note you took pictures out of no longer downloads the other notes in its folder from iCloud to see whether
  they use those pictures: with one of them still in iCloud, the pictures stay.
- On the iPad, the Format popover (Aa in the toolbar) cut off Body, the last of the text styles; all four fit now.
- On iPhone and iPad, On My iPhone (On My iPad) chosen itself as a location was called "File Provider Storage", the
  name of its folder on disk, on the first screen, in the sidebar and in Settings. It now has the name the Files app
  gives it, also where you added it before.
- On iPhone and iPad, a note opened from another app, such as with Share in the Files app, couldn't be renamed or take
  pictures and drawings when it isn't in one of your locations, since the system gives Notebook only the file. The
  first time it needs the note's folder, Notebook now asks for it, with the Files app's picker open at that folder, and
  remembers it after that.
- On iPhone and iPad, at the largest text sizes (Settings › Accessibility › Larger Text), the names in the sidebar and in
  the lists of files go on over a few lines, as in the Files app, rather than losing their middle ("Gett…kan").
- On iPhone and iPad, the Files app shows On My iPhone › Notebook (On My iPad › Notebook), the folder Keep Notes on
  This iPhone uses, so its notes can be opened, shared and backed up from there. It was missing.
- On an iPad with a keyboard, the keys ⌘K shows next to its commands now all work: ⇧⌘N makes a folder, ⌘P prints the
  note, and ⌘+, ⌘− and ⌘0 change the text size. They are in the menu bar too, with Show Outline (⌃⌘I) in its View
  menu. ⌘K called deleting a note Move to Trash, with a ⌘⌫ that did nothing; it says Delete now, as the ⋯ menu does.
  Where the iPhone's screens show, as in an iPad window as narrow as a phone, it no longer offers the sidebar and the
  outline, which those screens don't have; the note's ⋯ menu has its outline there.
- The sidebar on the Mac no longer scrolls back to the open note each time it is saved while you look at another part
  of it.
- On the Mac, File › Move To moved the note in the main window while a note's own window was in front; it now moves the
  note you're working in. The Format menu's commands are dimmed while no note is open to format, rather than doing
  nothing.
- On iPhone and iPad, deleting a note works smoothly, as in Notes. On iOS 27 deleting could hang, after which
  nothing happened, and no other change to files went through either until Notebook was opened again. Now the note
  leaves the list at once, with the swipe or the menu, rather than once the disk or iCloud has moved it, also when
  you delete several one after another, and it doesn't come back for a moment where it was. Delete in the ⋯ menu of
  the note you are in goes back to its folder with the note still showing as it slides away, instead of an empty
  page, and the note doesn't turn up in Recent, Favorites or search on its way out. Where a place has no Recently
  Deleted, the note stays out of the list while Notebook asks whether to delete it for good, and comes back if you
  cancel. Shake to Undo, and ⌘Z on an iPhone with a keyboard, now bring back a note deleted from a list; nothing
  answered them there before, as nothing in a list has the focus. The Delete behind a swiped row is red, as in Notes
  and Mail, and no longer blue.
- Closing Notebook's window on the Mac no longer quits it. As in Notes, Notebook keeps running: its icon in the Dock and
  the new Window › Notebook bring the window back, with the note you had open.
- On the Mac, ⌘N in a note's own window made the new note in the main window behind it, so nothing seemed to happen.
  New Note, New Folder, Open Recent, Search, ⌘K, To-dos, Back and Forward now bring the main window to the front, and
  open it again if it was closed.
- Turning the iPad no longer rebuilds the window a moment after the turn, with the toolbar and the note jumping and, in
  portrait, the sidebar left lying over the note, dimming it. Turned to portrait with a note open, the sidebar now
  slides out of the way, and back in when you turn the iPad to landscape; put away by hand, it stays away. Opened in
  portrait with a note, Notebook shows the note without it. Shown in portrait, it sits next to the note rather than
  over it. Turned while you write, the note stays in front with the keyboard up, as in Notes; before, the keyboard went
  down.
- In the iPad's sidebar, VoiceOver says whether a folder is open or closed ("Personal, collapsed"), as Files does, and
  calls the sidebar's ⋯ "More for Notebook", so it isn't mistaken for the note's More next to it.
- On iPhone and iPad, the folder Keep Notes on This iPhone uses is called On My iPhone (On My iPad) on the first screen,
  in search and in Settings, also where you chose it before. It was called "Documents", its folder's name on disk.
- On iPhone and iPad, a list no longer says "No additional text" under notes Notebook hasn't read yet, as on the first
  launch with many notes: it shows their dates until their first lines come in.
- On the iPhone's welcome screen, the last lines no longer run under the Choose a Folder button.
- On the iPhone, going back to the first screen from a note no longer pushes its list down once you are there: the note
  you were in is already at the top of Recent while you go back.
- On iPhone and iPad, when the buttons for where the caret is come or go in the bar above the keyboard, the tools that
  move onto the first page or off it slide there, rather than showing twice for a moment. The bar also comes up with
  the keyboard already as it should be for where you tap, and goes away with it as it was, rather than its buttons
  popping in after it or shrinking away as it leaves.
- In the Mac's sidebar, Tab now goes on into the note that is open, with the caret where it was, as Tab goes from the
  list to the note in Notes and Mail. Moving a file to the Trash from the sidebar opens the next file in its folder, or
  the one before it at the end, as Notes shows the next note; before, the note opened before it came back, wherever it
  was, and the sidebar jumped there. VoiceOver calls the outline next to the note "Outline", not "Sidebar".

## [1.0.0] – 2026-10-27

The first version: notes as Markdown files in your own folders, on the Mac, iPhone and iPad. It came to the App Store
for iPhone and iPad on 27 October 2026 and for the Mac on 29 October. While it was being built, it was called Folio. What is under Changed and Fixed is against the earlier builds on TestFlight.

### Added

- Drag pictures, drawings and files around a note on the Mac, as on iPhone and iPad: press one and move the mouse, and
  it goes on a line of its own before the line you let go on, or after it when you let go at its end. One Undo puts it
  back, and Option-dragging leaves the picture where it was and drops a copy. Drag one into another note for a copy
  there, with its file, or onto a folder in the sidebar, into the Finder, Mail or another app for a copy of the file;
  the note keeps its own. Photos from Photos and pictures from Safari can be dropped into a note too.
- Notes in Spotlight, on the Mac and in the search of iPhone and iPad: Spotlight finds every note in your locations by
  its name or any word in it, with its first lines and its folder, and picking one opens it in Notebook. Spotlight
  follows as you write, rename, move and delete notes; notes in hidden folders stay out, and so do the notes of a
  location you remove. Search in App takes the words you typed in Spotlight to ⌘K. Notebook gives Spotlight what search
  has already read, in the background, and after a launch only the notes that changed since.
- Try Sample Notes… on the first screen, to look around before you add your own folders: made-up notes, a drawing,
  pictures and PDFs in a new folder Sample Notes, in a folder you pick on the Mac and in Notebook's own folder on iPhone
  and iPad. It shows in the sidebar like any location, and removing it leaves the files where they are.
- Acknowledgements: Notebook's licence and those of BeautifulMermaid, SwiftMath and elk-swift, which it is built with,
  with links to their source code, in Notebook › About Notebook on the Mac and Settings › Acknowledgements on iPhone and
  iPad.
- New Note in Shortcuts, Spotlight and Siri, on the Mac, iPhone and iPad: it opens Notebook with a new note in your
  default folder and the caret in its title, ready to type, as ⌘N does with nothing open. It is there without setting
  anything up ("New note in Notebook"), and on an iPhone with an Action button you can put it there under Settings ›
  Action Button › Shortcut. In a shortcut of your own, New Note takes text for the note to start with.
- Links follow notes, files and folders you move, as they follow a note you rename: drag a note onto another folder,
  choose Move To, or rename or move a folder, on the Mac, iPhone and iPad, and the `[[links]]`, embeds and Markdown
  links to them in your other notes still open the same note or file. A link changes only where it would find
  something else now, such as when another note of the same name comes first, and then says no more than it takes,
  such as `[[Archive/Plan]]`, as in Obsidian. The links in a note you move, and in the notes in a folder you move, keep
  finding what they found too, and so do links in the front matter. Undo puts every link back as it was; a copy
  (Option-drag) or a duplicate changes none. A note from outside your locations, renamed in its own window, takes the
  links to it in the notes next to it along.
- Choose where new notes go when they aren't made in a folder: Settings › General › Default folder on the Mac, Settings
  › Default Folder on iPhone and iPad. That is ⌘N with no note open and no folder selected, and New Note on the
  iPhone's first screen. Every folder of your locations is there, indented as in Move To; until you choose one, it is
  the Inbox at the top of your first location, as before. Rename or move the folder in Notebook and it stays the
  default; throw it away and new notes go to the Inbox again.
- Customize Folder…: right-click a folder in the sidebar, or touch and hold it on iPhone and iPad, and give it a colour
  and a symbol or an emoji in place of the folder. Over 300 symbols and the emoji come in groups, with a few suggested
  for the folder's name, and a search finds them by name or by what they are for. Notebook keeps them where the
  Finder's own Customize Folder does, on the folder and as a colour tag, so they move with the folder, reach your other
  devices through iCloud Drive and show in the Finder too; a folder customized in the Finder shows the same in
  Notebook. Undo takes it all back in one step.
- To-dos, at the top of the sidebar: every open checkbox in your notes in one list, as in Reminders, grouped into
  Overdue, Today, Tomorrow, Next 7 Days, Later and No Date, with the lines indented under each to-do as its notes and
  the note it is in. Notes with a reminder are there too, and the number next to To-dos counts what is due today or
  overdue. Tick a to-do or a sub-to-do off and it is ticked in its note; a to-do ticked off stays three seconds, ticked,
  before it fades away, so you see it done and can untick it. Click the note's name to open the note at it; drag a
  to-do into another group, or choose Today, Tomorrow, This Weekend or Next Week in its menu, to move its date.
  ⇧⌘R and ⌘K go there too. On the iPhone it is the first row of the first screen, on the iPad the first row of the
  sidebar.
- Editing in To-dos, as in Reminders: click a to-do's words to change them where they are, and the lines under it too.
  A Notes line comes in under the words, where what you type becomes an indented line under the to-do, and under it
  capsules for its date, its time and its place, as Reminders has them (once set, the value in the accent colour with an
  × that takes it away; until then a grey symbol), and one for a sub-to-do, sliding in as you click and away when you're
  done.
  Shift-Return starts a line under the words; Return in it starts the next one, Tab and ⇧Tab move it in and out, and
  `[ ] ` or `- ` typed at its start make it a sub-to-do or a point. Sub-to-dos show with circles of their own under
  their to-do.
- A to-do's date, time and place in a dropdown you can type in, as in Issues: on the Mac a glass dropdown under the
  button, on the iPad a popover, on the iPhone a sheet. Type "thursday in 3 weeks", "fri 9am", "the 12th" or "930" and
  pick what it could mean with the arrow keys and Return, or click Today, Tomorrow, This Weekend, Next Week or a day in
  the month; a time of day or one typed; a place by its name in Apple Maps, where you are, Home or Work, or one you used
  before, and whether it's for arriving or leaving. On iPhone and iPad the buttons above the keyboard open them, and so
  does a tap on the date or place under a to-do being edited. Those buttons are a bar of glass across the screen, as in
  a note: a grey symbol for what isn't set, and once it is, the day, the time or the place on a tint of the accent
  colour, as the pills in a note show them (red once it's overdue), with the button that hides the keyboard on its own
  at the right.
- Settings › Sidebar › Show To-dos (on iPhone and iPad, in Settings) turns To-dos off, for when you keep your to-dos in
  another app: the list goes, and Notebook doesn't remind you of to-dos.
- Obsidian's other checkboxes: `[/]` in progress shows a half-filled circle, `[-]` cancelled a grey one with the to-do
  struck through, and the marks of Obsidian's themes and the Tasks plugin, such as `[!]`, `[?]`, `[*]` or `[>]`, their
  sign in the circle. All but done and cancelled are still to do. A to-do's menu in To-dos marks it in progress or
  cancelled.
- Dates written by Obsidian's other plugins count too, and keep their way when they change: the Reminder plugin's
  `(@2026-10-24 14:00)`, the Kanban plugin's `@{2026-10-24} @@{14:00}`, and Dataview's `[due:: 2026-10-24]` and
  `🗓️2026-10-24`. The Tasks plugin's other fields, such as priority (`⏫`), repeating (`🔁 every week`) and scheduled
  (`⏳ 2026-10-26`), show as grey pills and stay as they are.
- A to-do's date, time and place in a note: click the bell that comes up after a to-do as you point at it, or the pill of
  its date or place, for the same dropdown as in To-dos (on iPhone and iPad tap the pill), or right-click it and choose
  Remind Me… for both at once; on iPhone and iPad tap the bell above the keyboard. They show as pills after the to-do's words, red
  once the time has passed, and are written into the note the way Obsidian's Tasks and Reminder plugins write them
  (`⏰ 2026-10-24 14:00`, `📅 2026-11-01`, and a place as a link to Apple Maps), so they go along with the note. At that
  time, or when you arrive at or leave the place, a notification brings the to-do and its notes, with Remind Me in 1
  Hour and Done.
- Reminders at a place: Remind Me… for a note or a to-do can take a place, found in Apple Maps or where you are now, for
  arriving or for leaving, shown on a little map. iPhone and iPad remind you there, once, when you let Notebook use your
  location while you use it; a Mac can set the place, and your iPhone reminds you.
- Home and Work as a reminder's place, as in Reminders. Apps can't read the Home and Work Apple Maps shows, so the first
  time you tap one you choose its address: on iPhone and iPad from your own card in Contacts, where Maps has them, or
  where you are now, or by searching. Notebook sees only the address you tap and keeps it, through iCloud, for your other
  devices too. Touch and hold it, or right-click it on the Mac, to change the address or forget it.
- Notebook on iPhone and iPad, with the editor, search and files of the Mac. On the iPhone, one folder per screen as in
  the Files app, with search and a new note at the bottom as in Notes; on the iPad, the Mac's sidebar, the note and its
  outline.
- A bar above the keyboard with the text styles and formatting, a checklist, a link, and pictures from the camera, the
  document scanner, Photos or the Files app.
- Swipe actions and menus on touch and hold for files, drag and drop of files and pictures, and the Mac's keyboard
  shortcuts and menus on an iPad with a keyboard.
- Notes as a PDF to share, or printed, on iPhone and iPad.
- On iPhone and iPad, the bar above the keyboard floats over the note as in Notes and scrolls a page of tools at a
  time; Settings › Writing Bar chooses its tools and their order. Aa opens the Format panel in the keyboard's place.
- Touch and hold a picture or file in a note and drag it to another place in the note, or let go to copy, cut, share or
  delete it.
- Drawings in notes, as in Notes. The pencil in the toolbar starts drawing where you are without moving the note: in the
  drawing on screen, or in a new one below the line you're writing on (at the end of the note, or in the middle of the
  screen, when you aren't writing), as wide as the text and with no frame around it; it grows as you draw near its lower
  edge, and at the end of the note you can draw anywhere below the text. On iPhone and iPad with Apple Pencil or a
  finger and the system's tool picker, and on the iPhone Undo at the top (touch and hold it for Redo); on the Mac with
  the mouse, the trackpad or a tablet, and a pen, pencil, marker and eraser at the bottom of the note. Each drawing is a
  PNG in `.assets` that other apps show, with its strokes in a `.drawing` file next to it, so it stays a drawing you can
  go on with in Notebook.
- Hide folders you don't want to see, such as the ones other apps keep in iCloud Drive: right-click one and choose
  Hide Folder, or on iPhone and iPad touch and hold it. Hidden folders leave the sidebar, the lists, search and Move
  To, and stay hidden on your other Macs, iPhones and iPads through iCloud. To see them again, dimmed, click the eye
  next to the location's name or press ⇧⌘.; on iPhone and iPad, choose Show Hidden Folders in the ⋯ menu. Links to
  notes in them keep working.
- Add Location at the bottom of the sidebar, to show another folder there. A folder dropped from the Finder on the
  sidebar, between or below its sections, is added the same way.
- New folders from the sidebar, as in Mail and Photos: point at a location's name and click the folder with a plus
  that comes up next to it for a folder at the top of the location, or right-click a folder and choose New Folder for
  one inside it. The folder comes up selected and named New Folder, ready to type over, as in the Finder, at once even
  in a large iCloud Drive; it works in iCloud Drive's Desktop, Documents and app folders too. On the iPhone, New Folder
  is at the bottom of the first screen, as in Notes, and asks which location when you have several; on the iPad the
  button comes up under the pointer.
- Reminders of notes: choose Remind Me… for a note and pick Later Today, This Evening, Tomorrow or a date and time. At
  that time a notification brings the note's name and its first points, what is still to do first, and gets through a
  Focus; tap it to open the note, or choose Remind Me in 1 Hour or Done. A note with a reminder shows a bell and the
  time under its title and in its row, where a click changes or removes it. Remind Me… is in the note's ⋯ menu, the
  sidebar's right-click menu and the inspector on the Mac, and in the ⋯ menu, on touch and hold and, if you add it in
  Settings › Writing Bar, as a bell above the keyboard on iPhone and iPad. Reminders aren't written into the note;
  they follow it when you rename or move it in Notebook, and reach your other devices through iCloud.
- Type the time of a reminder in a few words: Remind Me… has a field at the top that reads "friday evening", "tomorrow
  at 9", "fri 3pm", "in 3 weeks", "in 2 hours", "next monday", "the 12th" or "12.11.", and shows what it could mean as
  you type, with the date and time below following the one that is lit. Return or a click takes it; the arrow keys go
  through the others. A day without a time is at nine in the morning.
- On iPhone and iPad, touch and hold the bar above the keyboard, or tap the sliders after its last tool, to choose its
  tools and their order right there, without going to Settings.
- ⌘K is back: a field over the window, as Spotlight's, that finds everything search finds and runs commands. Commands
  for the note that is open (Rename, Move To…, Duplicate, Add to Favorites, Remind Me…, Drawing, Copy Link, Show in
  Finder, Export, Print, Move to Trash), the text styles, New Note and New Folder, Add Location, Back and Forward, the
  sidebar, the outline, the text size, the typeface and Settings, each with the keys that do it without ⌘K. A few letters
  find a command; `>` first lists only commands. Move To… lists the folders to move into as you type. On an iPad with a
  keyboard too.
- Search finds every kind of thing: folders, the headings in notes, words in any order (with the notes that have them
  together first), the text in pictures in your folders and in notes, in scanned PDFs, and handwriting in drawings.
  Pictures, scans and drawings are read on the device in the background, once each; Settings › General › Search (on
  iPhone and iPad, Settings › Search) turns it off.
- A note found by search opens where the words are, scrolled there with them selected, and on the Mac they bounce as
  Find does in Safari; a PDF opens at the page with them, a heading where it is, and a picture in a note with it
  selected.
- Typing Markdown as in Notion or Bear, on the Mac, iPhone and iPad, the same as in Issues. Bold (⌘B, or the bar)
  inside bold text takes the bold off, and a second press puts it back; at the end of bold text it leaves the bold, so
  you type on plainly, and just behind it it goes back in. The same goes for italics, strikethrough, highlights and
  code.
- Return at the end of bold text goes to the next line and leaves the `**` behind; in the middle of it, the bold goes on
  in the next line. A list goes on with its next bullet, number or checkbox, as before.
- A style's marks go as a pair. Deleting a star takes one from the other end too, so `**bold**` becomes italics and
  then plain text; typing a star there again brings them back the same way, and a star typed at either end of italics
  makes them bold. Other styles lose both marks at once, and a selection that holds one mark takes the other with it.
- `-` at the start of a line makes a bullet with its space, and `-[]` a checkbox; `---` still makes a rule. A closing
  mark typed where the same one already is steps over it.
- Text eases into its new look while you type: bold thickens and thins, a heading grows, italics slant, and new marks
  fade in. Reduce Motion turns it off.
- On iPhone and iPad, buttons for where the caret is come in on the left of the bar above the keyboard, each a circle
  of glass, two at most so the tools keep their room: opening the link the caret is on, a to-do's reminder, the style
  you are in, tinted (a tap takes it off), and moving a list item in or out. A to-do is ticked on its own checkbox in
  the note. On the right of the bar, always, a circle of its own hides the keyboard.
- Marks unfold next to the caret and fold away behind it instead of popping in and out, and the text beside them slides
  along: the stars of bold as you arrow into it, the `##` of a heading, the stars you just closed as you type on.
- Text typed right after `##` gets the space a heading needs, so `##Plan` becomes the heading Plan, and so does a line
  you type `##` in front of. One `#` is left alone, as it may start a tag.
- Typing `**` puts in the closing `**` too, with the caret between them, so you type straight into bold; typing the
  closing stars yourself steps over them, and a space right after `**` leaves them plain stars (`2 ** 3`). The same
  goes for `~~` and `==`.
- Return at the start of a heading puts an empty line above it, and Return on a heading without text makes it body
  text again.
- From the title, Tab, ↓ and → at its end go on into the text, and ←, ↑ or Delete at the very start of the text go back
  to the end of the title, on the Mac and on an iPad or iPhone with a keyboard. Holding Delete stops at the start of
  the text rather than going on into the title.
- Undo and Redo for changes to files, as in the Finder. Edit › Undo (⌘Z) puts a note or folder you moved to the Trash
  back where it was, with its reminders, and opens it again if it was open; it takes back a rename (links to the note
  follow it back), a move, a drop, a copy, a new note or a new folder, and Redo (⇧⌘Z) makes it again. Typing in the
  note and changes to files come back in the order you made them. On iPhone and iPad the same works with a keyboard,
  and a note deleted where there is no Recently Deleted comes back too, while Notebook is open.
- Delete new notes left empty, a switch in Settings › General on the Mac and Settings › Notes on iPhone and iPad. It
  is on at first, so a new note you leave without a title or text is deleted, as if you had never made it; turn it off
  to keep such notes.
- Double-click a note in the sidebar on the Mac to open it in a window of its own, as a note opened from the Finder;
  more of them join it as tabs. Open in New Window in its menu does the same.
- Locations: iCloud Drive or any folder in the sidebar, with favourites, read in place and watched for changes.
- iCloud Drive as the Finder shows it, with Desktop, Documents and the folders of apps such as Pages or Obsidian.
- A live-preview editor: Markdown marks show only next to the caret, and heading levels in the margin.
- Headings, bold, italic, strikethrough, highlights, inline code, links, checklists, lists, quotes, callouts, tables,
  code with highlighting, LaTeX maths, Mermaid diagrams, footnotes and folded front matter.
- A copy button in the corner of the code block under the pointer, and Copy Code when you right-click one.
- Pictures, `[[links]]` and `![[embeds]]` as objects; pictures and files pasted or dropped in go to `.assets`.
- The title is the file name; renaming a note updates the links to it.
- Search with ⌘F across file names, note text and PDF text.
- Back and forward with ⌘[ and ⌘], or with a swipe as in Safari.
- PDFs, pictures and videos in the window as in Preview and QuickTime Player, there at once: PDFs back where you
  left them, pictures to zoom in on with a pinch or a double click. Quick Look for every other file.
  The inspector shows a file's details.
- The outline of a note in the inspector, with a word count.
- Saving as you type, with a three-way merge when a note changed somewhere else, and a choice when both changed the
  same lines.
- Export as PDF or PNG, and printing.
- Markdown files opened from the Finder or with ⌘O in windows of their own; folders opened either way go to the
  sidebar.
- Settings for the typeface, size, line spacing and line width, and for what the sidebar shows.
- A leather notebook as the app icon. Make it your own in Settings › App Icon: the leather, the elastic band, the
  ribbon and the background, shown in the Dock while Notebook is open. A tip in the sidebar points there.
- Ink blue as Notebook's accent colour, for links, the caret and folders, when the accent in System Settings is set
  to Multicolour.

### Changed

- A picture or file copied from a note and pasted, or dropped from another note, in the middle of a line goes on a line
  of its own, as a picture from another app does. Text dragged into a note in another folder brings its pictures along,
  as copied text does. On iPhone and iPad too, a picture dragged to the end of a line now goes after that line.
- Notebook's source code is now under the GNU General Public License, version 3, in place of the MIT License, with a
  permission to link it with elk-swift, which lays out the diagrams. Copies from before 24 October 2026 can still be
  used under the MIT License.
- Remind Me… has Date, Time and Location to turn on, as a reminder's details in Reminders, next to Later Today, This
  Evening and Tomorrow.
- Double-clicking a PDF, a picture or any other file in the sidebar opens it in its own app, such as Preview or
  QuickTime Player, as in the Finder, rather than in Quick Look; Space still opens Quick Look, and the file's menu has
  Open in Preview (or its app) next to it.
- A note from your locations in a window of its own, opened from the sidebar or the Finder, links to notes in every
  folder of the location as the main window does, and renaming it there updates the links to it in other notes, with
  Undo in the main window.
- Checkboxes are circles, as in Notes and Reminders, filled with the accent colour when done. On iPhone and iPad they
  are bigger, for a fingertip.
- Folders are read in the background, on the Mac, iPhone and iPad. A location you add shows at once and its files a
  moment later, together with the folders you had open; a folder opens straight away and fills in as it is read; and
  iCloud syncing thousands of files doesn't hold up the window. Folders on screen are read ahead, so they usually open
  with everything already in them.
- Search has every note and file the moment Notebook opens: what it read is kept between launches, and after launch it
  reads only the notes and PDFs that changed since. Reading all your files the first time is several times quicker
  too.
- On iPhone, a folder that takes a while to read shows a spinner instead of "No Notes".
- A PDF or picture that is read at once shows at once, as in Preview, instead of fading in; it fades in only after a
  wait you could see, such as a download from iCloud.
- On the Mac, the sidebar's icons are the size Notes has: large for a location's own folders and files, smaller inside
  a folder, with the names and the indent where Notes has them.
- Where you pick a text style, each looks as it does in the note: Title, Heading, Subheading and Body in the Mac's Aa
  menu, in the Format panel on iPhone and iPad and behind the heading level in the margin, in the note's typeface. On
  the iPad the heading level opens them next to it. In Settings › Text each typeface is shown in itself, on iPhone and
  iPad in a list of its own.
- On iPhone and iPad, New Note is a button of glass in the accent colour, so it stands out from the buttons around it.
  On the Mac it is a plain button of its own right of Back and Forward, and stays there when the sidebar is hidden.
- More menus have symbols next to their items, as the ⋯ menu has: Move To's folders, Export As, the menu of a picture
  in a note, Copy Code, and the commands of the menu bar on the Mac and the iPad.
- Bold and the other styles at a caret inside a word style the whole word, instead of putting in an empty pair of
  marks. Part of bold text selected loses its bold and the rest keeps it. Italics are written `_like this_`, or with
  `*` inside a word, where `_` doesn't work.
- Markdown marks show next to the caret where you type with keys: on the Mac, and on an iPad or iPhone with a keyboard
  attached. On the touch keyboard they stay hidden and the bar above it shows the styles you are in; there Delete
  takes the letter you see rather than a hidden star, so bold text stays bold, and a tap at the end of bold text types
  on in bold, as in Notes.
- A heading's `#`s show while the caret is on it with a keyboard, as the stars of bold do, next to its level in the
  margin, so the arrow keys reach them and Delete takes them. On the touch keyboard they show while you type them,
  until you leave the line, and a heading picked from the Format panel shows only its level. Two or more `#`s show
  their level at once.
- A new note you type in and then empty again is deleted when you leave it, as one you never typed in is. On the Mac,
  so is a new note left empty when you quit, which before stayed behind for good.

### Fixed

- A picture or file dropped or pasted at the start of a heading or a list item went between its `##` or bullet and its
  words, which broke the heading or the item. It now goes on a line of its own before it, and at the end of a line
  after it, past marks such as the closing `**` of bold text.
- In the App Store build, a note opened from the Finder outside your locations couldn't be renamed or take pictures and
  drawings, since the sandbox gives Notebook only the file. The first time it needs the note's folder, Notebook now
  asks for it, and remembers it after that.
- If you had changed the bar above the keyboard in Settings › Writing Bar, tools that came later, such as Drawing,
  never joined it. They now come in where they stand in the standard bar, once; tools you took out stay out.
- On iPhone and iPad, a location's name over its folders brought up no menu, though it should have: touching and
  holding it did nothing. A tap on the name now brings up New Note, New Folder, Add to Favorites, Share, Show Hidden
  Folders and Remove from Notebook.
- On iPhone and iPad, opening a note could keep Notebook busy for seconds in a location with thousands of folders,
  such as a whole iCloud Drive: the ⋯ menu made an item for every folder under Move To, each time. Move in the ⋯ menu
  and in a file's touch-and-hold menu now asks where to in a sheet, as swiping a file does and as the Files app asks.
- Saving a note took away its Finder tags, and whatever else other apps keep on the file, such as where it was
  downloaded from; so did ticking a to-do off in To-dos and links changing after a rename or a move. They stay now, and
  so does the date the note was made.
- Editing a to-do in To-dos could stop by itself as soon as you moved the pointer after clicking it, so it took a
  second click. Now it goes on until you press Return or Escape or click outside the to-do, also beside the list, on a
  group's name or in the sidebar, which before didn't end it. A to-do given another date while you edit it stays in
  editing in its new group.
- Renaming a note also changed the links to another note of the same name in another folder, and could leave links
  finding a third note of the new name. Now only links to the note renamed change, in every location, and no link
  written in code. Links to a renamed PDF, picture or other file follow it too.
- A note moved into a folder whose `.assets` already had a different picture of the same name showed that picture
  instead of its own, and its own went to the Trash. Its picture now comes along under a name of its own.
- Links in a note opened while Notebook was still reading your folders showed as links to notes that don't exist yet.
- Giving a new note its name could stop Notebook for a long time in a large folder in iCloud Drive. Renaming a note
  still updates the links to it in other notes, now in the background.
- Adding iCloud Drive as a location kept Notebook busy for a few seconds.
- Opening a note that was only in iCloud, not yet downloaded, stopped Notebook until iCloud had brought it down, on the
  Mac, iPhone and iPad. The note now opens at once with its title, and its text fades in when it has come, with
  "Downloading from iCloud…" if that takes a moment. Nothing can be typed into it before then, so nothing is lost or
  saved over it.
- On the Mac, the caret on an empty line left a small piece of itself below the line while it blinked, and under a
  heading it was as tall as the heading. It is now as tall as the text and sits where the text will go, on empty lines
  and at the end of a line too, on the Mac, iPhone and iPad.
- The caret sat about 2 points too high next to the text, ending above the tails of letters such as g and y. It now
  reaches from just above the tallest letters to just below the tails, on the Mac, iPhone and iPad.
- Opening a note was slow in a large location such as a whole iCloud Drive: up to a second, and many seconds for a note
  with dozens of links, because every link was looked for among all the files. Links are now found by their names at
  once.
- Renaming, making, duplicating, moving or deleting a note or folder could stop Notebook for a moment in iCloud Drive,
  while iCloud took the change. Now these are written in the background, on the Mac, iPhone and iPad: what you did
  shows in the sidebar as soon as it is done, a new name stays on the row from the moment you type it, and what you
  type into a note while it is renamed is saved under its new name.
- Moving a note that was still in iCloud stopped Notebook until it had come down. It now moves at once, and its
  pictures follow when it has.
- A renamed folder closed in the sidebar, and a note open in it showed its pictures as not found and its links as
  missing until you opened it again. The folder stays open now, with the folders that were open in it, as in the
  Finder, and the note keeps its pictures and links.
- On iPhone and iPad, choosing the folder a file is already in from Move renamed it with a 2. Now nothing happens.
- Renaming a package, such as a Pages document, dropped its extension.
- Opening a note in a location with thousands of folders also waited for Move To to list them all, in the File menu
  and the ⋯ menu, every time. Move To now lists the folders when you open it, indented as in the sidebar's menu.
- Typing in search with a whole iCloud Drive took most of a second for every letter; it now keeps up with your typing.
- Search could still lag behind your typing in a large iCloud Drive, as every letter went through every file before
  the window could go on. It now runs in the background on every core, a few milliseconds a letter, and the results
  stay until the new ones are there. While Notebook reads your files after launch, search finds what it has read so
  far instead of nothing.
- Lines found by search showed their Markdown, such as a picture's address or a table's bars; they now read as in the
  note.
- A new folder lost its name field in the sidebar a moment after it came up, so it kept the name New Folder. Renaming
  in the sidebar is no longer ended by changes in other folders either; they show once the name is in.
- After renaming the folder selected in the sidebar, ⌘N made the folder again under its old name for the new note. A
  renamed folder now also stays selected, as in the Finder.
- Checkboxes and bullets sat two points above the middle of their text, and so did the heading level in the margin, the
  icons of links and callouts, and maths within a line. They now line up with the text.
- Going back into a table, formula or diagram while typing, such as with Backspace from the line below, could leave
  its Markdown hidden although the caret was in it. It now shows as soon as the caret is back.
- A table, code block, formula or diagram at the very end of a note, with no line after it, had its box cut short while
  you edited it, and a formula's or diagram's picture lay over its last line, or below the end of the page.
- Bold, italic and the other formatting over whole lines, from the menu, a shortcut or by typing a `*` or `_`, also
  wrapped the lines' `- [ ] `, `## ` and `> `, so other apps no longer saw a list, a heading or a quote. Now the words
  of each line get it, code and empty lines are left as they are, and doing it again over the same lines takes it off
  every one.
- Bold or italic over text that ended in an emoji left the emoji outside the formatting.
- On an iPad with a keyboard, the Format menu's shortcuts other than ⌘B and ⌘I, such as ⇧⌘T for a title or ⇧⌘L for a
  checklist, did nothing. They now work in the note you are writing in.
- A space typed at the end of bold text took the bold off until the next letter, so the bold flickered while you typed.
  It stays bold now while you write; leaving the bold with Bold or Return moves such a space out of it, so other apps
  show it bold too.
- On iPhone and iPad, Tab and ↓ in the title did nothing on a keyboard; they now go on into the text, as on the Mac.
- On the Mac, ↑ from the first line into the title selected the whole title, so the next key replaced it; the caret now
  goes to its end.
- Return at the end of a heading could scroll the note by a line.
- On the Mac, the arrows next to folders in the sidebar sat lower than the folder icons, an open folder's most of all.
  They are now level with the icons, open or closed and in subfolders too.
- On the Mac, a name typed in a note's title was lost when you pressed ⌘N or went back or forward before pressing
  Return, and a new note went to the Trash with it. The name is now kept, and the next note's title no longer stays
  selected, ready to be typed over.
