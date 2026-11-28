import XCTest
@testable import NotebookKit

/// The inspector's calendar: the month as whole weeks, and which open to-dos and note reminders fall on which day.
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

    /// A to-do row as its note line would have it.
    private func row(_ line: String, in path: String = "/Notes/Errands.md") throws -> TodoRow {
        let url = URL(fileURLWithPath: path)
        let todo = try XCTUnwrap(Todos.open(in: "- [ ] \(line)").first, "no to-do in \(line)")
        return .todo(TodoList.Item(url: url, note: url.deletingPathExtension().lastPathComponent, modified: nil, todo: todo))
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

    func testDraggedIdFromANoteNamesItsToDo() throws {
        // A task dragged out of the note it is written in: the id carries its note, its line and what that line says,
        // which is what the change is made from, whether or not the list has read that note again since.
        let source = "- [ ] Buy milk 📅 2026-11-30"
        let id = TodosView.dragPrefix + TodoReference(url: URL(fileURLWithPath: "/Notes/Errands.md"), line: 4, source: source).id
        let todo = try XCTUnwrap(CalendarMonth.reference(matching: id))
        XCTAssertEqual(todo.url.path, "/Notes/Errands.md")
        XCTAssertEqual(todo.line, 4)
        XCTAssertEqual(todo.source, source)
        XCTAssertNil(CalendarMonth.reference(matching: TodosView.dragPrefix + reminderRow(on: nil).id), "a reminded note has no line to move")
        XCTAssertNil(CalendarMonth.reference(matching: TodosView.dragPrefix + "not-a-reference"), "nor an id without a note, a line and its words")
        XCTAssertNil(CalendarMonth.reference(matching: "public.text/whatever"), "nor another app's text")
    }
}
