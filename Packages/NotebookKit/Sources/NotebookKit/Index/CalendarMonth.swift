import Foundation

/// One month for the calendar beside To-dos (Mac): its days as whole weeks, and which To-dos fall on which day.
/// Only the reading, so the panel that draws it stays small and the dates can be tested on their own.
/// Not the `MonthGrid` of the schedule popover: that one is a picker and leaves the days before today out, while a
/// calendar has to show them and take a drop on any of them.
///
/// `now` and `calendar` are given, as in `TodoGroups.sections`, so a test can pin them; the panel passes today and
/// `Calendar.current`.
struct CalendarMonth {
    /// A day of the grid — of the month, or of the month next to it, shown to fill the first and the last week.
    struct Cell: Identifiable, Hashable {
        /// The day, at its start.
        var date: Date
        /// False on the days that only fill the weeks around the month.
        var inMonth: Bool
        var isToday: Bool

        var id: Date { date }
    }

    /// The month, at its first day.
    private(set) var month: Date
    private(set) var now: Date
    private(set) var calendar: Calendar

    init(month: Date, now: Date = .now, calendar: Calendar = .current) {
        self.month = calendar.dateInterval(of: .month, for: month)?.start ?? month
        self.now = now
        self.calendar = calendar
    }

    /// Whole weeks, starting on the calendar's first weekday, so the month's first day sits in its weekday's column.
    var cells: [Cell] {
        let offset = (calendar.component(.weekday, from: month) - calendar.firstWeekday + 7) % 7
        let days = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let weeks = (offset + days + 6) / 7
        let first = calendar.date(byAdding: .day, value: -offset, to: month) ?? month
        let today = calendar.startOfDay(for: now)
        return (0..<(weeks * 7)).compactMap { step in
            guard let date = calendar.date(byAdding: .day, value: step, to: first) else { return nil }
            return Cell(date: date, inMonth: calendar.isDate(date, equalTo: month, toGranularity: .month), isToday: date == today)
        }
    }

    /// The month this many steps before or after it, across the edges of the year; for `‹` and `›`.
    func steppingMonth(by months: Int) -> Date {
        calendar.date(byAdding: .month, value: months, to: month) ?? month
    }

    /// The rows with a day, by that day (its start), each day's rows in To-dos' order (`TodoGroups.ordered`): those
    /// without a time first, then by time. Made once for the month, so a cell only looks its day up.
    static func days(of rows: [TodoRow], calendar: Calendar = .current) -> [Date: [TodoRow]] {
        var days: [Date: [TodoRow]] = [:]
        for row in rows {
            guard let day = dueDay(of: row, calendar: calendar) else { continue }
            days[day, default: []].append(row)
        }
        return days.mapValues { TodoGroups.ordered($0, calendar: calendar) }
    }

    /// The rows due on `day`, in To-dos' order.
    static func rows(on day: Date, from rows: [TodoRow], calendar: Calendar = .current) -> [TodoRow] {
        days(of: rows, calendar: calendar)[calendar.startOfDay(for: day)] ?? []
    }

    /// The row a dragged id names: one of To-dos' rows, or one of the calendar's own. Nil when the id is something
    /// else's: a file or plain text dropped on a cell does nothing.
    static func row(matching id: String, in rows: [TodoRow]) -> TodoRow? {
        guard id.hasPrefix(TodosView.dragPrefix) else { return nil }
        let id = String(id.dropFirst(TodosView.dragPrefix.count))
        return rows.first { $0.id == id }
    }

    /// The day a row belongs to, at its start. Not `TodoRow.date`, which reads a to-do's day in `Calendar.current`:
    /// this has to agree with the calendar the grid was built with.
    private static func dueDay(of row: TodoRow, calendar: Calendar) -> Date? {
        switch row {
        case .todo(let item): item.todo.due.map { calendar.startOfDay(for: $0.date(in: calendar)) }
        case .note(let note): note.reminder.date.map { calendar.startOfDay(for: $0) }
        }
    }
}
