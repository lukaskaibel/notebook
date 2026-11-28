#if os(macOS)
import SwiftUI

/// The inspector's Calendar: one month, and under it the To-dos and reminded notes that day carries. The reading and
/// the writing are the same as To-dos' — `CalendarMonth` for which day a row is on, `Workspace.move(_:to:)` for a drop —
/// so a drag here rewrites the `📅` in the note, undo and all, and nothing else.
struct CalendarPanel: View {
    let workspace: Workspace

    /// The month under the grid, and the day whose list is under that, both at a day's start.
    @State private var month = Calendar.current.startOfDay(for: .now)
    @State private var selected = Calendar.current.startOfDay(for: .now)
    /// True while a drag hovers over the panel outside the day cells, which takes a drop for the picked day.
    @State private var panelTargeted = false

    private var grid: CalendarMonth { CalendarMonth(month: month) }

    var body: some View {
        let rows = rows()
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                header
                weekdayRow
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 2) {
                    ForEach(grid.cells) { cell in
                        CalendarDayCell(
                            cell: cell,
                            count: CalendarMonth.rows(on: cell.date, from: rows).count,
                            isSelected: cell.date == selected
                        ) {
                            select(cell.date, inMonth: cell.inMonth)
                        } drop: { items in
                            move(items, to: cell.date, in: rows)
                        }
                    }
                }
                .accessibilityLabel("Calendar")

                dayList(rows)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        // The panel stands for the picked day: a drop anywhere in it that is not on a day cell plans what was dragged
        // for that day, so the pointer does not have to find one. A cell's own drop wins where a cell is, and the panel
        // only lights up when the cell under the pointer refused the drag or there is no cell there.
        .background {
            if panelTargeted { Color.accentColor.opacity(0.10) }
        }
        .dropDestination(for: String.self) { items, _ in
            move(items, to: selected, in: rows)
        } isTargeted: { targeted in
            withAnimation(Theme.quick) { panelTargeted = targeted }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 6) {
            Text(grid.month, format: .dateTime.month(.wide).year())
                .font(.system(size: 13, weight: .semibold))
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
    private func dayList(_ rows: [TodoRow]) -> some View {
        let onDay = CalendarMonth.rows(on: selected, from: rows)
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

    /// The rows the grid marks, as To-dos collects them: every open to-do, and every note with a reminder. Three lines
    /// copied from `TodosView.sections` rather than untangling that one, which is wrapped in its editing machine.
    private func rows() -> [TodoRow] {
        _ = workspace.remindersDue
        let notes = workspace.reminders.all.map { reminder in
            let url = workspace.url(for: reminder, searching: false)
            return NoteReminderRow(reminder: reminder, url: url, name: url.map(SearchSection.displayName) ?? reminder.name)
        }
        return workspace.todos.items.map(TodoRow.todo) + notes.map(TodoRow.note)
    }

    /// What was dropped, by what it names: a To-dos row's id, or the to-do whose words were dragged out of their
    /// note, keeping the time it had. Anything else does nothing.
    private func move(_ items: [String], to day: Date, in rows: [TodoRow]) -> Bool {
        let day = Calendar.current.startOfDay(for: day)
        let onDay = Set(CalendarMonth.rows(on: day, from: rows).map(\.id))
        var moved = false
        for item in items {
            if let row = CalendarMonth.row(matching: item, in: rows) {
                guard !onDay.contains(row.id) else { continue }
                workspace.move(row, to: day)
                moved = true
            } else if let todo = reference(of: item) {
                workspace.moveTodo(todo, to: day)
                moved = true
            }
        }
        if moved { select(day) }
        return moved
    }

    /// The to-do an item names: by the id a row of To-dos drags, or by the words of a text drag out of a note — all a
    /// text drag carries, so the note's own selection is what places them.
    private func reference(of item: String) -> TodoReference? {
        if let todo = CalendarMonth.reference(matching: item) { return todo }
        return workspace.editor.todoDragID(forDragged: item).flatMap(CalendarMonth.reference(matching:))
    }
}

/// A day of the grid: its number, a dot when something is due on it, and the place a dragged To-dos row can go.
private struct CalendarDayCell: View {
    let cell: CalendarMonth.Cell
    let count: Int
    let isSelected: Bool
    var action: () -> Void
    var drop: ([String]) -> Bool
    @State private var isTargeted = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(cell.date, format: .dateTime.day())
                    .font(.system(size: 11, weight: cell.isToday ? .semibold : .regular).monospacedDigit())
                    .foregroundStyle(color)
                Circle()
                    .fill(count > 0 ? Color.accentColor : Color.clear)
                    .frame(width: 4, height: 4)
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
        return "\(day), \(count) \(count == 1 ? "task" : "tasks")"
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
                            .font(.system(size: 10).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    if let note = noteName {
                        TodoNoteLink(name: note, action: open)
                    }
                    Spacer(minLength: 0)
                }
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

    /// A to-do in no note has no note to link to.
    private var noteName: String? {
        switch row {
        case .todo(let item): item.isLoose ? nil : item.note
        case .note(let note): note.name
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
