#if os(macOS)
import SwiftUI

/// The month beside To-dos, in the Mac's inspector: a dot on each day with something due, and under the month the
/// to-dos and reminded notes of the picked day. It shows what the list beside it shows (`TodoGroups.rows`, limited to
/// the same folder), and writes as the list does: a row dropped on a day goes through `Workspace.move(_:to:)`, so the
/// `📅` in its note changes, undo and all, and nothing else.
struct CalendarPanel: View {
    let workspace: Workspace

    /// The month under the grid, and the day whose list is under that, both at a day's start.
    @State private var month = Calendar.current.startOfDay(for: .now)
    @State private var selected = Calendar.current.startOfDay(for: .now)

    private var grid: CalendarMonth { CalendarMonth(month: month) }

    var body: some View {
        // Once per drawing: every row on its day, so each cell only looks its day up.
        let rows = rows()
        let days = CalendarMonth.days(of: rows)
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                header
                weekdayRow
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 2) {
                    ForEach(grid.cells) { cell in
                        CalendarDayCell(
                            cell: cell,
                            count: days[cell.date]?.count ?? 0,
                            isSelected: cell.date == selected
                        ) {
                            select(cell.date, inMonth: cell.inMonth)
                        } drop: { items in
                            move(items, to: cell.date, rows: rows, days: days)
                        }
                    }
                }
                .accessibilityLabel("Calendar")

                dayList(days[selected] ?? [])
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 6) {
            // On one line beside the buttons, in the inspector's 200 points: this year's months by their name alone,
            // another year's short, with the year.
            Text(grid.month, format: Calendar.current.isDate(grid.month, equalTo: .now, toGranularity: .year)
                ? .dateTime.month(.wide) : .dateTime.month(.abbreviated).year())
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 4)
            Button { step(-1) } label: { Image(systemName: "chevron.left") }
                .help("Previous Month")
            Button { step(1) } label: { Image(systemName: "chevron.right") }
                .help("Next Month")
            Button("Today") { goToToday() }
                .padding(.leading, 4)
        }
        .buttonStyle(.borderless)
        .controlSize(.small)
        .padding(.top, 2)
    }

    private func step(_ months: Int) {
        withAnimation(Theme.quick) { month = grid.steppingMonth(by: months) }
    }

    private func goToToday() {
        let today = Calendar.current.startOfDay(for: .now)
        withAnimation(Theme.quick) { month = today; selected = today }
    }

    private func select(_ day: Date, inMonth: Bool = true) {
        withAnimation(Theme.quick) {
            selected = day
            // A day of the next month clicked in the last week pages the grid round to it.
            if !inMonth { month = day }
        }
    }

    /// The weekday initials, in the order the grid lays its weeks out.
    private var weekdayRow: some View {
        let calendar = Calendar.current
        let symbols = calendar.veryShortWeekdaySymbols
        let shift = calendar.firstWeekday - 1
        return HStack(spacing: 2) {
            ForEach(Array((Array(symbols[shift...] + symbols[..<shift])).enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - The day underneath

    @ViewBuilder
    private func dayList(_ onDay: [TodoRow]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(selected, format: .dateTime.weekday(.wide).day().month(.wide))
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            if onDay.isEmpty {
                Text("Nothing on this day.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            } else {
                ForEach(onDay) { row in CalendarDayRow(workspace: workspace, row: row) }
            }
        }
        .padding(.top, 6)
    }

    // MARK: - The rows, and a drop

    /// The rows the list beside it has: the notes with a reminder and the open to-dos, in the folder To-dos is limited
    /// to, if it is. Built as `TodosView.sections` builds them.
    private func rows() -> [TodoRow] {
        _ = workspace.remindersDue
        let notes = workspace.reminders.all.map { reminder in
            let url = workspace.url(for: reminder, searching: false)
            return NoteReminderRow(reminder: reminder, url: url, name: url.map(SearchSection.displayName) ?? reminder.name)
        }
        return TodoGroups.rows(todos: workspace.todos.items, notes: notes, in: workspace.todosFolder)
    }

    /// What was dropped on a day, by what it names: a row of To-dos (one with no date too) or of the day's list,
    /// keeping the time it had. Anything else, and a row already on that day, does nothing.
    private func move(_ items: [String], to day: Date, rows: [TodoRow], days: [Date: [TodoRow]]) -> Bool {
        let day = Calendar.current.startOfDay(for: day)
        let onDay = Set((days[day] ?? []).map(\.id))
        var moved = false
        for item in items {
            guard let row = CalendarMonth.row(matching: item, in: rows), !onDay.contains(row.id) else { continue }
            workspace.move(row, to: day)
            moved = true
        }
        if moved { select(day) }
        return moved
    }
}

/// A day of the grid: its number, a dot when something is due on it, and the place a dragged row of To-dos can go.
private struct CalendarDayCell: View {
    let cell: CalendarMonth.Cell
    let count: Int
    let isSelected: Bool
    var action: () -> Void
    var drop: ([String]) -> Bool
    @State private var isTargeted = false

    var body: some View {
        Button(action: action) {
            Text(cell.date, format: .dateTime.day())
                .font(.system(size: 11, weight: cell.isToday ? .semibold : .regular).monospacedDigit())
                .foregroundStyle(color)
                // The dot hangs from the number, 1.5 pt under its baseline, so it keeps the same distance to the
                // digits however wide the inspector is. An overlay, so it doesn't push the number up: the number
                // stays in the middle of the cell, and so of the ring drawn around it.
                .overlay(alignment: Alignment(horizontal: .center, vertical: .lastTextBaseline)) {
                    if count > 0 {
                        Circle()
                            .fill(Color.accentColor)
                            .frame(width: 4, height: 4)
                            .alignmentGuide(.lastTextBaseline) { $0[.top] - 1.5 }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .aspectRatio(1, contentMode: .fit)
        .background {
            ZStack {
                if isTargeted { RoundedRectangle(cornerRadius: 6).fill(Color.accentColor.opacity(0.16)) }
                if isSelected { Circle().fill(Color.accentColor.opacity(0.12)) }
            }
        }
        .overlay {
            if isSelected { Circle().strokeBorder(Color.accentColor, lineWidth: 1.5) }
        }
        .dropDestination(for: String.self) { items, _ in
            drop(items)
        } isTargeted: { targeted in
            withAnimation(Theme.quick) { isTargeted = targeted }
        }
        .accessibilityLabel(label)
    }

    /// Today in the accent colour, the days only filling the week dimmed, the rest ordinary.
    private var color: Color {
        if cell.isToday { return Color.accentColor }
        return cell.inMonth ? Color.primary : Color.secondary.opacity(0.55)
    }

    private var label: String {
        let day = cell.date.formatted(date: .long, time: .omitted)
        guard count > 0 else { return day }
        return "\(day), \(count) \(count == 1 ? "to-do" : "to-dos")"
    }
}

/// A row of the selected day, kept small: the circle to tick it, its words, and in which note. Not `TodoRowView`,
/// which carries the whole editing machine.
private struct CalendarDayRow: View {
    let workspace: Workspace
    let row: TodoRow

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Button(action: tick) {
                TodoCircle(mark: mark, side: TodoCircle.side * 0.78)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mark as Done")
            VStack(alignment: .leading, spacing: 2) {
                Button(action: open) {
                    Text(title)
                        .font(.system(size: 12))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                HStack(spacing: 6) {
                    if row.hasTime, let date = row.date {
                        Text(date, format: .dateTime.hour().minute())
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    if let note = noteName {
                        TodoNoteLink(name: note, action: open)
                    }
                    Spacer(minLength: 0)
                }
                // The time and the note a size under the words, as in the list beside it.
                .font(.system(size: 11))
            }
        }
        .padding(.vertical, 3)
        .draggable(TodosView.dragPrefix + row.id) { TodoDragPreview(title: title) }
    }

    private var mark: TaskMark {
        if case .todo(let item) = row { item.todo.mark } else { .open }
    }

    private var title: String {
        switch row {
        case .todo(let item): item.todo.text.isEmpty ? (item.isLoose ? "To-do" : item.note) : item.todo.text
        case .note(let note): note.name
        }
    }

    /// A to-do in no note has no note to link to; a reminded note is named already, so its link says Note, as in the list.
    private var noteName: String? {
        switch row {
        case .todo(let item): item.isLoose ? nil : item.note
        case .note: "Note"
        }
    }

    private func tick() {
        switch row {
        case .todo(let item): workspace.setTodoDone(item.reference, true)
        case .note(let note): workspace.finishReminder(note.reminder.id)
        }
    }

    private func open() {
        switch row {
        case .todo(let item): workspace.openTodo(item.reference)
        case .note(let note):
            if let url = note.url { workspace.open(url) } else { beep() }
        }
    }
}
#endif
