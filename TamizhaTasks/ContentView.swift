import SwiftUI

// MARK: - Models

/// The four planning horizons used throughout Tamizha Tasks.
/// This is an original concept in the general task-manager category:
/// no third-party name, design, assets, or code are reused.
enum TaskList: String, Codable, CaseIterable, Identifiable {
    case today = "Today"
    case upcoming = "Upcoming"
    case anytime = "Anytime"
    case someday = "Someday"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .today: return "sun.max.fill"
        case .upcoming: return "calendar"
        case .anytime: return "tray.full.fill"
        case .someday: return "moon.stars.fill"
        }
    }

    var tint: Color {
        switch self {
        case .today: return .orange
        case .upcoming: return .indigo
        case .anytime: return .teal
        case .someday: return .purple
        }
    }

    var subtitle: String {
        switch self {
        case .today: return "Focus on what matters now"
        case .upcoming: return "Dated tasks on the horizon"
        case .anytime: return "Ready whenever you are"
        case .someday: return "Ideas for a later season"
        }
    }
}

enum Priority: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var id: String { rawValue }

    var weight: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }

    var tint: Color {
        switch self {
        case .high: return .red
        case .medium: return .orange
        case .low: return .green
        }
    }
}

struct TaskItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var notes: String = ""
    var list: TaskList
    var priority: Priority = .medium
    var project: String = "Inbox"
    var tags: [String] = []
    var dueDate: Date?
    var isCompleted: Bool = false
    var createdAt: Date = Date()
}

// MARK: - Local storage (UserDefaults only)

final class TaskStore: ObservableObject {
    @Published var tasks: [TaskItem] {
        didSet { save() }
    }

    private let storageKey = "tamizha.tasks.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) {
            tasks = decoded
        } else {
            tasks = Self.samples
        }
    }

    var projects: [String] {
        Array(Set(tasks.map(\.project))).sorted()
    }

    var allTags: [String] {
        Array(Set(tasks.flatMap(\.tags))).sorted()
    }

    func add(_ task: TaskItem) {
        tasks.insert(task, at: 0)
    }

    func update(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index] = task
    }

    func delete(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
    }

    func toggle(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isCompleted.toggle()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private static var samples: [TaskItem] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)
        let nextWeek = calendar.date(byAdding: .day, value: 7, to: today)
        return [
            TaskItem(title: "Plan the day in five minutes", notes: "Pick one main outcome, then two smaller wins.", list: .today, priority: .high, project: "Personal", tags: ["focus"], dueDate: today),
            TaskItem(title: "Book tickets for the weekend trip", notes: "Compare morning departures.", list: .upcoming, priority: .medium, project: "Travel", tags: ["family"], dueDate: tomorrow),
            TaskItem(title: "Tidy the downloads folder", list: .anytime, priority: .low, project: "Home", tags: ["chores"]),
            TaskItem(title: "Learn a new instrument", notes: "Start with ten minutes a day.", list: .someday, priority: .low, project: "Ideas", tags: ["music"], dueDate: nextWeek)
        ]
    }
}

// MARK: - Root view

struct ContentView: View {
    var body: some View {
        TabView {
            ForEach(TaskList.allCases) { list in
                NavigationStack {
                    TaskListView(list: list)
                }
                .tabItem {
                    Label(list.rawValue, systemImage: list.icon)
                }
                .tag(list)
            }
        }
        .tint(.purple)
    }
}

// MARK: - One list (Today / Upcoming / Anytime / Someday)

struct TaskListView: View {
    @EnvironmentObject private var store: TaskStore
    let list: TaskList

    @State private var searchText = ""
    @State private var selectedProject = "All Projects"
    @State private var selectedTag = "All Tags"
    @State private var showingAdd = false
    @State private var editingTask: TaskItem?

    private var filteredTasks: [TaskItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return store.tasks
            .filter { belongs($0) }
            .filter { selectedProject == "All Projects" || $0.project == selectedProject }
            .filter { selectedTag == "All Tags" || $0.tags.contains(selectedTag) }
            .filter { task in
                guard !query.isEmpty else { return true }
                let haystack = ([task.title, task.notes, task.project] + task.tags)
                    .joined(separator: " ")
                    .lowercased()
                return haystack.contains(query)
            }
            .sorted { lhs, rhs in
                if lhs.isCompleted != rhs.isCompleted { return !lhs.isCompleted }
                if lhs.priority.weight != rhs.priority.weight {
                    return lhs.priority.weight < rhs.priority.weight
                }
                switch (lhs.dueDate, rhs.dueDate) {
                case let (left?, right?): return left < right
                case (_?, nil): return true
                case (nil, _?): return false
                case (nil, nil): return lhs.createdAt > rhs.createdAt
                }
            }
    }

    private var openCount: Int {
        store.tasks.filter { belongs($0) && !$0.isCompleted }.count
    }

    private var doneCount: Int {
        store.tasks.filter { belongs($0) && $0.isCompleted }.count
    }

    private func belongs(_ task: TaskItem) -> Bool {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        switch list {
        case .today:
            if task.list == .today { return true }
            guard let due = task.dueDate else { return false }
            return calendar.startOfDay(for: due) <= startOfToday
        case .upcoming:
            guard let due = task.dueDate else { return task.list == .upcoming }
            return calendar.startOfDay(for: due) > startOfToday
        case .anytime:
            return task.list == .anytime
        case .someday:
            return task.list == .someday
        }
    }

    private var newTaskTemplate: TaskItem {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let due: Date?
        switch list {
        case .today: due = today
        case .upcoming: due = calendar.date(byAdding: .day, value: 1, to: today)
        case .anytime, .someday: due = nil
        }
        return TaskItem(title: "", list: list, dueDate: due)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if filteredTasks.isEmpty {
                ContentUnavailableView(
                    "Nothing here yet",
                    systemImage: list.icon,
                    description: Text("Tap + to add a task to \(list.rawValue).")
                )
                .frame(maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredTasks) { task in
                        TaskRow(task: task) {
                            withAnimation { store.toggle(task) }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { editingTask = task }
                        .swipeActions(edge: .leading) {
                            Button {
                                withAnimation { store.toggle(task) }
                            } label: {
                                Label(task.isCompleted ? "Reopen" : "Complete",
                                      systemImage: task.isCompleted ? "arrow.uturn.backward" : "checkmark")
                            }
                            .tint(.green)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                withAnimation { store.delete(task) }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button {
                                editingTask = task
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.purple)
                        }
                        .contextMenu {
                            Button("Edit", systemImage: "pencil") { editingTask = task }
                            Button(task.isCompleted ? "Reopen" : "Complete",
                                   systemImage: "checkmark.circle") { store.toggle(task) }
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                store.delete(task)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .background(LinearGradient(colors: [list.tint.opacity(0.20), Color.purple.opacity(0.16), Color.orange.opacity(0.14)], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea())
        .navigationTitle(list.rawValue)
        .searchable(text: $searchText, prompt: "Search tasks, projects, tags")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Menu {
                    Menu("Project") {
                        Button("All Projects") { selectedProject = "All Projects" }
                        ForEach(store.projects, id: \.self) { project in
                            Button(project) { selectedProject = project }
                        }
                    }
                    Menu("Tag") {
                        Button("All Tags") { selectedTag = "All Tags" }
                        ForEach(store.allTags, id: \.self) { tag in
                            Button("#\(tag)") { selectedTag = tag }
                        }
                    }
                    if selectedProject != "All Projects" || selectedTag != "All Tags" {
                        Button("Clear filters", systemImage: "xmark.circle") {
                            selectedProject = "All Projects"
                            selectedTag = "All Tags"
                        }
                    }
                } label: {
                    Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAdd = true
                } label: {
                    Label("Add task", systemImage: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showingAdd) {
            TaskEditor(initial: newTaskTemplate) { store.add($0) }
        }
        .sheet(item: $editingTask) { task in
            TaskEditor(initial: task) { store.update($0) }
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            Image(systemName: list.icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(.white.opacity(0.22), in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 3) {
                Text(list.rawValue)
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Text(list.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(openCount) open")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(doneCount) done")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(16)
        .background(
            LinearGradient(colors: [list.tint, .purple, .pink],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 20)
        )
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }
}

// MARK: - Task row

struct TaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isCompleted ? .green : task.priority.tint)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Mark as not completed" : "Mark as completed")

            VStack(alignment: .leading, spacing: 5) {
                Text(task.title)
                    .font(.body.weight(.medium))
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack(spacing: 6) {
                    chip(task.priority.rawValue, icon: "flag.fill", colour: task.priority.tint)
                    chip(task.project, icon: "folder.fill", colour: .indigo)
                    if let due = task.dueDate {
                        chip(due.formatted(date: .abbreviated, time: .omitted),
                             icon: "calendar", colour: .orange)
                    }
                    ForEach(task.tags, id: \.self) { tag in
                        chip("#\(tag)", icon: "tag.fill", colour: .teal)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }

    private func chip(_ text: String, icon: String, colour: Color) -> some View {
        Label(text, systemImage: icon)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(colour.opacity(0.22), in: Capsule())
            .foregroundStyle(colour)
    }
}

// MARK: - Add / edit

struct TaskEditor: View {
    let initial: TaskItem
    let onSave: (TaskItem) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var notes: String
    @State private var list: TaskList
    @State private var priority: Priority
    @State private var project: String
    @State private var tagsText: String
    @State private var hasDueDate: Bool
    @State private var dueDate: Date

    init(initial: TaskItem, onSave: @escaping (TaskItem) -> Void) {
        self.initial = initial
        self.onSave = onSave
        _title = State(initialValue: initial.title)
        _notes = State(initialValue: initial.notes)
        _list = State(initialValue: initial.list)
        _priority = State(initialValue: initial.priority)
        _project = State(initialValue: initial.project)
        _tagsText = State(initialValue: initial.tags.joined(separator: ", "))
        _hasDueDate = State(initialValue: initial.dueDate != nil)
        _dueDate = State(initialValue: initial.dueDate ?? Date())
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    TextField("What needs doing?", text: $title)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                Section("Organise") {
                    Picker("List", selection: $list) {
                        ForEach(TaskList.allCases) { option in
                            Label(option.rawValue, systemImage: option.icon).tag(option)
                        }
                    }
                    Picker("Priority", selection: $priority) {
                        ForEach(Priority.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    TextField("Project", text: $project)
                    TextField("Tags, separated by commas", text: $tagsText)
                        .autocorrectionDisabled()
                }
                Section("Due date") {
                    Toggle("Set a due date", isOn: $hasDueDate.animation())
                    if hasDueDate {
                        DatePicker("Due", selection: $dueDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle(initial.title.isEmpty ? "New Task" : "Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(trimmedTitle.isEmpty)
                }
            }
        }
    }

    private func save() {
        var task = initial
        task.title = trimmedTitle
        task.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        task.list = list
        task.priority = priority
        let cleanProject = project.trimmingCharacters(in: .whitespacesAndNewlines)
        task.project = cleanProject.isEmpty ? "Inbox" : cleanProject
        task.tags = tagsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        task.dueDate = hasDueDate ? dueDate : nil
        onSave(task)
        dismiss()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(TaskStore())
    }
}
