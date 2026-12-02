import XCTest
@testable import NotebookKit

/// The month beside To-dos (Mac): the month as whole weeks, and which open to-dos and note reminders fall on which day.
/// The layout tests pin their calendar (UTC, weeks from Monday or Sunday) so they read the same on any machine; the
/// ones about to-dos use the machine's own calendar, because their dates come from Markdown as a note writes them.
final class CalendarTests: XCTestCase {
    private func calendar(firstWeekday: Int) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, in calendar: Calendar) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)))
    }

    /// A morning in the machine's own calendar, so that its day is the day a to-do or a reminder lands on.
    private func day(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try XCTUnwrap(Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: 9)))
    }

    /// A to-do as its note line would have it.
    private func item(_ line: String, in path: String = "/Notes/Errands.md") throws -> TodoList.Item {
        let url = URL(fileURLWithPath: path)
        let todo = try XCTUnwrap(Todos.open(in: "- [ ] \(line)").first, "no to-do in \(line)")
        return TodoList.Item(url: url, note: url.deletingPathExtension().lastPathComponent, modified: nil, todo: todo)
    }

    private func row(_ line: String, in path: String = "/Notes/Errands.md") throws -> TodoRow {
        .todo(try item(line, in: path))
    }

    private func reminderRow(on date: Date?, in path: String = "/Notes/Budget.md") -> TodoRow {
        .note(NoteReminderRow(reminder: Reminder(id: UUID(), note: path, date: date), url: URL(fileURLWithPath: path), name: "Budget"))
    }

    // MARK: - The month as whole weeks

    func testMonthIsPaddedToWholeWeeks() throws {
        // November 2026 starts on a Sunday; weeks start on Monday, so the first week starts on 26 October.
        let calendar = calendar(firstWeekday: 2)
        let month = CalendarMonth(month: try date(2026, 11, 15, in: calendar), now: try date(2026, 11, 28, in: calendar), calendar: calendar)
        XCTAssertEqual(month.cells.count, 42, "26 October to 6 December")
        XCTAssertEqual(month.cells.first?.date, calendar.startOfDay(for: try date(2026, 10, 26, in: calendar)))
        XCTAssertEqual(month.cells.first?.inMonth, false, "the days before the month show, dimmed")
        XCTAssertEqual(month.cells.last?.inMonth, false, "and those after it")
        XCTAssertEqual(month.cells.filter(\.inMonth).count, 30, "November has 30 days")
    }

    func testFirstWeekdayIsUsed() throws {
        // February 2026 starts on a Sunday: with weeks from Sunday it is exactly four weeks, with weeks from Monday five.
        let sunday = calendar(firstWeekday: 1), monday = calendar(firstWeekday: 2)
        XCTAssertEqual(CalendarMonth(month: try date(2026, 2, 10, in: sunday), now: try date(2026, 2, 10, in: sunday), calendar: sunday).cells.count, 28)
        XCTAssertEqual(CalendarMonth(month: try date(2026, 2, 10, in: monday), now: try date(2026, 2, 10, in: monday), calendar: monday).cells.count, 35)
    }

    func testDecemberStartingOnTheFirstWeekday() throws {
        let calendar = calendar(firstWeekday: 2)
        let month = CalendarMonth(month: try date(2025, 12, 25, in: calendar), now: try date(2025, 12, 25, in: calendar), calendar: calendar)
        XCTAssertEqual(month.cells.count, 35, "1 December 2025 is a Monday, its 31 days need five weeks")
        XCTAssertEqual(month.cells.first?.date, calendar.startOfDay(for: try date(2025, 12, 1, in: calendar)))
        XCTAssertEqual(month.cells.first?.inMonth, true)
        XCTAssertEqual(month.cells.last?.inMonth, false)
    }

    func testLeapYearFebruary() throws {
        let calendar = calendar(firstWeekday: 2)
        let month = CalendarMonth(month: try date(2024, 2, 10, in: calendar), now: try date(2024, 2, 10, in: calendar), calendar: calendar)
        XCTAssertEqual(month.cells.filter(\.inMonth).count, 29, "February 2024 has 29 days")
        let twentyNinth = calendar.startOfDay(for: try date(2024, 2, 29, in: calendar))
        XCTAssertTrue(month.cells.contains { $0.inMonth && $0.date == twentyNinth })
    }

    func testOnlyOneDayIsToday() throws {
        let calendar = calendar(firstWeekday: 2)
        let month = CalendarMonth(month: try date(2026, 11, 15, in: calendar), now: try date(2026, 11, 28, in: calendar), calendar: calendar)
        let today = month.cells.filter(\.isToday)
        XCTAssertEqual(today.count, 1)
        XCTAssertEqual(today.first?.date, calendar.startOfDay(for: try date(2026, 11, 28, in: calendar)))
    }

    func testSteppingThroughTheYear() throws {
        let calendar = calendar(firstWeekday: 2)
        let january = try date(2026, 1, 20, in: calendar)
        func step(_ month: Date, by months: Int, to year: Int, _ monthOfYear: Int) {
            let stepped = CalendarMonth(month: month, now: january, calendar: calendar).steppingMonth(by: months)
            let parts = calendar.dateComponents([.year, .month], from: stepped)
            XCTAssertEqual([parts.year ?? 0, parts.month ?? 0], [year, monthOfYear], "\(months) months from that month")
        }
        step(january, by: -1, to: 2025, 12)
        step(try date(2026, 11, 30, in: calendar), by: 2, to: 2027, 1)
        step(january, by: 12, to: 2027, 1)
    }

    // MARK: - Which day a row belongs to

    func testRowsLandOnTheirDay() throws {
        let rows = [try row("Pay rent 📅 2026-11-05"), try row("Call the plumber 📅 2026-11-05 09:30"),
                    try row("Water the plants 📅 2026-11-06"), try row("No date at all")]
        let onFifth = CalendarMonth.rows(on: try day(2026, 11, 5), from: rows)
        XCTAssertEqual(onFifth.count, 2)
        XCTAssertFalse(onFifth[0].hasTime, "one without a time stays first on its day")
        XCTAssertTrue(onFifth[1].hasTime)
        XCTAssertTrue(CalendarMonth.rows(on: try day(2026, 11, 7), from: rows).isEmpty, "a day with nothing on it")
    }

    func testMarkedDays() throws {
        let rows = [try row("Pay rent 📅 2026-11-05"), try row("Call the plumber 📅 2026-11-05 09:30"),
                    try row("Water the plants 📅 2026-11-06"), try row("No date at all")]
        let grid = CalendarMonth(month: try day(2026, 11, 15), now: try day(2026, 11, 28))
        let days = grid.cells.filter { CalendarMonth.rows(on: $0.date, from: rows).count > 0 }.map(\.date)
        XCTAssertEqual(days, [Calendar.current.startOfDay(for: try day(2026, 11, 5)),
                              Calendar.current.startOfDay(for: try day(2026, 11, 6))],
                       "two to-dos on one day mark one day, and an undated to-do marks none")
    }

    func testNoteRemindersAreRowsToo() throws {
        let rows = [reminderRow(on: try day(2026, 11, 12)), reminderRow(on: nil)]
        XCTAssertEqual(CalendarMonth.rows(on: try day(2026, 11, 12), from: rows).count, 1, "a note without a reminder is on no day")
    }

    func testOverdueStaysOnItsOwnDay() throws {
        let rows = [try row("Return the books 📅 2026-11-20")]
        XCTAssertEqual(CalendarMonth.rows(on: try day(2026, 11, 20), from: rows).count, 1, "on the day it asked for")
        XCTAssertTrue(CalendarMonth.rows(on: try day(2026, 11, 28), from: rows).isEmpty, "not on today's")
    }

    func testRowsOfAnotherMonthAreLeftOutOfThisOne() throws {
        let grid = CalendarMonth(month: try day(2026, 11, 15), now: try day(2026, 11, 28))
        let rows = [try row("Pay rent 📅 2026-11-05"), try row("Later 📅 2027-02-01")]
        let shown = grid.cells.flatMap { CalendarMonth.rows(on: $0.date, from: rows) }
        XCTAssertEqual(shown.map(\.id), [rows[0].id], "the one in February 2027 has no cell in November")
    }

    // MARK: - Dragging

    func testDraggedIdFindsTheRowAgain() throws {
        let rows = [try row("Pick up the dry cleaning 📅 2026-11-28"), try row("Pay rent 📅 2026-11-05", in: "/Notes/Home.md")]
        for row in rows {
            let found = CalendarMonth.row(matching: TodosView.dragPrefix + row.id, in: rows)
            XCTAssertEqual(found?.id, row.id, "a row dragged from To-dos is the same row here")
        }
        XCTAssertNil(CalendarMonth.row(matching: "public.text/whatever", in: rows), "another app's text is not a to-do")
        XCTAssertNil(CalendarMonth.row(matching: TodosView.dragPrefix + "not-a-row", in: rows))
    }

    // MARK: - The same as the list beside it

    func testADayIsInTheListsOrder() throws {
        // Untimed first, then by time, whatever order the notes have them in: To-dos' order for a day.
        let rows = [try row("Send the map 📅 2026-11-05 14:00"), try row("Call the plumber 📅 2026-11-05 09:30"),
                    try row("Pay rent 📅 2026-11-05"), try row("Book a table 📅 2026-11-05 09:30", in: "/Notes/Weekend.md")]
        let words = CalendarMonth.rows(on: try day(2026, 11, 5), from: rows).compactMap { row -> String? in
            if case .todo(let item) = row { item.todo.text } else { nil }
        }
        XCTAssertEqual(words, ["Pay rent", "Call the plumber", "Book a table", "Send the map"],
                       "14:00 after 9:30, and two at 9:30 in the order of their notes")
    }

    func testLimitedToAFolderTheMonthIsToo() throws {
        let todos = [try item("Pay rent 📅 2026-11-05", in: "/Notes/Home/Bills.md"),
                     try item("Send the slides 📅 2026-11-05", in: "/Notes/Work/Talk.md")]
        let notes = [NoteReminderRow(reminder: Reminder(id: UUID(), note: "/Notes/Home/Budget.md", date: try day(2026, 11, 6)),
                                     url: URL(fileURLWithPath: "/Notes/Home/Budget.md"), name: "Budget")]
        let home = TodoGroups.rows(todos: todos, notes: notes, in: URL(fileURLWithPath: "/Notes/Home"))
        XCTAssertEqual(home.map(\.id), [TodoRow.note(notes[0]).id, TodoRow.todo(todos[0]).id], "only what is in Home")
        XCTAssertEqual(TodoGroups.rows(todos: todos, notes: notes).count, 3, "and everything when To-dos isn't limited")
        let days = CalendarMonth.days(of: home)
        XCTAssertEqual(days[Calendar.current.startOfDay(for: try day(2026, 11, 5))]?.count, 1, "Work's to-do is on no day")
    }
}
