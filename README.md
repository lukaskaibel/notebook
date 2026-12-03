<p align="center">
  <img src="Design/icon.png" width="128" height="128" alt="Notebook app icon">
</p>

<h1 align="center">Notebook</h1>

<p align="center">
  <b>The ease of Notes. The freedom of files.</b><br>
  A notes app for Mac, iPhone and iPad that writes like Apple Notes. Every note is a Markdown file in iCloud Drive or
  any folder you choose, right next to your other documents: no vault, no database, no sync to set up.
</p>

<p align="center">
  <a href="https://apps.apple.com/app/id6823609514">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="Website/images/app-store/en-dark.svg">
      <img alt="Download on the App Store" src="Website/images/app-store/en-light.svg" height="48">
    </picture>
  </a>
</p>

<p align="center">
  <img alt="Platform: macOS 27 or later" src="https://img.shields.io/badge/macOS-27%2B-34508F">
  <img alt="Platform: iOS and iPadOS 27 or later" src="https://img.shields.io/badge/iOS%20%26%20iPadOS-27%2B-34508F">
  <img alt="Apple silicon" src="https://img.shields.io/badge/Apple%20silicon-native-34508F">
  <img alt="Built with Swift, SwiftUI, AppKit and UIKit" src="https://img.shields.io/badge/Swift-SwiftUI%20%2B%20AppKit%20%2B%20UIKit-F05138">
  <a href="#license"><img alt="License: GPLv3" src="https://img.shields.io/badge/license-GPLv3-34508F"></a>
  <a href="CHANGELOG.md"><img alt="Version 1.4.0" src="https://img.shields.io/badge/version-1.4.0-34508F"></a>
</p>

<p align="center">
  <a href="#a-quick-tour"><b>Tour</b></a> &nbsp;·&nbsp;
  <a href="#how-notes-are-stored"><b>File format</b></a> &nbsp;·&nbsp;
  <a href="#getting-started"><b>Getting started</b></a> &nbsp;·&nbsp;
  <a href="#using-it"><b>Shortcuts</b></a> &nbsp;·&nbsp;
  <a href="CHANGELOG.md"><b>Changelog</b></a> &nbsp;·&nbsp;
  <a href="https://lukaskaibel.github.io/notebook/"><b>Website</b></a>
</p>

<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/hero-dark.webp">
  <img alt="Notebook showing the note Kyoto trip: links to Budget and Flight tickets.pdf, a picture of a torii gate and a packing checklist; the folders of iCloud Drive in the sidebar and the note's outline on the right" src="Design/screenshots/hero-light.webp">
</picture>

> **Version 1.4.0** covers writing, organising and finding notes day to day, on the Mac, iPhone and iPad, with
> handwritten notes, tables you type in as in Notes and AsciiDoc notes, and adds a question before a note is deleted,
> Apple Pencil drawing anywhere in a note on iPad, To-dos for one folder and single files from apps such as Nextcloud.
> Notebook is [in the App Store](https://apps.apple.com/app/id6823609514) for the Mac, iPhone and iPad, free; the App
> Store has 1.3.0 until Apple has reviewed 1.4.0. You can also build it from source (five minutes, see below).

## Why

Apple Notes is a pleasure to write in, but it keeps your notes in its own database. Markdown apps keep them as files,
but most of them feel like a code editor or ask you to move everything into a vault. Notebook does both: it shows the
folders you already have, iCloud Drive first, and turns the Markdown files in them into notes that write like Notes.
Pictures, PDFs and every other file sit right next to them and open in the window: PDFs and pictures as in Preview,
videos as in QuickTime Player, the rest in Quick Look. What Notebook saves is ordinary Markdown that GitHub, Obsidian or
iA Writer read just the same, and with iCloud Drive the same notes are on your Mac, iPhone and iPad.

## A quick tour

### Markdown that gets out of the way

You write Markdown, and Notebook shows the result as you type. On the Mac, and on an iPad or iPhone with a keyboard,
the marks show faintly next to the caret, only for the bit you're on, so the arrow keys reach them and Delete takes
them; they unfold as the caret comes and fold away as you move on, and the text beside them slides along instead of
jumping. On the touch keyboard they stay hidden, and the bar above it shows the styles the caret is in. A heading's `#`s
show the same way, and while the caret is on one its level sits in the margin; a click there turns it into a title,
heading, subheading or body text, each shown as it looks in the note, as in the toolbar's Aa menu. Lists continue on
Return, Tab nests them, and checkboxes tick with a click.

Typing goes as in Notion or Bear. ⌘B inside bold text takes the bold off, and a second press puts it back; at the end
of bold text it steps out, so you type on plainly. Return there goes to the next line without the `**`. Marks go in
pairs: deleting a star takes one from the other end too, so bold becomes italics and then plain text, and typing a star
there brings them back the same way; on the touch keyboard, where the stars don't show, Delete takes the letter you see
and the bold stays. Typing `**` brings the closing `**` along, with the caret between them; type the closing stars
yourself and they are stepped over. `-` at the start of a line makes a bullet, `-[]` a checkbox, and `##` gets its space
whether you type text after it or in front of a line's text, since two `#`s only ever start a heading (one may be a
tag). Return on a heading without text takes the heading
off, and at the start of one puts a line above it. The text eases into its new look as you type: bold thickens, a
heading grows, the marks fade in.

Arrows and dashes look like what they stand for: `->` shows as →, `<-` as ←, `<->` as ↔, `-->` as a long ⟶, `=>` as ⇒,
`--` between words as an en dash and `---` as an em dash (`--force` stays as it is), `...` as an ellipsis, and `<=`,
`>=`, `!=` and `+-` as ≤, ≥, ≠ and ±. Only the look changes: the file keeps what you typed, other apps read it as
before, and next to the caret it shows, so you can change it. In code, maths and links' addresses nothing changes, and
a backslash keeps one as it is (`\->`).

The title of a new note has the caret first, so you type its name straight away. Return, Tab, ↓, or → at its end go on
into the text, and ↑, ←, or Delete at the very start of the text go back up into the title, on the Mac and on an iPad
or iPhone with a keyboard alike. A note you leave with no text in it, or only spaces, is deleted, whatever its name:
a new one as if you had never made it, any other to the Trash (Recently Deleted on iPhone and iPad), where Undo
brings it back from. Its card leaves Recent as you go. One with a reminder or a star stays; turn off Delete notes
left empty in Settings to keep them all. Deleting a note yourself asks first if there is something in it, typed or
handwritten, and an empty one goes right away; turn off Ask before deleting notes in Settings to delete without the
question.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/typing-dark.webp">
  <img alt="Typing at the end of a note: two hash marks show with the level H2 in the margin while Sunday is typed after them, then fold away into the heading Sunday, a checklist item appears, and the stars around lake and the equals signs around coffee show while the caret is next to them, then fold away into bold and a highlight" src="Design/screenshots/typing-light.webp">
</picture>

Nothing moves while you select text or hold the mouse button, so a selection never jumps. Long notes type and scroll
without a stutter.

### Pictures, links and files are objects

Pictures, `[[links]]` to other notes and files you drop in behave as in Notes: the caret steps over them, Backspace
removes one whole, and their Markdown never shows. Type `[[` for suggestions; a link to a note that doesn't exist yet
is drawn dashed and creates the note with a click. Web links show their text with a small pencil that edits the
address. A PDF or any other file on a line of its own becomes a card with a preview, and Space opens it in Quick Look.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/objects-dark.webp">
  <img alt="Further down the Kyoto note: a plan with a dashed link to the note Nara that doesn't exist yet, a web link with its pencil, a highlight, a Good to know callout, a table of days and areas, and a card for Flight tickets.pdf" src="Design/screenshots/objects-light.webp">
</picture>

Paste or drop a picture, from the Finder, Photos or Safari, or choose it with Attach File (Edit › Attach File… on the
Mac), and it's saved next to the note, in a hidden `.assets` folder, as PNG or JPEG so that other apps can show it. A
file that's already in one of your folders isn't stored twice: it goes in as a link to it where it is, `![[Kyoto.jpg]]`,
which shows the picture or the file's card all the same and follows the file when it moves (drop it with Option held for
a copy). A folder from your folders goes in as a link to it; folders are never copied into a note. Copy a file in the sidebar with Copy in its menu, or the open one with ⇧⌘C, and paste it in a note, the Finder,
Mail or Messages; a small capsule says what was copied. Drag
a picture or file card to another place in the note to move it, or into another note, a folder in the sidebar, the
Finder or another app for a copy. On the Mac a caret shows where it will go while you drag: at the start of the line it
goes before, or at the end of the one it goes after, since a picture always has a line of its own. Delete it from the note and the file goes to the Trash once you leave the note, unless
another note in the folder still uses it. Move a note to another folder and its pictures move along.

### Drawings

Click the pencil in the toolbar and draw right in the note, as in Notes. Drawing starts where you are, and the note
doesn't move: in the drawing on screen, or in a new one below the line you're writing on, at the end of the note when
it's on screen, or else below the line in the middle of the screen. A new drawing is as wide as the text and grows as
you draw near its lower edge, so you can keep going down. As in Notes, there's no frame around it: you draw in the space
between the lines of text, and at the end of the note anywhere below the text. Text stays text: you draw in the
drawings, never over the words. On iPad you don't need the pencil at all: write with Apple Pencil anywhere in the text
and a drawing starts there, with your stroke in it, on an empty line or below the line or table you touched, while a
tap with Apple Pencil still puts the caret. On iPhone and iPad it is PencilKit with Apple's own tool picker, so Apple Pencil with
its pressure and tilt, the ruler and the lasso work as they do in Notes; one finger draws and two scroll, or, where only
Apple Pencil draws, a finger scrolls. On the iPhone, Undo is in the bar at the top while you draw, as in Notes; touch
and hold it for Redo. On the Mac you draw with the mouse, the trackpad or a tablet's pen, with a pen, pencil, marker or
eraser from a palette at the bottom of the note; hold Shift for a straight line. Done, Escape or a click in the text
puts the drawing back in the text, as tall as what you drew; start typing and the text goes on below it. Tap a drawing
(double-click it on the Mac) to draw in it again.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/drawing-dark.webp">
  <img alt="The note Getting to the ryokan open for drawing: a sketch of the way from the station over the river to the ryokan, ringed in red, between the lines of text with no frame around it, and the palette with pen, pencil, marker, eraser, width, colours and Done at the bottom" src="Design/screenshots/drawing-light.webp">
</picture>

Each drawing is a PNG in `.assets`, which every Markdown app shows, with white behind the ink so it reads in dark
mode too. Next to it, a `.drawing` file keeps the strokes, so you can go on drawing in it later, on any of your
devices; the picture is made again from them a moment after every stroke.

### Handwritten notes

On iPhone and iPad a note can also be written by hand, as in GoodNotes. On the iPad, New Note asks which: a typed
note, or a handwritten one on blank, lined, squared, dotted or Cornell paper, each shown as its first page looks, and
one tap makes it. On the iPhone it makes a typed note; Settings › New Notes says what it makes on each device, typed,
handwritten or asked. Until you write in a new note, Typed and Handwritten at the top turn it into the other kind with
one tap, and a new handwritten note you leave without writing in it goes away, as an empty typed one does. A folder's
menu, ⌥⌘N and ⌘K make a handwritten note too. It is a PDF in the folder, opened with the pen on, its pages A4 or US
Letter as Settings says. The tools are
the system's, as in Notes: pens, pencil, marker, eraser, lasso and ruler, with Apple Pencil or a finger. Pull past the
last page and let go, and a new one comes, of the paper and size of the page before it. Page in the toolbar adds a
page after the one in view, gives a page other paper with everything on it, or takes it out. All Pages, the grid in
the toolbar (in Add on the iPhone), shows every page small, side by side: drag one to another place, touch and hold one
to duplicate or delete it, or tap one to go to it; what is on a page goes with it. Add, in the toolbar and
in the tool picker, puts a photo, a picture from the camera, a scan or a picture from Files on the page; it comes
picked, to drag where you want it, and the lasso picks it up again later, with the strokes around it, to move, resize,
turn, duplicate or delete. Undo goes back through strokes, pictures and pages alike.

A handwritten note is a PDF like any other, and every PDF works the same way: write after the last slide of a
lecture's PDF on a page of squared paper as large as the slides, or put a photo of the board next to them. What you
write is saved into the PDF a moment after you stop, and every PDF app shows it: the paper's lines are part of the page,
strokes are lines every app draws sharp and ink you can erase in Preview, and a picture keeps the JPEG it came as. On the Mac a handwritten note opens as
any PDF does, its writing as sharp as the page, and the pencil writes on it there too.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/handwriting-dark.webp">
  <img alt="Lecture 4.pdf on an iPad with the pen on: notes on eigenvalues on Cornell paper, written by hand, with an equation marked in yellow, a photo of the blackboard on the page, the result ringed in red and a sketch of two arrows, and the tool picker below; in front of it an iPhone showing All Pages, the note's five pages small on Cornell, squared, lined and dotted paper" src="Design/screenshots/handwriting-light.webp">
</picture>

### Tables, diagrams, code and maths

Tables are drawn as tables, Mermaid diagrams as diagrams (natively, without a web view), code with highlighting for
about forty languages, and LaTeX maths as typeset formulas. Click into a diagram or formula and its source appears,
with a live preview. A table stays a table while you type in it, as in Notes: you type in its cells, the one you're in
has a ring, and only the marks of what you write there show, next to the caret, as everywhere else in a note. A handle
on top of the column you're in and one beside the row open their menus: add a column on either side, align it or
delete it; add a row above or below, or delete it; Clear empties a row or column and keeps it. With the pointer over a
table, a + along its right and bottom edges adds a column or a row. Tab and the arrow keys go from cell to cell, Return
makes a new row under the one you're in, and Return in an empty last row leaves the table. Delete in a row with nothing
in it marks the row in red, with a Delete Row button; Delete again deletes it, and anything else leaves it. An empty
column, or a table with nothing in it, goes the same way. ⌥⌘⌫ and ⌃⌘⌫ delete the row and the column you're in, as in
Numbers. A `|` typed in a cell stays in it, and the file stays plain
Markdown, the `|` written `\|`. Table in the toolbar, or Format › Table › Insert Table (⌥⌘T), puts in an empty one of
two columns to type in; with the caret in a table, the same button and Format › Table add and delete its rows and
columns. If you'd rather see a table's Markdown, the bars between cells and the dashes under the header, turn on Edit
tables as Markdown in Settings › Text. A table with a row of more cells than its header has, and an AsciiDoc table,
show their source when you click into them. Point at a code block and a button in its corner copies the code. Callouts
in GitHub's and Obsidian's `> [!note]` style get their colour and symbol.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/blocks-dark.webp">
  <img alt="The note Notebook roadmap with a Mermaid diagram from Files to Markdown, Editor, Index and Search, a table of milestones and a Swift code block with highlighting" src="Design/screenshots/blocks-light.webp">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/math-dark.webp">
  <img alt="The note Week 3 with inline maths, the typeset formula A x = lambda x, and an Exam callout" src="Design/screenshots/math-light.webp">
</picture>

### AsciiDoc too

Notes can be AsciiDoc as well as Markdown: a `.adoc` file, as documentation in many repositories is written, is a note
like any other, shown as it reads and typed in its own marks. Section titles, lists and checklists, terms with their
descriptions, `NOTE:` and `[WARNING]` blocks as callouts, examples and sidebars as boxes, tables with the column widths
their `cols` give and cells over several lines, listing and source blocks with highlighting, pictures, and `include::`
as a card of the file it brings in. The header's attributes fold into one line, as a Markdown note's properties do, and
a block's attributes, such as `[source,python]`, fold away until the caret comes to them. Lines wrapped by hand run on
as one paragraph, as Asciidoctor shows them, ` -- ` reads as a dash and `->` as an arrow; next to the caret you see
what is written.

Typing writes AsciiDoc: ⌘B makes `*bold*` (`**bold**` inside a word), strikethrough is `[.line-through]#…#`, Return
continues `*` and `.` lists, Tab nests an item as `**`, `==` gets its space as a heading's `##` does, and Return in a
paragraph starts the next one with the blank line AsciiDoc needs; ⇧Return breaks the line with ` +`. Return and Tab
work in `|===` tables, and Return after `----` closes the block. Links to other files (`xref:`, `link:`, `include::`,
`image::`) follow them when they are renamed or moved, and a click on `<<goals>>` scrolls to its section. A new note in
a folder of mostly AsciiDoc files is one too; elsewhere new notes are Markdown.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/asciidoc-dark.webp">
  <img alt="The AsciiDoc note Sync service on the iPad: its title How a note gets to your other devices, its header folded into 3 attributes, a lead paragraph with an em dash, a Note callout, a numbered list, a table of steps and a Swift source block" src="Design/screenshots/asciidoc-light.webp">
</picture>

### Find anything

Search, at the top of the sidebar on the Mac (⌘K or ⌥⌘F) and the search field on iPhone and iPad, finds notes, files
and folders by name, the headings in notes, and words in notes
and PDFs, with the page they're on. It also reads the words in pictures, in scanned PDFs and in the handwriting of
drawings, so a photographed receipt or a scanned letter turns up too. Type several words in any order; notes that have
them together come first. Names are found loosely too, best first: by the first letters of their words ("kytr" for
Kyoto trip) or with a letter wrong ("ryokna" for the ryokan); names that only have the letters somewhere in them come
last, under Similar Names. A result opens where it was found: the note scrolled to the words with them selected (they
bounce as Find does in Safari), a PDF at its page, a heading, or the picture in a note. Return opens the first match,
and the last suggestion is always a new note with what you typed as its name; with nothing but similar names found,
Return makes that note. With an empty field, it lists what you opened last. On iPhone and iPad it finds the single files
you keep under Files too.

Search runs in the background on every core, a few milliseconds a letter even in a whole iCloud Drive, so typing never
waits for it; the results stay until the new ones are there. Notebook keeps what it has read between launches, so search
finds everything the moment it opens, and then reads only the notes and PDFs that changed since; the very first time,
while it is still reading your files, it finds what it has read so far. Pictures, scans and drawings are read on your
Mac, iPhone or iPad with Apple's own text recognition, in the background and once each; Settings › General › Search
turns it off.

Your notes are in Spotlight too, on the Mac and on iPhone and iPad: it finds a note by its name or any word in it, with
its first lines and its folder, and picking it opens it in Notebook. Search in App takes the words to ⌘K. Notes in
hidden folders stay out of Spotlight, and it follows as you write, rename, move and delete notes.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/search-dark.webp">
  <img alt="Search clicked at the top of the sidebar: ⌘K over the note Kyoto trip with kyoto typed in, the note Kyoto trip under Files, matches in Budget, Getting to the ryokan and page 1 of Flight tickets.pdf under In Notes and PDFs, the receipt in Budget under In Pictures and Drawings, then New Note kyoto" src="Design/screenshots/search-light.webp">
</picture>

### Everything with ⌘K

⌘K opens a field over the window, as Spotlight does; on the Mac it is what Search at the top of the sidebar opens. It
finds everything search finds, and runs what the menus do:
for the note that is open (rename it, move it, duplicate it, set a reminder, draw, export, print, move it to the
Trash), the text styles, a new note or folder, back and forward, the sidebar and outline (beside To-dos, its month),
the text size, the typeface, and Settings, each with the keys that do it without ⌘K. Type a few letters of a command,
or `>` first to see only commands. Move To… lists the folders as you type their names. The arrow keys and Return pick,
Escape closes. On an iPad with a keyboard, ⌘K works the same.

### To-dos

Every open checkbox in your notes is a to-do, and To-dos at the top of the sidebar shows them all in one list, as
Reminders does: what is overdue, then today's, tomorrow's, the next seven days', later ones, and those without a date,
each with the lines indented under it (its sub-to-dos, points and notes) and the note it is in. Notes with a reminder
are in the list too, and the number on To-dos counts what is due today or overdue. Tick a to-do off in the list,
or a sub-to-do under it, and it is ticked in its note; a to-do stays three seconds, ticked, before it fades away, in case
you want to untick it, and it stays in its place meanwhile. Click the note's name to open the note at it. Drag a to-do
into another group, or choose Today, Tomorrow, This Weekend or Next Week in its menu, and its date moves; Undo (⌘Z, or
shaking the iPhone) puts it back. To delete a to-do, swipe it to the left on iPhone and iPad and tap Delete, or swipe it
all the way across, as in Reminders; on the Mac, click beside its words to select it and press Delete. Delete is in its
menu too. Its line goes from its note with the lines under it, and Undo puts them back where they were. If you keep your to-dos in another app, turn off Show To-dos in Settings › Sidebar (on iPhone and iPad, in
Settings): the list goes, and Notebook doesn't remind you of to-dos either.

A to-do doesn't have to be in a note. New To-do at the end of a group adds one there, for that day, or without a date
under No Date; New To-do in the toolbar, at the bottom on iPhone and iPad as in Reminders, adds one for today. Type its
words and press Return for the next one; one you leave empty goes again. It works like any other to-do and shows no
note's name. When it belongs somewhere, choose Move to Note… in its menu and pick a note in ⌘K, by its name or from the
notes with checklists and those you opened last: it goes after the note's last to-do, with the lines under it, or at
the end of a note without one, and Undo takes it back out. Notebook keeps these to-dos in a checklist of its own (see
[How notes are stored](#how-notes-are-stored)).

To see what is open for one project, choose Show To-dos in a folder's menu: right-click it or use its ⋯ in the sidebar
on the Mac, touch and hold it on iPhone and iPad, or use the ⋯ of the folder you are in on iPhone. To-dos then lists only
what is in that folder and the folders in it, in the same groups by day, with the folder's name under the title and,
on each row, the way to its note ("Challenge Roth 2027 › Logistics"). The × next to the name shows every to-do again,
as the To-dos tile, ⇧⌘R and ⌘K do, and on iPhone Back goes to the folder. The list follows the folder when you rename
or move it, and shows every to-do once the folder is deleted or hidden. To-dos in no note are in no folder, so they
aren't in it, and New To-do there adds to a note called To-dos in the folder, made the first time. The number on the
tile, notifications and widgets stay about all your to-dos.

Click a to-do's words to change them where they are, as in Reminders. A Notes line slides in under them, in smaller
letters: what you type there becomes a line indented under the to-do, its notes. Shift-Return starts a line under the
words; Return in that line starts the next one of the same kind, Tab and ⇧Tab move it in and out, and `[ ] ` or `- `
typed at its start make it a sub-to-do or a point, as in a note. Return on the to-do's words, Return on an empty line,
Escape or a click outside the to-do is done; what you type goes into the note as you go, and a line you leave empty
goes. Under the to-do are capsules for its day, its time and its place, as Reminders has them: a grey symbol until it is
set, then the value in the accent colour with an × that takes it away; and one for a sub-to-do. Each opens a dropdown,
as in Issues, that you can type in at once: "thursday in 3 weeks", "fri 9am", "the 12th" or "12.11." for a day, "930" or
"evening" for a time, a name for a place in Apple Maps. It shows what that could mean, Return or a click takes the one
that is lit, and the arrow keys go through the others; without typing, pick Today, Tomorrow, This Weekend, Next Week or
a day in the month, a time of day, Current Location, Home, Work or a place you used before, and whether it's for
arriving or leaving. On iPhone and iPad the same buttons are in a bar of glass above the keyboard, across the screen
as the bar in a note is: a grey symbol until it is set, then the value on a tint of the accent colour, as the pills in a
note show it; a line in and out while you're in one; and on its own at the right, the button that hides the keyboard
and is done. A tap on the day, the time or the place turns the bar into a field to type it in, with the keyboard still
up, and the choices rise above it on glass; tap one or press Return, or × to leave it as it was, and the keyboard goes
back to the to-do. Choose a Day… shows a month to tap, and Home or Work, until you've chosen their address, a page for
it, each with the way back at the top. A tap on the date or place under the to-do opens the same. While you edit a
to-do it stays where it is, even with another day; it moves to that day's group when you're done.

Home and Work are there as in Reminders. Apps can't read the Home and Work that Apple Maps shows, so the first time you
tap one you choose its address: on iPhone and iPad from your own card in Contacts, which is where Maps has them, or
where you are now, or by searching. Notebook sees only the address you tap, keeps it for your other devices through
iCloud, and names the place Home or Work in the to-do. Touch and hold it, or right-click it on the Mac, to change the
address or forget it.

In a note, a to-do gets a date, a time and a place as a reminder in Reminders does: point at it and click the bell after
its words for the date's dropdown, or right-click it and choose Remind Me… for all of them at once; on iPhone and iPad
tap the bell above the keyboard while you're in it. Remind Me offers Later Today, This Evening or Tomorrow, or turn on
Date, Time and Location: search Apple Maps for a place, or take Current Location, Home or Work, and say whether it's for
arriving or leaving. The day, the time and the place then show as small pills after the to-do's words, red once the time has
passed; a click or a tap on one opens its date or its place to type or pick, as in To-dos. At that time, or when you get there,
a notification brings the to-do and its notes, with Remind Me in 1 Hour and Done. A day without a time reminds you at
9 in the morning, and a place once, the first time you get there.

Unlike a note's reminder, a to-do's date and place are written into the note, after its words, the way Obsidian's
Tasks and Reminder plugins write them: `⏰ 2026-10-24 14:00` for a day and a time, `📅 2026-11-01` for a day, and
`📍 [Pharmacy](https://maps.apple.com/?ll=…)` for a place, a link any app opens in Maps. So they go with the note to
your other devices and other apps, and a to-do keeps its date however and wherever you edit it. Notebook reads what
Obsidian's other plugins write too, and keeps their way when a date changes: the Reminder plugin's
`(@2026-10-24 14:00)`, the Kanban plugin's `@{2026-10-24} @@{14:00}` and Dataview's `[due:: 2026-10-24]`. The Tasks
plugin's other fields, such as how important a to-do is (`⏫`), how it repeats (`🔁 every week`) and when it is
scheduled (`⏳ 2026-10-26`), show as grey pills and stay as they are.

A to-do repeats as it does with the Tasks plugin: write `🔁` and a rule after it, such as `every day`, `every weekday`,
`every 2 weeks`, `every Monday`, `every month on the 1st`, `every month on the last Friday` or `every year`, and `when
done` at the end to count from the day you tick it rather than from its date. Ticking it off, in the note, in To-dos or
in its notification, writes the next one on the line above, open, and marks the one you ticked with the day,
`✅ 2026-10-26`, as Tasks writes them, so the note goes on the same in Obsidian. Its dates move
on together: the day it is due (`📅`) or its time (`⏰`), and when it is scheduled (`⏳`) or starts (`🛫`), each as far
from the next day as it was. `every month` from 31 January is 28 February, as in Tasks. The lines under it stay with the
one that is done. One Undo takes both back, and so does unticking it in To-dos while it still shows ticked; its
reminder moves to the next one.

A checkbox can hold more than a space or an x, as in Obsidian: `[/]` is in progress and shows a half-filled circle,
`[-]` is cancelled, grey and struck through, and the marks Obsidian's themes draw, such as `[!]`, `[?]`, `[*]` or `[>]`,
show their sign in the circle. As in the Tasks plugin, all but done and cancelled are still to do. Right-click a to-do
in To-dos to mark it in progress or cancelled.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/todos-dark.webp">
  <img alt="The To-dos tile selected at the top of the sidebar, with 4 on it, next to Favorites and above Recent's cards. The list shows Overdue with Return the library books from yesterday in red; Today with Water the plants, every week, Pick up the dry cleaning at a time later in the day, its two notes under it, and Send the map to Mia later still, then New To-do; Tomorrow with Book a table for Saturday, in no note, the note Questions for Dr. Weber and Market shopping, with its sub-to-dos Tomatoes and basil, Burrata and Bags, ticked, under it. Each row has a circle to tick it and the note it is in" src="Design/screenshots/todos-light.webp">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/todo-editing-dark.webp">
  <img alt="Pick up the dry cleaning being edited in To-dos: a Notes line in small grey letters under its words, its two points, and below them capsules: Today and its time in blue, each with an ×, and grey symbols for a place and a sub-to-do, with the note Errands at the end of the row. Under Today a glass dropdown is open with “thursday in 3 weeks” typed in its field and Thursday in 3 Weeks lit under it, with its date" src="Design/screenshots/todo-editing-light.webp">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/todo-reminder-dark.webp">
  <img alt="The note Errands, its to-dos followed by pills: Yesterday in red, Today with a time, the pharmacy at Rosenthaler Platz and a day next month on Renew the passport, which is half done, with a sub-to-do ticked and one not under it; every week and Today on Water the plants; Sell the old bike is cancelled, grey and struck through. Remind Me is open for Buy plasters, with Date and Time off and Location on: the pharmacy on a map with the circle around it, and Arriving or Leaving" src="Design/screenshots/todo-reminder-light.webp">
</picture>

### A month beside To-dos

On the Mac, To-dos can have the month beside it, on the right where a note has its outline: the calendar button at the
end of the toolbar, View › Show Calendar or ⌃⌘I opens it, and it stays open or closed as you leave it. A dot marks every
day with an open to-do or a note reminder, and today is ringed; `‹` and `›` go through the months, Today jumps back.
Click a day and its to-dos and reminders are listed under the month, in the order To-dos has them: tick one and it is
ticked in its note, click its words and the note opens at it. Drag a to-do from the list, or from the day's list, onto
another day: its date moves in its note, a time it had stays, and Undo (⌘Z) gives the old day back. One with no date
gets that day. With To-dos limited to a folder, the month shows only what is in it. It shows the dates your notes
carry, not the events of the Calendar app.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/calendar-dark.webp">
  <img alt="To-dos in the window with the month beside it on the right: December with ‹, › and Today above the weekday initials, today the 2nd ringed and a dot under the days with an open to-do, the 1st, 2nd, 3rd, 5th and 26th; under the month today's three to-dos, Water the plants, Pick up the dry cleaning at 2:00 PM and Send the map to Mia at 3:00 PM, each with a circle to tick it and the note it is in" src="Design/screenshots/calendar-light.webp">
</picture>

### Remind me of a note

Questions for the doctor, points for a meeting: Remind Me… brings a note back at the time you choose, or when you
arrive at or leave a place. Pick Later Today, This Evening or Tomorrow, type the time in a few words, set a date and a
time, a place, or both, in a popover like a reminder's details in Reminders. It reads "friday evening", "tomorrow at
9", "fri 3pm", "in 3 weeks", "in 2 hours", "next monday", "the 12th" or "12.11."; as you type it shows what that could
mean, and the date and time below follow the one that is lit. Return or a click takes it, and the arrow keys go through
the others. A day without a time is at nine in the morning. The note then shows a bell and the time under its title
("Tomorrow 8:30") and a bell in its row; a click on it changes the time or removes the reminder, and once the time has
passed it turns red. At that time a notification comes with the note's name, the time and its first points: what is
still to do first, then the rest, without pictures or front matter. It is Time Sensitive, so it gets through a Focus.
Tap it to open the note, or choose Remind Me in 1 Hour or Done. A to-do's Remind Me reads typed times the same way.

On the Mac, Remind Me… is in the note's ⋯ menu, the sidebar's right-click menu and the inspector; on iPhone and iPad it
is in the ⋯ menu, on touch and hold, and, once you add it in Settings › Writing Bar, as a bell above the keyboard. The
reminder isn't written into the note, so the file stays as it was and the time or the place doesn't go along when you
share it. Places remind you on iPhone and iPad, which watch them while Notebook may use your location ("While Using");
a Mac can set one, and your iPhone reminds you.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/reminder-dark.webp">
  <img alt="The note Questions for Dr. Weber with a bell and Tomorrow 8:30 under its title, a bell in its row in the sidebar and a Reminder section in the inspector; Remind Me is open below the title with fri typed in its field, and Friday, Friday Afternoon and Friday Evening to choose from above Date and its day, Time, and Location" src="Design/screenshots/reminder-light.webp">
</picture>

### Earlier versions of a note

Notebook keeps earlier versions of your notes as you write: the note as it was when you start changing it, a version
every ten minutes while you write, and one when you stop, as you close the note, go to another one or switch to
another app. On the Mac, File › Revert To › Browse All Versions… shows them in a sheet: the versions on the left, by
day and as "15:32 · iPhone", and the one you pick on the right, as the note looks. Show Changes marks what was added
since then in green and what was taken out in red, line by line and, in a line that changed, word by word, with a + or
a − in the margin. Restore puts the version back as one change that Undo (⌘Z) takes back, and keeps the text you had
as a version first; Copy Text copies it. File › Revert To › Last Opened goes back to the note as it was when you
opened it. On iPhone and iPad, Version History is in the note's ⋯ menu: the list by day, and a tap opens a version
with Show Changes, Restore and Copy; the iPad shows the list and the version side by side, as the Mac does.

Each version is a plain copy of the note's Markdown. Those of notes in iCloud go into Notebook's own iCloud folder, so
they reach your other Macs, iPhones and iPads; those of notes anywhere else stay on the device. Notebook keeps every
version from the last hour, then one an hour for a day, one a day for a month and one a week for a year. Versions
follow a note you rename or move in Notebook, and go to the Trash with it, so Undo or Put Back brings them back; a new
note given its name starts without them.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/versions-dark.webp">
  <img alt="Browse All Versions over the note Kyoto trip: on the left its versions by day, from Today back two weeks, each with its time and Mac or iPhone; on the right a version from the iPhone with Show Changes on, the first paragraph as it was on red with a minus and as it is now on green with a plus, the words that changed marked stronger; at the bottom Show Changes, how many lines were added and taken out, Copy Text, Done and Restore" src="Design/screenshots/versions-light.webp">
</picture>

### A symbol and a colour for a folder

Folders start out as plain folders. To find one at a glance, right-click it and choose Customize Folder…, or on iPhone
and iPad touch and hold it, and give it a colour and a symbol or an emoji instead of the folder. It shows in the
sidebar as soon as you pick it. There are over 300 symbols and the emoji in groups, a few suggested for the folder's
name (a plane for Travel, a fork and knife for Recipes), and a search that finds them by their names and by what they
are for ("recipe", "japan"). The folder among the symbols brings back the plain folder, and the crossed-out circle takes
the colour away; Undo (⌘Z) takes back everything you changed in one go.

Notebook keeps them where the Finder keeps what its own Customize Folder chooses: the symbol or emoji on the folder,
and the colour as one of the Finder's colour tags, which tint folders in the Finder. They stay with the folder when you
rename or move it, iCloud Drive takes them along to your other devices, and a folder you customized in the Finder
shows the same in Notebook.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/customize-dark.webp">
  <img alt="The sidebar with Travel as a blue plane, Cooking as an orange fork and knife, Design as a palette emoji and University as a purple mortarboard, and Customize Folder open next to Travel: the plane in blue, a row of colours, Symbols and Emoji, a search field, and the symbols suggested for Travel above the groups of symbols" src="Design/screenshots/customize-light.webp">
</picture>

### PDFs, pictures and every other file

Notebook is a browser for your folders, not only for notes. A PDF opens right in the window the way Preview shows it, its
pages one under the other: there at once, and back where you left it when you return. Handwriting added with Markup or
with Preview on iPhone, iPad or the Mac is as sharp as the text, and a PDF changed in another app or on another device
shows the change while it's open. The
pencil above a PDF lets you write and draw right on its pages, where you are: on iPhone and iPad with Apple Pencil and
the system's tools, on the Mac with the mouse, the trackpad or a tablet and the palette from drawing in notes, while two
fingers still scroll. On iPhone and iPad you also put pictures on the pages and add, move and duplicate pages, as in a
handwritten note, and what you draw is saved as you go; on the Mac it is saved when you click the pencil again or press
Escape. The strokes are in the PDF, as lines every PDF app shows sharp, and Notebook can change them later on any of
your devices. Preview, Files and Quick Look take them for their own Markup's ink, so you can go on writing and erasing in
either app, back and forth, and the writing stays as sharp as it was. On the Mac, select text and press ⌃⌘H, or right-click it, to highlight it in one of five colours; right-click a highlight to
change its colour or remove it. Highlights are the PDF's own, as Preview's are, and ⌘Z takes them back. The pen above a
picture marks it up as in Files on iPhone and iPad, and saves what you add into the picture itself. A
picture fits the window on the same grey, never larger than it is; pinch or double-click to zoom in on a spot. A video plays with the system's
controls, as in QuickTime Player. A spreadsheet or any other file opens in Quick Look. The inspector shows a file's
details, and "Open in" hands it to its own app, as a double-click on it in the sidebar does. In the sidebar and the
lists each kind of file has a symbol of its own, in the accent colour as folders are; Icon Colours in Settings › Sidebar
(Settings › Files on iPhone and iPad) gives notes, PDFs, pictures, videos, audio and other files colours of their own.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/quicklook-dark.webp">
  <img alt="Flight tickets.pdf open in the window, its page on grey as in Preview, the booking reference highlighted in yellow, the flight out underlined in red and the way back ticked in green, with its kind, size, page count, dates and folder in the inspector" src="Design/screenshots/quicklook-light.webp">
</picture>

### A Mac app, made of the Mac's parts

The window is built from the system's own pieces: a source-list sidebar, a toolbar laid out as Notes' is, with Aa,
Checklist, Table, Attach and the pencil in the middle and the share menu on the right, an inspector, Settings, alerts, PDFKit, AVKit and Quick Look. It follows the system's light or dark
appearance. Menus are the exception, drawn as Linear draws them: right-click anything, or open Aa or ⋯ in the toolbar,
and a glass panel opens with a symbol and the keys beside each entry and, in a longer menu, a field on top. Type in it
and it finds any entry, also inside a submenu: "pdf" in the ⋯ menu finds Export As › PDF…. A submenu opens as the
pointer rests on its row and stays while the pointer heads for it across other rows. Move To lists your folders with
their own symbols and colours; type a folder's name and press Return. The right-click menu of a note's text has Format
too. The menu bar stays the Mac's. The sidebar starts as the iPhone's first screen does, as Reminders' does on each device: To-dos and
Favorites as tiles with their counts, a click showing the list in the note's place; Recent, cards with a picture of the
top of each note you opened last, pictures and all, which keep their places while the pointer is on them; and every
folder with how many files are in it. Some of the sidebar's manners come
from Notion: the row under the pointer gets a soft fill, with ••• for its
menu and, on a folder, + for a new note in it; a section's name has the same two, and a click on it folds the
section. The inspector shows a note's outline, with the section you're reading marked and a word count; a click on
a heading scrolls there. On the Mac it reaches the top of the window as the sidebar does, with its button above it, and
beside To-dos it holds [the month](#a-month-beside-to-dos). In Settings › Text you pick the typeface (San Francisco,
New York, Rounded or Monospaced,
each shown in itself), the size, the line spacing and the line width; on iPhone and iPad the system's text size makes
notes larger or smaller on top of that, as it does the text of other apps (not in a PDF or printout). The icon is the cover of a leather notebook, filling the icon with its elastic band and
a ribbon hanging from the top, and Settings › App Icon makes it yours: pick the leather, the band and the ribbon, and
the Dock shows your notebook while the app is open. Links, the caret, folders and the icons of files are in ink blue to go with it, or in the accent colour you chose
in System Settings. Press Space on a note in the Finder, or tap one in the Files app on an iPhone or iPad, and Quick
Look shows it in the same look, with its title on top. The icons of notes in the Finder and the Files app show the top
of each note that way too.

### On iPhone and iPad

The same notes in the same editor, laid out the way each device works. On the iPhone you go into one folder per screen,
as in the Files app, and a note opens on a screen of its own; swipe from the edge to go back. The first screen starts
as Reminders' does, with To-dos and Favorites as tiles, each with its count; then Recent, a row of cards you swipe
through, each with a picture of the top of a note you opened last, its name and its folder; then the folders in each
folder you opened, each with how many files are in it. A folder with folders in it has an arrow that unfolds
them below it, greyed, so a folder in a folder is one tap away. New Folder, search and a new note sit at the bottom,
as in Notes, and search finds everything it finds on the Mac. While you write, a bar floats above the keyboard with
Aa, a checklist, a table, attachments, a link, undo and the formatting, a page of tools at a time. On its left, up to
two buttons for where the caret is come and go: the next cell of a table, opening the link you are on, a to-do's bell,
the style you are in, tinted, to take it off with a tap, and moving a list item in or out; you tick a to-do on its own
checkbox. In a table, Table in the bar is the table's menu, and a tap on the handle of a row or column brings up the
system's edit menu over it: Add Above and Add Below, or Add Left and Add Right, Align, Clear and Delete. On its right,
always, a circle of its own hides the keyboard. Which tools and in what order is yours to choose: touch and hold
the bar, or tap the sliders after its last tool, or go to Settings › Writing Bar. Aa brings up the Format panel in the
keyboard's place, as in Notes: the text styles, bold, italic and the rest, lists, indenting and quotes. Pictures come
from the camera, the document scanner, your photos or the Files app. The pencil, at the bottom of the screen or in the
bar, draws in the note with Apple's tool picker. Tap a checkbox to tick it, a link to
follow it, a picture to look at it, a drawing to draw in it; touch and hold a picture and drag it to move it in the
note, or let go to copy, share or delete it. Swipe a file to move or delete it, or to make it a favourite; touch and
hold it for everything else. Open File in the ⋯ menu opens single files from anywhere the Files app reaches, for apps
such as Nextcloud that give other apps their files but not their folders; they show under Files, below the folders,
in Recent and in search, and open from there in later runs too. Its menu is the system's own, as are those of buttons such as ⋯ and Attach, with a symbol
beside each entry; Move To in them asks for the folder in a sheet, as Files does.

The iPad has the Mac's layout: the sidebar, with the iPhone's first screen at its top and its folders opening in
place, the note next to it, and the outline in an inspector. To-dos and Favorites show next to the sidebar, in the
note's place. New Note at the top of the sidebar, or in the note's toolbar while the sidebar is hidden, asks whether
to type or write by hand. In portrait the sidebar steps aside once you have picked a note. With a keyboard, the Mac's shortcuts
work, the menu bar has the Mac's File, View, Go and Format menus, the marks show next to the caret as on the Mac, and
the bar above the keyboard steps aside, as in Notes: Aa, Checklist, Table, attachments and the pencil are in the
middle of the toolbar at the top, as on the Mac. Drag
pictures from Photos into a note, or files onto a folder in the sidebar. A window as narrow as a phone gets the iPhone's
screens.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Design/screenshots/devices-dark.webp">
  <img alt="Notebook on an iPad, with the note Kyoto trip and its outline next to it, and on an iPhone in front of it, with the same note on a screen of its own and a checklist and attachment button at the bottom; in its packing list, Power adapter, type A has a Monday pill after it" src="Design/screenshots/devices-light.webp">
</picture>

## What it does

- **Notes are files.** The title is the file name: rename a note by editing its title, and links to it in other notes
  follow, as they do when you move it or rename or move its folder. New notes go into the folder you're in; made
  anywhere else, they go to the default folder you choose in Settings, an Inbox at the top of the first folder you
  opened until you do: a Notes folder when that is Notebook's own on an iPhone or iPad, where iOS keeps the Inbox for
  files other apps send. One you leave empty goes away again.
- **Markdown and AsciiDoc.** A `.md` note is Markdown and a `.adoc` note AsciiDoc, each shown and typed in its own
  marks, with its to-dos in To-dos, its headings in search and the outline, and its links following moves. See
  [AsciiDoc too](#asciidoc-too).
- **Moving from Apple Notes.** Export notes from Notes as Markdown, then Import from Apple Notes brings them in,
  each with its pictures and files next to it and its links to the others working, in the folders you exported them
  into. See [Moving from Apple Notes](#moving-from-apple-notes).
- **A new note from anywhere.** New Note is in Shortcuts, Spotlight and Siri ("New note in Notebook"), a widget for the
  Home Screen, the Lock Screen and the Mac's desktop, and a control for Control Center, the Lock Screen and the iPhone's
  Action button: Notebook opens with a new note in the default folder, the caret in its title. In a shortcut of your
  own it takes text for the note to start with.
- **Widgets for the day.** Today shows the to-dos for today and the overdue ones, as Reminders does, and ticks them
  off from the Home Screen, writing the tick into the note the next time Notebook opens; Note shows a note of your
  choice, styled as in the note, on the Home Screen, the Lock Screen or the Mac's desktop. Notebook keeps what they
  show up to date; a tap opens To-dos or the note. Notes in folders you hid stay out of them.
- **Share to Notebook.** Text, links, pictures and PDFs from any app's share sheet become a new note in the default
  folder, named after the page or the first line, or go at the end of the note you opened last. Pictures and files go
  into `.assets` next to the note. The share sheet hands them to Notebook, which writes them as soon as it's open, with
  the same care as everything else it saves.
- **Folders as they are.** Open iCloud Drive or any folder with Open Folder at the end of the sidebar, or drop the
  folder from the Finder below the sidebar's sections; each is a section of the sidebar. iCloud Drive shows what the
  Finder shows in it: Desktop and Documents when they are kept in iCloud, and the folders of apps such as Pages or
  Obsidian. Folders are read and changes to files written in the background, so even a large iCloud Drive shows at once
  and nothing waits for it. Create, rename, duplicate and move notes and folders, by drag and drop or with Move To;
  Option-drag copies. New Folder in the ••• next to a section's name makes a folder at its top, New Folder in a folder's
  menu one inside it, named in place as in the Finder; the + next to a section's or folder's name makes a note there.
  Deleting moves to the Trash, never further, and Undo (⌘Z) puts it back, as it takes back a rename, a move or a new
  file. Favourites have a tile at the top of the sidebar, next to To-dos, that lists them; every folder says how many
  files are in it.
- **Single files on iPhone and iPad.** Open File in the ⋯ menu (⌘O with a keyboard) picks one file or several in the
  Files app's picker, and a file handed over by another app opens the same way. One in no folder you opened is kept
  under Files, below the folders, and in Recent, and opens again in later runs. Notebook has such a file, not its
  folder, so its menu has Remove from Notebook instead of Rename, Move To, Duplicate and Delete, and a new note made
  while it is open goes to the default folder. Search and ⌘K find these files by name and by what is in them, under
  Files, and a `[[link]]` to one finds it; what you write in one, or the app it comes from changes, is read again.
- **Sorted by name or by date.** View › Sort By, or Sort By in the ⋯ menu on iPhone and iPad, sorts every folder's
  notes and files by name, as the Finder does, or newest first by when they were last edited or made, as Notes does.
  Sorted by date, the note you write in moves to the top of its folder once it is saved, still selected; Keep Folders
  on Top keeps folders above the files either way. The dates come with the folder as it is read, so a large folder
  sorts at once.
- **iPhone and iPad.** The same editor, search and file handling, with screens made for each: one folder per screen
  on the iPhone, the sidebar on the iPad, next to the note in landscape and out of its way in portrait as the iPad
  turns. Pick iCloud Drive or any folder in the Files app's picker, or keep notes on
  the device, in On My iPhone › Notebook. A bar above the keyboard, whose tools you choose, formats, links and adds
  photos, scans and files, with buttons for where the caret is on its left; Aa opens the Format panel as in Notes.
  Deleting moves to Recently Deleted, and the file leaves the list at once, as in Notes; where a place has none,
  Notebook asks before it deletes, and Undo (shake, or ⌘Z) still brings it back while Notebook is open. There, Undo of
  a new note, folder, copy or import that you have changed since asks first too.
- **Hidden folders.** Right-click a folder you don't want to see, such as one another app keeps in iCloud Drive, and
  choose Hide Folder, or on iPhone and iPad touch and hold it. It leaves the sidebar, search and Move To, and stays
  hidden on your other Macs, iPhones and iPads through iCloud. Show Hidden Folders in the ••• next to the section's
  name, or ⇧⌘., shows hidden folders again, dimmed, with an eye by the name that hides them again; on iPhone and iPad,
  Show Hidden Folders is in the ⋯ menu.
- **Folders with a symbol and a colour.** Customize Folder… gives a folder a colour and a symbol or an emoji, found in
  groups, suggested for its name or searched for, kept on the folder as the Finder keeps them, so the Finder shows them
  too.
- **To-dos.** Every open checkbox in every note, in one list at the top of the sidebar, grouped by when it's due, with
  the lines indented under it as its sub-to-dos and notes. Tick them off there, edit them in place as in Reminders with
  a line for notes and dates typed in a few words ("thursday in 3 weeks"), open their note, or drag them to another day. A to-do takes a date, a time and a place, written after its words where
  other apps read them too, and shows them as pills; Obsidian's Tasks, Reminder, Kanban and Dataview dates and its
  `[/]` and `[-]` checkboxes are understood. A to-do with the Tasks plugin's `🔁 every week` makes the next one when
  you tick it, as the plugin does. Add a to-do in To-dos without a note, as in Reminders, and move it into a note
  later. Show To-dos in a folder's menu lists only what is in that folder and the folders in it. Settings turns To-dos
  off.
- **A month of them (Mac).** Beside To-dos, the month with a dot on each day that has something due and the picked
  day's to-dos under it. Drag a to-do onto a day and its date moves there, keeping a time it had.
- **Reminders.** Remind Me… brings a note or a to-do back at a time you choose, picked or typed in a few words ("friday
  evening", "in 3 weeks"), or when you arrive at or leave a place, with a notification of its first points or the
  to-do's notes that gets through a Focus. A note's reminder follows it when you rename or move it in Notebook, goes
  when you delete it, and reaches your other Macs, iPhones and iPads through iCloud; a to-do's goes with its note. Each
  device shows the notification itself; places remind you on iPhone and iPad.
- **Live preview editor.** Headings, bold, italic, strikethrough, `==highlight==`, inline code, links, checklists,
  bulleted and numbered lists, quotes, callouts, tables, code blocks, maths, Mermaid, footnotes and front matter, which
  folds into a small "properties" pill. Styles turn on and off where the caret is, their marks come and go as a pair,
  and the text eases into each new look. With a keyboard the marks next to the caret unfold and fold away; on the touch
  keyboard they stay hidden.
- **Pictures and files in notes.** Paste or drop them in, and drag them around the note or out of it;
  `![[embeds]]` of other notes show an excerpt, of files a card with a preview. Files from your folders go in as links
  to them where they are; from anywhere else, as copies next to the note.
- **Copy a whole file,** as ⌘C does in the Finder: Copy in the sidebar's menu, or ⇧⌘C for the file that's open, any
  kind of file. Paste it in the Finder, Mail, Messages or a note.
- **Paste a whole note.** Paste a Markdown file's contents into a new note and its `# Heading` becomes the title, the
  rest the text; a note you've named keeps its name, and the heading is left out. Pasted into the title, the first line
  is the title and the rest goes into the note. On the Mac, ⌘V in the sidebar makes the text a new note in the selected
  folder, named the same way, and copies copied files there, as the Finder does.
- **Drawings in notes,** with PencilKit: Apple Pencil, a finger, the mouse, the trackpad or a tablet. Each is a PNG
  that other apps show, with its strokes kept next to it so it stays a drawing in Notebook.
- **Handwritten notes** on iPhone and iPad: PDFs of blank, lined, squared, dotted or Cornell paper to write in with
  Apple Pencil or a finger, with pages that come as you need them, all of them at a glance to reorder, and pictures to
  place on them.
- **PDFs, pictures, videos and other files** open in the window: PDFs and pictures as in Preview, videos as in
  QuickTime Player, the rest in Quick Look. Double-click one in the sidebar to open it in its own app, such as Preview.
  You write and draw right on a PDF's pages, saved into the PDF, and on the Mac highlight its text; on iPhone and iPad
  you also put pictures on the pages and add and reorder pages, and pictures get Markup.
- **Search** for the names of notes, files and folders, headings, words in notes and PDFs, and the text in pictures,
  scans and handwriting, in the background as you type. ⌘K finds the same and runs commands.
- **Spotlight** finds your notes by their names and words too, on the Mac, iPhone and iPad, and opens them in
  Notebook. It gets what search has already read, in the background, and after a launch only what changed.
- **Quick Look** shows a note as Notebook does, not its Markdown, in the typeface and size you chose: press Space on it
  in the Finder, or look at it in the Finder's column view or Get Info. If another app's preview comes up, turn it off
  in System Settings › General › Login Items & Extensions › Quick Look. On iPhone and iPad, tap a note in the Files app,
  or one attached in another app that shows files with Quick Look. On the Mac a note in a folder you opened in Notebook
  shows its pictures and drawings too; elsewhere, and on iPhone and iPad, they show by their names, as Quick Look lets
  Notebook read only the note itself.
- **Thumbnails** of notes in the Finder's icon and gallery views, in Open panels and in the Files app on iPhone and
  iPad: the top of the note as Notebook shows it, on a white page. Only the note is read for them, never what is next to
  it, so browsing a folder never makes the Mac ask; pictures show by their names. The Mac picks up a new thumbnail
  extension when you next log in.
- **Saves as you type,** and never overwrites a change made somewhere else (see below).
- **Version history.** Earlier versions of every note, kept as you write and for a year, with what changed since each
  one marked: File › Revert To on the Mac, Version History in the ⋯ menu on iPhone and iPad. Restore is one change
  Undo takes back. The versions of notes in iCloud reach your other devices through Notebook's own iCloud folder.
- **Export** a note as a PDF or a PNG image, or print it (on iPhone and iPad: as a PDF to share, or print).
- **Notes in windows of their own.** Double-click a note in the sidebar, or open any Markdown file from the Finder or
  with ⌘O, and it gets a plain window of its own; more of them join it as tabs. A note from a folder you opened in
  Notebook links to every note there, as in the main window.

## How notes are stored

Everything is plain Markdown, or AsciiDoc in a `.adoc` note, kept character for character as it is written, so other
apps and Asciidoctor keep reading your notes. Notebook adds no files of its own besides the
`.assets` folders for pictures and files you add to notes, and in them, next to each drawing's picture, a `.drawing`
file with its strokes. A folder's symbol and colour are kept on the folder, as the Finder keeps them, not in a file.
What isn't part of a note or a folder, such as the folders you hide, the reminders of notes you set and your Home and
Work, is kept in the app's settings and iCloud's key-value store, not in your folders. So are the files you keep on
their own on iPhone and iPad, each with the bookmark that lets Notebook open it again. A to-do's date and place are part of the
to-do, so they are in the note. The to-dos you add in To-dos without a note are a plain Markdown checklist,
`To-dos.md`, in Notebook's own iCloud folder, in `To-dos` next to its `History` (on a Mac,
`~/Library/Mobile Documents/iCloud~com~lukaskbl~Notebook/To-dos/To-dos.md`), so they reach your other devices without
a Notebook folder in iCloud Drive; without iCloud, and in builds from source, it is in the app's Application Support
folder. It never shows among your notes, and Spotlight leaves it out. A to-do added while To-dos shows one folder goes
into `To-dos.md` in that folder instead, an ordinary note like the others there. What search knows, the text of your notes and
PDFs and the words read in pictures, is kept in the app's caches on each device, from where it can always be read again.
The list of the notes Spotlight has is kept in the app's own folder on each device.

A handwritten note is a PDF, and what Notebook adds to a PDF stays in it. The paper's lines are drawn into the page
itself. The strokes on a page are one stamp annotation whose look is made of lines, with the PencilKit strokes in the
entry Apple's Markup keeps its own in (`/AAPL:AKExtras`), next to the copy of the annotation that Apple's apps check
before they take it for ink, and `/NotebookInk` marks it as Notebook's. Notebook before 1.4 kept the strokes in an
entry of its own (`/NotebookDrawing`), which Notebook still reads and writes the new way with the next save. Where
Preview dropped that entry, Notebook reads the strokes back from the stamp's look: a stamp with no author whose look
is only round lines and dots, their points 1 pt apart, as Notebook draws it. Preview's
handwriting on iPhone and iPad, a square annotation with the same entry, stays as Preview wrote it on the pages you
don't write on, and becomes part of Notebook's stamp on those you do. Each picture is a stamp of its own whose look
is the picture, kept as a JPEG, with where it is and how far it is turned in `/NotebookPicture`. A hidden annotation on
a page Notebook made says which paper it is (`/NotebookPaper`). A page moved in All Pages is the same page of the PDF in
its new place, and a duplicate is a copy of it with everything on it. Every save writes the PDF anew with only what its pages
use, so a PDF you write in for months stays the size of what is on it; one with an outline, a form or Markup's own
drawings is written as PDFKit writes it, which keeps those.

Earlier versions of notes are plain Markdown copies, kept outside your folders. Those of notes in iCloud (iCloud Drive,
Desktop and Documents in iCloud, other apps' iCloud folders) are in Notebook's own iCloud folder, in `History`, next to
its `Documents`, so iCloud Drive doesn't show a Notebook folder; on a Mac it is
`~/Library/Mobile Documents/iCloud~com~lukaskbl~Notebook/History`. They go by the note's place in iCloud, which is the
same on every device, one file per version named after when and on what it was taken:
`com~apple~CloudDocs/Travel/Kyoto trip.md/2026-10-24 at 19.05.00 +0200 (iPhone 3f9a2c).md`, where the letters tell your
devices apart. The versions of notes anywhere else, and of every note in builds from source, which have no iCloud, are
kept the same way in the app's Application Support folder, on that device only. Each device thins the versions it took;
another device's go a year after the newest that device took of the note, so a clock set wrong on one can't take away
the others'. Those of a note you delete in Notebook go to the History's own Trash, come back with Undo, or when you put
the note back in the Finder and open it, and go a year later. Those of a note deleted outside Notebook go there too,
from a device that had the note, once it is still gone a day later, and not while another device took one in the last
month: iCloud may not have brought that note yet. A note Notebook makes under a name another had starts without its
versions. Settings › your name › iCloud › Storage on iPhone and
iPad, or System Settings › your name › iCloud › Manage on the Mac, shows how much Notebook keeps in iCloud, and can
delete it.

| What | In the file | In Notebook |
| --- | --- | --- |
| Title | The file name, `Weekend.md` | A large title above the text; editing it renames the file |
| Picture | `![](.assets/Weekend%202026-10-14%20at%2015.32.10.png)` | The picture, fitted to the width |
| Drawing | `![Drawing](.assets/Weekend%20drawing%202026-10-16%20at%2010.20.15.png)`, with `Weekend drawing 2026-10-16 at 10.20.15.drawing` next to the picture | The drawing, as wide as the text, to draw in again |
| Link to a note or file | `[[Recipes]]`, `[[Recipes\|text]]`, `[[Offer.pdf]]` | A link you click; dashed when the target doesn't exist yet |
| Embed | `![[Recipes]]`, `![[Offer.pdf]]`, `![[Kyoto.jpg]]` | An excerpt of the note, a card for the file, the picture |
| Web link | `[text](https://…)` | The text, with a pencil to edit the address |
| Checklist | `- [ ]`, `- [x]` | A round checkbox, filled when done; done items turn grey |
| In progress, cancelled | `- [/]`, `- [-]` | A half-filled circle; a grey one with a cross, the to-do struck through |
| Obsidian's other marks | `- [!]`, `- [?]`, `- [*]`, `- [>]` and others | Their sign in the circle; still to do |
| To-do's date | `- [ ] Call Dr. Weber ⏰ 2026-10-24 14:00`, `📅 2026-11-01` for a day; also `(@2026-10-24 14:00)`, `@{2026-10-24}`, `[due:: 2026-10-24]` | A pill: "Tomorrow 2:00 PM", red once it has passed |
| To-do's place | `📍 [Pharmacy](https://maps.apple.com/?ll=52.53,13.4&q=Pharmacy)`, `📍 Leaving [Home](…)` | A pill with the place's name |
| A to-do's notes | Lines indented under it | Shown under the to-do in To-dos, sub-to-dos with circles to tick, and in its notification |
| Tasks' other fields | `⏫`, `🔁 every week`, `⏳ 2026-10-26`, `[priority:: high]` | Grey pills: "High", "every week", "Scheduled Monday" |
| A repeating to-do, ticked | `- [ ] Water the plants 🔁 every week 📅 2026-11-02` above `- [x] Water the plants 🔁 every week 📅 2026-10-26 ✅ 2026-10-26` | The next one, open, and the one done, ticked |
| Highlight | `==text==` | A yellow highlight |
| Callout | `> [!tip] Title` | A coloured box with a symbol |
| Maths | `$x^2$`, `$$ … $$` | A typeset formula |
| Diagram | ```` ```mermaid ```` | The diagram |
| Front matter | `---` YAML `---` at the start | A small pill; click to see the YAML |
| A folder's look | `{"sym":"airplane"}` or `{"emoji":"🍕"}` in the folder's `com.apple.icon.folder#S` attribute, and a colour tag such as Blue | The symbol or emoji in the sidebar, in the tag's colour |

`[[Name]]` finds the note by its name, ignoring case and accents: one in the same folder first, then the one with the
shortest path. `[[Folder/Name]]` says exactly which. When you rename or move a note, a file or a folder in Notebook,
the links that would find something else afterwards, in other notes and in the ones moved, are rewritten to find what
they found, with no more of the path than it takes; the rest stay as you wrote them, and Undo puts them back. A file
renamed or moved in the Finder or another app isn't followed: a link that no longer finds it shows as a link to a note
that doesn't exist yet. Remote pictures (`![](https://…)`) are not downloaded; Notebook shows their address instead.

## When a note changes somewhere else

Notes are often open on more than one Mac, or in more than one app. Notebook watches the open note and the folders in the
sidebar. If a note changes elsewhere while you haven't typed, it reloads quietly, and your caret and scroll position
stay where they were. If both sides changed, Notebook merges the two line by line, before every save as well, so it never
writes over a change it hasn't seen. Only when both changed the same lines does it ask: keep this version, use the
other one, or keep both as two files. Conflicts that iCloud Drive reports are handled the same way. If you have left
the note by then, or quit, there is no one to ask, so Notebook keeps both: what you typed goes into a copy next to the
note, named after your Mac or device, such as "Groceries (Anna's iPhone)". Before two texts are merged, and before you
choose, both are kept as versions of the note, so the one you didn't keep can be brought back from its versions, even
after Notebook was closed.

Notes are saved in the background, so a slow disk or iCloud holding a note never makes the window wait. What you typed
in a note you have just left is still written, and Notebook doesn't quit before it is. A note open in the main window
and in a window of its own is one note: what you type in either shows in the other.

When a note can't be saved (the disk is full or read-only, or Notebook may no longer write in its folder), Notebook
tries again a second and then three seconds later. A note you have left that still can't be saved keeps what you
typed as a note of its own in Notebook's folder Unsaved Notes, named after it, and Notebook says so: on the Mac that
folder is in the app's Application Support folder (Show in Finder in the alert), on iPhone and iPad it is
On My iPhone › Notebook › Unsaved Notes in the Files app. The note itself stays as it was last saved. If the copy
can't be written either, Notebook asks you to copy what you typed or try again, and doesn't quit before you answer. If
it quits first, it tells you about a copy it kept the next time it opens. On iPhone and iPad, where iOS may close
Notebook once you have switched to another app, a note open as you switch keeps its copy there at once, and Notebook
tells you about it the next time you open it; if the note can be saved after all, the copy goes again.

Notes in iCloud Drive that aren't downloaded yet are fetched so that search finds them; other files that live only in
iCloud show a cloud in the sidebar and download when you open them. A note that isn't on your Mac, iPhone or iPad yet
opens at once with its title, and its text follows when iCloud has brought it down, with "Downloading from iCloud…" if
that takes a moment. Until then nothing can be typed into it, so nothing is saved over the note in iCloud.

## Getting started

### Requirements

- A Mac with Apple silicon and macOS 27 or later
- An iPhone or iPad with iOS or iPadOS 27 or later, or the Simulator
- Xcode 27 or later, to build it

### Build and run

```bash
git clone https://github.com/lukaskaibel/notebook.git
```

```bash
open notebook/Notebook.xcodeproj
```

Choose the **Notebook** scheme, then **My Mac** or an iPhone or iPad simulator as the destination, and press ⌘R. A local
build needs no Apple developer account: without a team, Xcode signs it to run on your Mac and in the Simulator. To run
it on your own iPhone or iPad, or to sign with your own team, create `Config/Local.xcconfig` with `DEVELOPMENT_TEAM =
<your team ID>`; it isn't checked in. With a team of your own, give the app an identifier of yours there too,
`NOTEBOOK_BUNDLE_IDENTIFIER = com.example.Notebook`; the extensions take it with `.Widgets` and `.Share` after it. A
local build keeps hidden folders and reminders on the device; only the App Store build, signed with a team, has the
iCloud entitlement that takes them to your other devices, and the one for Time Sensitive notifications. The share
extension and the Today and Note widgets reach the app through an App Group, which only the App Store build and the
Simulator have; in other builds the share sheet says it can't keep anything and those widgets stay empty.

### Adding your notes

On first launch, Notebook asks for a folder: **Open iCloud Drive**, or **Choose another folder…**. Open more later with
**Open Folder** at the end of the sidebar, by dropping a folder on the sidebar or on Notebook in the Dock, or with
File › Open… (⌘O), File › Open Folder… and Settings › General. Notebook works on the files in place; nothing is
copied or imported. A folder you open shows in the sidebar straight away, and its files a moment later, however many
there are.

On iPhone and iPad, **Choose a Folder** opens the Files app's picker: pick iCloud Drive itself to have everything you
write on the Mac, or any folder in it or on the device. **Keep Notes on This iPhone** (or iPad) uses Notebook's own
folder, which the Files app shows under On My iPhone › Notebook and Notebook calls On My iPhone. Open more
with **Open Folder** in the ⋯ menu or in Settings. Folders of other apps in the picker work when the app gives other
apps its folders; some, such as Nextcloud, give only single files, and Notebook says so instead of adding a folder
that would stay empty. A folder like this added with an earlier version is pointed out, with a button that takes it out
of the sidebar. A folder Notebook can't read says so, with **Choose Again…**, which opens the picker at it: tap Open
there to let Notebook read it again. The notes of such an app open one by one with **Open File** in the ⋯ menu, or **Open a File** on the
first screen: they stay under Files below the folders, and Remove from Notebook in a file's menu, or a swipe on the
iPhone, takes one off the list and leaves the file where it is.

To look around without your own notes, choose **Try Sample Notes…** on the first screen. It writes made-up notes, a
drawing, pictures and PDFs to a new folder Sample Notes, in the folder you pick on the Mac and in Notebook's own folder
on iPhone and iPad, and opens it in Notebook. Remove it in Settings when you're done; the files stay where they are.

For development, a Debug build run with the arguments `-NotebookLibrary /tmp/NotebookSample -NotebookDemo YES`
(Product › Scheme › Edit Scheme › Arguments) writes the same notes to that folder and shows only them, for that run,
with a hidden folder and a reminder. In the Simulator, use `-NotebookLibrary ~/Documents/Sample`, which is in the app's
own folder there.

### Moving from Apple Notes

Notes exports Markdown itself, and Notebook brings that in:

1. **Export from Notes.** On the Mac, open a folder in Notes, select its notes (⌘A) and choose File › Export as ›
   Markdown; Notes asks where, and makes a folder there, named Archive unless you name it. Notes has no command that
   exports everything at once, so do it folder by folder; to keep your folders, save each export into a folder of the
   same name, for example `From Notes/Work`, `From Notes/Recipes`. On iPhone and iPad, open a note, tap Share › Export as
   Markdown and save it to Files; that is one note at a time.
2. **Import into Notebook.** Choose **File › Import from Apple Notes…** (on iPhone and iPad, **Import from Apple Notes**
   in the ⋯ menu) and pick the folder Notes made, or the folder you saved the exports into. On the Mac the panel says
   where the notes will go: the folder selected in the sidebar, else the one of the note you have open, else the default
   folder. On the iPhone they go into the folder whose ⋯ menu you used, or from the first screen into the default
   folder; on the iPad, into the folder of the note you have open, else the default folder.

Each folder you pick becomes a folder, with the folders in it; the folder Notes makes for a single note becomes just the
note. Notes puts the pictures and files of all the notes it exports in one Attachments folder; the import puts each
note's own into the `.assets` folder next to it, as Notebook does with yours, so they move with the note, and gives
those Notes wrote without an extension one. Links between the notes you exported keep finding them: `[[links]]` to
notes in the same folder, relative Markdown links to the others. The title Notes repeats as each note's first line goes,
since the file's name is the title, and a file no note links to comes along as a file next to the notes rather than
being left behind. Notes' export is only read, nothing already in your folders is written over, and what couldn't come
over, such as a picture that couldn't be read, is listed when the import is done. Undo (⌘Z) takes everything the
import added back to the Trash.

What comes over is what Notes' export has: headings, bold and italic, lists, checklists, links and attachments, but no
colours or fonts, and #tags as plain text. Each note keeps the dates of the file Notes wrote, which may be when you
exported it rather than when you wrote it.

## Using it

| Shortcut | Action |
| --- | --- |
| ⌘N | New note in the current folder, or with none, in the default folder |
| ⇧⌘N | New folder in the current folder, named in place |
| ⌘D | Duplicate the note |
| ⇧⌘C | Copy the file itself, to paste in the Finder, Mail or a note: the open one, or in the sidebar the one selected (⌘C there too) |
| ⌘V in the sidebar | Paste in the selected folder, or the selected file's: copied files as copies, copied text as a new note named by its `# Heading` |
| ⌘Z, ⇧⌘Z | Undo and redo: typing, and changes to files (the Trash, a rename, a move, a new note or folder), newest first |
| ⌘F, ⇧⌘F | Find in the note, find and replace; ⌘G and ⇧⌘G for the next and previous |
| ⌥⌘F | Search every note in ⌘K, as Search at the top of the sidebar does, and as Notes searches its list |
| ⌘K | Search and run commands; `>` for commands only |
| ⇧⌘R | To-dos |
| ⌘[ and ⌘], or swipe between pages | Back and forward; the swipe follows System Settings, as in Safari |
| ⌘O | Open a Markdown file in a window of its own, or a folder in the sidebar |
| ⌃⌘S | Show or hide the sidebar |
| ⌃⌘I | Show or hide the outline, or beside To-dos the month |
| ⇧⌘. | Show or hide hidden folders |
| ⌘+, ⌘− and ⌘0 | Bigger, smaller and actual text size |
| ⌥⌘E | Export as PDF |
| ⌘P | Print |
| ⌘, | Settings |

While writing:

| Shortcut | Action |
| --- | --- |
| ⌘B, ⌘I | Bold, italic; inside bold text it comes off (again: back on), at its end you step out of it |
| ⇧⌘X | Strikethrough |
| ⌃⌘H | Highlight; in a PDF, the text selected |
| ⌘E | Inline code |
| ⌘L | Link: wraps the selection, or starts a `[[link]]` |
| ⇧⌘T, ⇧⌘H, ⇧⌘J, ⇧⌘B | Title, heading, subheading, body |
| ⇧⌘L | Checklist |
| ⇧⌘U | Mark as checked |
| ⇧⌘7, ⇧⌘9 | Bulleted list, numbered list |
| ⇧⌘A | Attach a file: pictures, PDFs and other files go in at the caret; notes and files from your folders as links |
| ⌘' | Block quote |
| ⌥⌘T | Table: two columns, a header and a row, the caret in the first cell |
| ⌥⌘↑, ⌥⌘↓ in a table | Add a row above or below the one you're in |
| ⌥⌘←, ⌥⌘→ in a table | Add a column left or right of the one you're in |
| ⌥⌘⌫, ⌃⌘⌫ in a table | Delete the row or the column you're in |
| Tab, ⇧Tab | Nest or un-nest a list item (in code: indent) |
| ⌥⌘] and ⌥⌘[ | Increase and decrease indent |
| `*`, `_`, `` ` ``, `~` or `=` with text selected | Wrap the selection in that mark |
| Return at the end of bold text | The next line, without the bold; in the middle of it, the bold goes on |
| Delete behind `**bold**` | A star from each end: italics, then plain text; `*` there brings them back (on the touch keyboard, where the stars don't show: the last letter) |
| `*` at either end of `*italics*` | One at the other end too: bold |
| `-` at the start of a line | A bullet; `-[]` a checkbox, `---` a rule, `->` an arrow |
| `##` and then text, or `##` in front of a line | The space a heading needs goes in for you |
| `**` (also `~~`, `==`) | The closing pair comes along, the caret between; a space next makes them plain stars |
| Return on a heading | At its start: a line above it; on one without text: back to body text |
| Return in a table | A new empty row under the caret's, the caret in its first cell; in an empty last row: out of the table |
| Return after `\| Day \| Area \|` | A table: the `\| --- \|` row under it and an empty row |
| Tab, ⇧Tab in a table | The next or previous cell, its text selected; Tab in the last cell: a new row |
| ←, →, ↑, ↓ in a table | Through a cell's letters, then on to the next cell, the row above or below; out of the table past its first and last cell |
| ⌘←, ⌘→ in a table | The start or end of the cell |
| Delete at the start of a cell | Nothing: a cell's edges stay where they are |
| Delete in an empty row | Marks the row, with a Delete Row button; Delete again deletes it. In a row with something in it: an empty column; in an empty table: the table |
| `[[` | Suggestions for a link; ↑↓ and Return or Tab to pick |
| Space on a selected picture | Quick Look |
| Drag a picture or file in a note | Move it to another line, where the caret shows; ⌥ drops a copy. Into another note, the sidebar, the Finder or another app: a copy |
| Double-click a drawing | Draw in it |
| Esc, or start typing | Stop drawing; typing goes on below the drawing |
| Shift while drawing | A straight line, level or upright when it nearly is (in a PDF too) |
| ↑ on the first line, ← or Delete at the very start | Into the title, at its end |
| Return, Tab, ↓, or → at the end of the title | Into the text |

Editing a to-do in To-dos:

| Shortcut | Action |
| --- | --- |
| Click its words | Edit it, the caret where you clicked |
| Shift-Return on its words | A line under them: a sub-to-do, or a point where points are |
| Return in a line under it | The next line of the same kind; on an empty line, done |
| Tab, ⇧Tab | Move the line in or out |
| `[ ] ` or `- ` at the start of a line | A sub-to-do or a point |
| Delete at the start of a line | A sub-to-do or point becomes words; words join the line above |
| ↑ and ↓ at either end of a line | The line above or below |
| Return on its words, Escape, a click outside it | Done; after Return or Escape the to-do stays selected |
| Return on the words of a to-do just added | The next one under it |
| Typing in its date, time or location dropdown | What it could mean, the first lit; ↑ and ↓ light another, Return takes it, Escape closes |

A to-do selected in To-dos on the Mac, by a click beside its words:

| Shortcut | Action |
| --- | --- |
| Delete | Delete it from its note, with the lines under it, and select the next |
| ↑ and ↓ | Select the to-do above or below |
| Return | Edit it |
| Escape | Select none |

In the sidebar: a double-click opens a note in a window of its own and any other file in its own app, as in the Finder;
Return renames, ⌘⌫ moves to the Trash and opens the next file, Space opens a file in Quick Look, and Tab goes into the
note. Right-click a file or folder for everything else, including Open in New Window, New Folder, Copy Link, which
copies a `[[link]]` to it, Remind Me…, Customize Folder… and Hide Folder. In a note, right-click a to-do for Remind Me…,
or click the bell that comes up after it as you point at it; in To-dos, right-click a row to move it to another day,
mark it in progress or cancelled, open its note or move one in no note into a note, or delete it. As you point at a
section's name, a folder with a plus comes up next to it for a new folder at its top, and, when the folder has hidden
folders, an eye that shows them.

On an iPad with a keyboard, ⌘N, ⌥⌘N for a handwritten note, ⇧⌘N, ⌘O for Open File, ⌘Z and ⇧⌘Z, ⌘K, ⇧⌘R, ⌘[ and ⌘], ⌃⌘S, ⌃⌘I, ⇧⌘., ⌘+, ⌘− and ⌘0, ⌘P and the
shortcuts for writing work as on the Mac. While you type in a note, ⌘F finds in it and ⌥⌘F is the system's Find and
Replace; otherwise ⌥⌘F searches. On iPhone and iPad:

| Gesture | Action |
| --- | --- |
| Swipe from the left edge | Back to the folder or the note you came from (iPhone) |
| Swipe a file to the left or right | Move or delete it, add it to your favourites, or hide a folder; one under Files, take it off the list |
| Touch and hold a file or folder | Set a reminder, rename, move, duplicate, copy a link, customize or hide a folder, share and more |
| Tap or touch and hold a section's name | New note or folder at its top, add to favourites, share, show hidden folders, remove from Notebook |
| Pull a list down | Read the folder again |
| Tap a checkbox, a link or a picture | Tick it, follow it, or look at it in Quick Look |
| Tap a to-do's pill | Its date or its place, to type or tap, as in To-dos |
| Tap the bell above the keyboard in a to-do | Remind Me: its date, time and place |
| Tap a to-do's words in To-dos | Edit it, with a Notes line under it; the bar above the keyboard opens its day, time and place to type or tap, adds a sub-to-do and moves a line in or out |
| Touch and hold a row in To-dos, or drag it | Today, Tomorrow, This Weekend, Next Week, Remind Me…, Move to Note… for one in no note, Delete, or another group |
| New To-do at the bottom of To-dos, or at the end of a group | A to-do in no note, for today or for that group's day; Return starts the next |
| Swipe a to-do in To-dos to the left | Delete; all the way across deletes it at once |
| Shake the iPhone in To-dos | Undo or Redo what you last did to a to-do |
| Tap a drawing | Draw in it |
| Write with Apple Pencil in a note (iPad) | Start a drawing there, or go on in the drawing you touched |
| Tap the pen above a PDF | Write and draw on its pages; what you write is saved into the PDF as you go |
| While writing on a PDF: pull past the last page and let go | A new page, of the paper and size of the page before it |
| While writing on a PDF: Add, Page | Pictures and new pages; the page in view's paper, or Delete Page (on the iPhone both are in Add) |
| While writing on a PDF: All Pages (on the iPhone in Add) | Every page small: drag one to move it, touch and hold it to duplicate or delete it, tap it to go to it |
| While writing on a PDF: the lasso on a picture | Pick it up: drag it, resize or turn it by its corners, duplicate or delete it |
| Tap the name of a PDF or other file at the top | Rename it |
| While drawing: one finger, two fingers | Draw, scroll (where only Apple Pencil draws, a finger scrolls) |
| While drawing on the iPhone: Undo at the top, or touch and hold it | Take back the last stroke, or Redo |
| Touch and hold a picture or file in a note, then drag | Move it to another place in the note, or into another app |
| Touch and hold a picture or file, then let go | Select it: Quick Look, copy, cut, share or delete |
| Tap the heading level in the margin | Title, heading, subheading or body, each as it looks (iPad) |
| Touch and hold the bar above the keyboard | Choose its tools and their order |
| Drag down over a note | Put the keyboard away |

## Not there yet

Planned, and not built yet:

- **Reminders when a calendar event starts,** and on the iPhone a Live Activity that keeps the note on the Lock Screen.
  A reminder set on another device reaches an iPhone or iPad the next time Notebook runs there or gets time in the
  background. Reminders of notes don't repeat, and a Mac doesn't remind you at places.
- **The month beside To-dos** is on the Mac only, and has only the dates your notes carry: the events of the Calendar
  app aren't in it, and a day is a list rather than a timeline, so nothing sits at an hour of the day.
- **Right-to-left notes:** Hebrew and Arabic paragraphs still run from the left, with their list marks and checkboxes
  there too. The outline already lines them up on the right, and in tables the caret sits on their letters (#410).
- Footnotes are styled but don't jump to their text.
- **AsciiDoc:** PlantUML and other diagrams show as their source (only Mermaid is drawn, as in Markdown), `{name}`
  attribute references show as written, conditionals (`ifdef::`) aren't evaluated, and an included file shows as a
  card rather than in place. New notes are AsciiDoc only in a folder of mostly AsciiDoc files.
- **Versions of a note renamed or moved outside Notebook,** in the Finder or another app, don't follow it: they go to
  the History's Trash, and come back only if it gets its old name again (#148).
- On iPhone and iPad there is no Settings › App Icon (iOS only switches between icons built into the app), no PNG
  export, no window of its own for a single file and no Paste into a folder in the list (#298). Before iOS 27.2,
  Quick Look there may show a note's Markdown instead.
- **Single files kept under Files on iPhone and iPad** are left out of To-dos and Spotlight, which take the notes in
  your folders. Renaming one in its title, or adding a picture to a note among them, asks for its folder, which apps
  such as Nextcloud don't give.
- **Pictures in Quick Look on iPhone and iPad,** and on the Mac for notes outside the folders you opened: Quick Look
  lets Notebook read only the note itself, so a note's pictures and drawings show by their names there (#318).
- **Sketches** as files of their own, next to your notes rather than in one.
- **Handwritten notes on the Mac:** you write on their pages there as on any PDF, but new handwritten notes, new pages,
  pictures on pages and All Pages are on iPhone and iPad only. Text boxes and shapes aren't offered: the PDF couldn't
  keep them as other apps show them.
- Translations: the app is in English only.

Which version brings what is in the [milestones](https://github.com/lukaskaibel/notebook/milestones), about a week
apart. The full plan, with what is deliberately left out (tags, backlinks, a database, sync of its own), is in
[PLAN.md](PLAN.md), in German.

## For contributors

```
Notebook/                    The app target (Mac, iPhone and iPad): the entry point, the icon and the App Shortcuts
NotebookWidgets/             The widgets' extension: New Note (widget and control), Today and Note
NotebookShare/               The share extension: the sheet, and what it leaves for the app to write
NotebookQuickLook/           The Quick Look extension: a note as Notebook shows it (UI/NotePreview.swift), read only
NotebookThumbnail/           The thumbnail extension: the top of a note for the Finder's icons (UI/NoteThumbnail.swift)
NotebookUITests/             UI tests on iPhone and iPad simulators, for what only a real keyboard or touch reaches
Packages/NotebookKit/        Everything else, as one framework in the app's Frameworks folder, which the Quick Look
                             and thumbnail extensions use too (Package.swift)
  Sources/NotebookCapture/   What the extensions share with the app: the New Note intent, the notes shared to it, and
                             what the widgets show, kept by the app in the App Group
  Sources/NotebookKit/
    Editor/                  The live-preview editor on TextKit 1: styling, hidden marks, objects, typing, export;
                             the Mac's text view, and iPhone's and iPad's in the "+UIKit" files
    Markdown/                Notebook's Markdown and AsciiDoc readers, which keep every character's position in the file
    Render/                  Tables, maths, diagrams and code highlighting
    Drawing/                 Drawings: the strokes file and its picture, and drawing them in notes
    Files/                   Locations, the file tree read in the background, file operations, saving, watching, the
                             three-way merge, the hidden folders and reminders kept in iCloud's key-value store,
                             folders' symbols and colours kept where the Finder keeps them, version history
                             (NoteHistory, VersionChanges), the sample notes, Import from Apple Notes, and handwritten
                             notes: their paper, the pictures put on PDF pages and how a PDF drawn on is written
    Index/                   Search: the index of every file and how it is kept between launches, the corpus a
                             search goes through on every core, the text read in pictures, scans and drawings, and
                             how [[links]] resolve and follow files renamed or moved; the to-dos of every note, and
                             what Spotlight gets of each note
    Platform/                The few names and calls that differ between AppKit and UIKit
    UI/                      The Mac's window, sidebar, inspector, search field, Settings and file windows; PDFs,
                             pictures, videos and Quick Look; what both share, such as the outline and search results
    UI/iOS/                  The iPhone's and iPad's screens: folders, the sidebar, the note, search and Settings
    Debug/                   The debug remotes (Debug builds only)
  Tests/                     Parser, editor, merge, smoothness, search index, Spotlight, link, drawing, handwritten
                             note, reminder, to-do, folder look, version history, app icon and Apple Notes import tests
Config/                      Build settings, Info.plist and entitlements, and the build step that puts NotebookKit's
                             resources into its framework once (notebookkit-resources.sh)
Design/                      The icon, the README pictures, the social preview, the App Store screenshots, header
                             and search-result pictures, and what is set in App Store Connect (app-store.md)
Website/                     The website, published to GitHub Pages by .github/workflows/website.yml
Tools/                       The app icon, the README pictures, and the App Store's screenshots, pictures and videos
fastlane/                    Building for the App Store, TestFlight, and the App Store listing's texts
PLAN.md                      The plan: decisions, file format, architecture and milestones (in German)
```

The editor is the heart of the app. The text view holds the file's Markdown exactly, character for character, and
everything you see is styling on top: marks are hidden as zero-width glyphs and objects are drawn in place of a
character, so undo, dictation and spell checking behave as everywhere else on the Mac. An AsciiDoc note is read by
`Markdown/AsciiDocParser.swift` into the same lines and blocks as a Markdown one, so the same styling draws both; the
typing rules (`Editor/MarkdownEditing.swift`) take the note's syntax with them. Start reading at
`Editor/EditorController.swift` and `Editor/NotebookLayoutManager.swift`. On iPhone and iPad the same storage, layout
manager and styling sit under UIKit's text view; only what talks to the text view differs (`Editor/*+AppKit.swift`
and `Editor/*+UIKit.swift`), plus an undo history of the editor's own, since UIKit's goes wrong when the editor
changes the text itself. Changes to files are kept for Undo in the window's undo manager (`UI/Workspace+Undo.swift`):
on the Mac next to the text's own, in the order they were made; on iPhone and iPad the editor's history weighs them
against its own by when each was made.

Run the tests (they use off-screen windows, temporary folders and settings of their own, and touch none of your files,
so several runs can go at once):

```bash
cd Packages/NotebookKit && swift test
```

The UI tests start the app on fresh sample notes in the simulator's own folders. Each is for an iPad or an iPhone and
is skipped on the other, so run them on a simulator of each of your own, here ones called Notebook iPad and Notebook
iPhone:

```bash
xcodebuild test -project Notebook.xcodeproj -scheme NotebookUITests -destination "platform=iOS Simulator,name=Notebook iPad"
xcodebuild test -project Notebook.xcodeproj -scheme NotebookUITests -destination "platform=iOS Simulator,name=Notebook iPhone"
```

The pictures in this README are made by a script. It builds the app, runs it in the background on the sample notes,
takes the scenes in light and dark, and lays them out together with `Design/social-preview.png`; the website uses the
window and the iPhone's screen from them too. The iPhone and iPad pictures come from two simulators of its own, without
the Simulator app's window. It doesn't take over your Mac (only the search suggestions show on screen for a moment) and
leaves your own Notebook's settings alone. Run it again when a change shows in one of them (`devices` takes only the
iPhone and iPad picture, which works with the screen asleep, and `mac` only the Mac's, with the iPhone and iPad
captures of the last run):

```bash
Tools/readme-images.sh
```

The app icon is drawn by `Tools/AppIcon/notebook.py`. After changing it, run the script below: it writes
`Notebook/AppIcon.icon` and renders, with Icon Composer's `ictool`, the grey passes that Settings › App Icon colours in
any leather, the icon on the New Note widget, the icon at the top of this README, the website's icons and the cover's
grain for its button (it needs Python 3 with NumPy and Pillow, and `brew install librsvg`). Then run
`Tools/readme-images.sh` for the social preview, which shows the icon too:

```bash
Tools/AppIcon/make.sh
```

Debug builds can be driven from a file: launch with `-debugCommandFile <path>` and append commands such as `open
Travel/Kyoto trip.md`, `type Hello`, `key return` or `snapshot <file>` to it, one per line. The commands are listed in
`Debug/DebugRemote.swift`, and for iPhone and iPad in `Debug/DebugRemote+UIKit.swift`; those for reminders, such as
`remind 2 Personal/Questions for Dr. Weber.md` (in two minutes) and `notifications`, are in
`Debug/DebugReminders.swift`, those for to-dos, such as `todos`, `ticktodo dry cleaning`, `firetodo dry cleaning` and
`edittodo end market` (edits it in To-dos; `todoediting` says what is typed, `todopick date` and `todopicktype fri`
open its date's dropdown and type in it), in `Debug/DebugTodos.swift`, and those
for folders' looks, such as `customize Travel`, `iconpick 🍕` and `setfoldericon Travel symbol=airplane color=blue`, in
`Debug/DebugFolderIcons.swift`. In the Simulator the file is in the app's own folder (`-debugCommandFile
~/Documents/cmd`), where `xcrun simctl get_app_container` finds it, and `xcrun simctl io <device> screenshot` takes the
pictures. `-NotebookSlowFolders 2` makes every folder take two seconds to read, as a slow iCloud might, to see that
nothing waits for it, `-NotebookSlowFiles 2` does the same for every note, PDF, picture and video you open, and
`-NotebookSlowWrites 2` for every change to files: a new note or folder, a rename, a move, a copy, the Trash. On the
Mac, `mainthread` logs how many folders were read and files changed on the main thread, which should be none, and
`fakekey` makes the test window say it is key, as the window you click in is, while the app stays in the background.
`timeopen <note>` logs how long opening a note keeps the window busy (on iPhone and iPad too), `search <text>` how
long search takes, and `index` when after launch the kept index was read, search had every file and the files were
checked, and how many notes that read. macOS shows notifications only from an app in a lasting place, not from one in
`/tmp`.

Builds for TestFlight are made and uploaded with [fastlane](https://fastlane.tools), signed in with an App Store
Connect API key, so Xcode needs no account. Copy `fastlane/.env.secret.example` to `fastlane/.env.secret` (it stays out
of git) and fill in the key and your team, run `bundle install` once, and then upload the iPhone and iPad app, the Mac
app or both:

```bash
bundle exec fastlane ios beta
```

The App Store listing is kept here too: its texts in `fastlane/metadata`, the age rating in `fastlane/rating.json` and
the screenshots in `Design/screenshots/app-store`, taken on the sample notes by `bundle exec fastlane screenshots`.
`bundle exec fastlane metadata` uploads them, `submit` sends the newest builds TestFlight has for review (or the one
`build:2026.1029.1432` names, when newer ones already hold work for the next version), and `release` builds, uploads
and submits in one go. The header and search-result videos of iOS 27 and the app previews are made by
`Tools/app-store-media.sh`, `Tools/app-store-previews.sh` and `Tools/mac-app-store-preview.sh`, and
`bundle exec fastlane store_media` checks them against App Store Connect's specs and uploads them.
[Design/app-store.md](Design/app-store.md) lists what is set once in App Store Connect, and why the answers are what
they are.

Every change to the app on `main` also goes to TestFlight by itself, for the iPhone and iPad and for the Mac:
[`.github/workflows/testflight.yml`](.github/workflows/testflight.yml) runs `ios beta` and `mac beta` on GitHub side by
side, signed with certificates made for it (the workflow lists the secrets it needs). There the Mac app is signed for
the App Store from the start, so the Macs GitHub runs it on don't have to be registered with the team. A TestFlight
build carries the version it's on its way to and the date and time in Germany: `1.0.0 (2026.1017.1047)` is the build of
17 October 2026 at 10:47, and once `v1.0.0` is tagged, the builds after it are `1.1.0`. Its "What to Test" names the
commit.

The team's own testers get every build straight away; the external testers in the TestFlight group "Family and
friends" get it once Apple's Beta App Review has passed it. That group, its test information and the reviewer's contact
are set up on App Store Connect.

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to propose changes.

## Versions

The project follows [semantic versioning](https://semver.org). Every release is tagged (`v1.0.0`) and described in
the [changelog](CHANGELOG.md). Until 1.0, minor versions may change behaviour.

## Acknowledgements

Built with [BeautifulMermaid](https://github.com/lukilabs/beautiful-mermaid-swift), which lays diagrams out with
[elk-swift](https://github.com/lukilabs/elk-swift) (Eclipse Public License 2.0; its source is at that link), and
[SwiftMath](https://github.com/mgriebling/SwiftMath). The way notes write is inspired by Apple Notes.

Notebook is an independent project and is not affiliated with, endorsed by, or sponsored by Apple.

## License

Copyright © 2026 Lukas Kaibel

Notebook is free software: you can redistribute it and modify it under the terms of the
[GNU General Public License, version 3](LICENSE), as published by the Free Software Foundation. It comes with no
warranty of any kind; the licence has the details.

**Additional permission under GNU GPL version 3 section 7.** If you modify this program, or any covered work, by
linking or combining it with [elk-swift](https://github.com/lukilabs/elk-swift) (or a modified version of that
library), containing parts covered by the terms of the Eclipse Public License 2.0, the licensors of this program grant
you additional permission to convey the resulting work. Corresponding Source for a non-source form of such a
combination shall include the source code for the parts of elk-swift used as well as that of the covered work.

Notebook was released under the [MIT License](https://github.com/lukaskaibel/notebook/blob/e4b72a6/LICENSE) until
24 October 2026. Copies from before then, up to commit `e4b72a6`, can still be used under that licence.

Contributions come with terms of their own, so that Notebook can be published on the App Store: see
[CONTRIBUTING.md](CONTRIBUTING.md#licensing-your-contribution).
