import SwiftUI

// MARK: - Design tokens (original Tamizha Tasks visual identity)

extension Color {
    init(hex: UInt) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    static let ttInk = Color(hex: 0x241B4D)
    static let ttViolet = Color(hex: 0x6C4CF1)
    static let ttMagenta = Color(hex: 0xD946EF)
    static let ttCoral = Color(hex: 0xFF6B6B)
    static let ttAmber = Color(hex: 0xFFAA2E)
    static let ttTeal = Color(hex: 0x14B8A6)
    static let ttSky = Color(hex: 0x38BDF8)
}

/// Layered, colourful backdrop: deep gradient wash plus soft glowing orbs.
/// Purely decorative and hidden from accessibility.
struct AuroraBackground: View {
    let colours: [Color]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.ttInk, colours.last ?? Color.ttViolet, Color.ttInk],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(colours.first?.opacity(0.28) ?? Color.ttViolet.opacity(0.55))
                .frame(width: 340, height: 340)
                .blur(radius: 90)
                .offset(x: -140, y: -260)
            Circle()
                .fill(Color.ttMagenta.opacity(0.22))
                .frame(width: 300, height: 300)
                .blur(radius: 100)
                .offset(x: 160, y: -60)
            Circle()
                .fill(Color.ttAmber.opacity(0.16))
                .frame(width: 280, height: 280)
                .blur(radius: 110)
                .offset(x: -120, y: 300)
            Color.black.opacity(0.28)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// Frosted-glass card surface with a bright rim light and soft shadow.
struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        content
            .background(Color(hex: 0x1E1845).opacity(0.92), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.65), .white.opacity(0.12), .white.opacity(0.35)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.ttInk.opacity(0.28), radius: 18, x: 0, y: 10)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius))
    }
}

/// Simple wrapping layout so metadata chips flow onto the next line
/// instead of squeezing or truncating on narrow screens.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth == .infinity ? x : maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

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
        case .today: return Color.ttAmber
        case .upcoming: return Color.ttViolet
        case .anytime: return Color.ttTeal
        case .someday: return Color.ttMagenta
        }
    }

    /// Signature gradient per horizon, shared by header, backdrop and accents.
    var gradient: [Color] {
        switch self {
        case .today: return [Color(hex: 0xB45309), Color(hex: 0xE11D48), Color.ttMagenta]
        case .upcoming: return [Color.ttSky, Color.ttViolet, Color.ttMagenta]
        case .anytime: return [Color(hex: 0x0F766E), Color(hex: 0x0284C7), Color.ttViolet]
        case .someday: return [Color.ttViolet, Color.ttMagenta, Color.ttCoral]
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
        case .high: return Color.ttCoral
        case .medium: return Color.ttAmber
        case .low: return Color.ttTeal
        }
    }

    var gradient: [Color] {
        switch self {
        case .high: return [Color.ttCoral, Color.ttMagenta]
        case .medium: return [Color(hex: 0xB45309), Color(hex: 0xE11D48)]
        case .low: return [Color(hex: 0x0F766E), Color(hex: 0x0284C7)]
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
        .tint(Color.ttMagenta)
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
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

    private var progress: Double {
        let total = openCount + doneCount
        guard total > 0 else { return 0 }
        return Double(doneCount) / Double(total)
    }

    private var hasActiveFilter: Bool {
        selectedProject != "All Projects" || selectedTag != "All Tags"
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
        ZStack {
            AuroraBackground(colours: list.gradient)

            VStack(spacing: 0) {
                header
                if hasActiveFilter {
                    activeFilterBar
                }
                if filteredTasks.isEmpty {
                    emptyState
                        .frame(maxHeight: .infinity)
                } else {
                    taskList
                }
            }
        }
        .navigationTitle(list.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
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
                    if hasActiveFilter {
                        Button("Clear filters", systemImage: "xmark.circle") {
                            selectedProject = "All Projects"
                            selectedTag = "All Tags"
                        }
                    }
                } label: {
                    Image(systemName: hasActiveFilter
                          ? "line.3.horizontal.decrease.circle.fill"
                          : "line.3.horizontal.decrease.circle")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(.white.opacity(0.20), in: Circle())
                        .overlay(Circle().strokeBorder(.white.opacity(0.45), lineWidth: 1))
                }
                .accessibilityLabel("Filter tasks")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAdd = true
                } label: {
                    Image(systemName: "plus")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(
                            LinearGradient(colors: list.gradient,
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: Circle()
                        )
                        .overlay(Circle().strokeBorder(.white.opacity(0.55), lineWidth: 1))
                        .shadow(color: list.tint.opacity(0.55), radius: 8, x: 0, y: 4)
                }
                .accessibilityLabel("Add task")
            }
        }
        .sheet(isPresented: $showingAdd) {
            TaskEditor(initial: newTaskTemplate) { store.add($0) }
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingTask) { task in
            TaskEditor(initial: task) { store.update($0) }
                .presentationDragIndicator(.visible)
        }
        .sensoryFeedback(.success, trigger: doneCount)
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(systemName: list.icon)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(
                        LinearGradient(colors: list.gradient,
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 17, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 17, style: .continuous)
                            .strokeBorder(.white.opacity(0.55), lineWidth: 1)
                    )
                    .shadow(color: list.tint.opacity(0.60), radius: 12, x: 0, y: 6)

                VStack(alignment: .leading, spacing: 3) {
                    Text(list.rawValue)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    Text(list.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                progressRing
            }

            HStack(spacing: 8) {
                countPill(icon: "circle.dashed", text: "\(openCount) open")
                countPill(icon: "checkmark.circle.fill", text: "\(doneCount) done")
                Spacer()
                Text(progressLabel)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
            }

            progressBar
        }
        .padding(18)
        .glassCard(cornerRadius: 26)
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 6)
    }

    private var progressLabel: String {
        if openCount + doneCount == 0 { return "A fresh canvas" }
        if openCount == 0 { return "All done — nice work" }
        return "\(Int((progress * 100).rounded()))% complete"
    }

    private var progressRing: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.25), lineWidth: 6)
            Circle()
                .trim(from: 0, to: max(progress, 0.001))
                .stroke(
                    LinearGradient(colors: list.gradient,
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            Text("\(Int((progress * 100).rounded()))%")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.white)
                .monospacedDigit()
        }
        .frame(width: 56, height: 56)
        .animation(.spring(response: 0.55, dampingFraction: 0.85), value: progress)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Int((progress * 100).rounded())) percent complete")
    }

    private var progressBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.22))
                Capsule()
                    .fill(LinearGradient(colors: list.gradient,
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(proxy.size.width * CGFloat(progress), progress > 0 ? 10 : 0))
            }
        }
        .frame(height: 8)
        .animation(.spring(response: 0.55, dampingFraction: 0.85), value: progress)
        .accessibilityHidden(true)
    }

    private func countPill(icon: String, text: String) -> some View {
        Label(text, systemImage: icon)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.white.opacity(0.20), in: Capsule())
            .overlay(Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 1))
    }

    private var activeFilterBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal.decrease.circle.fill")
                .foregroundStyle(.white)
            Text(filterSummary)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
            Spacer()
            Button("Clear") {
                selectedProject = "All Projects"
                selectedTag = "All Tags"
            }
            .font(.footnote.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.white.opacity(0.22), in: Capsule())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .glassCard(cornerRadius: 16)
        .padding(.horizontal, 16)
        .padding(.top, 6)
    }

    private var filterSummary: String {
        var parts: [String] = []
        if selectedProject != "All Projects" { parts.append(selectedProject) }
        if selectedTag != "All Tags" { parts.append("#\(selectedTag)") }
        return parts.joined(separator: "  •  ")
    }

    // MARK: Task list & empty state

    private var taskList: some View {
        List {
            ForEach(filteredTasks) { task in
                TaskRow(task: task) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        store.toggle(task)
                    }
                }
                .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .onTapGesture { editingTask = task }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .swipeActions(edge: .leading) {
                    Button {
                        withAnimation { store.toggle(task) }
                    } label: {
                        Label(task.isCompleted ? "Reopen" : "Complete",
                              systemImage: task.isCompleted ? "arrow.uturn.backward" : "checkmark")
                    }
                    .tint(Color.ttTeal)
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
                    .tint(Color.ttViolet)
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
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: list.icon)
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 84, height: 84)
                .background(
                    LinearGradient(colors: list.gradient,
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: Circle()
                )
                .overlay(Circle().strokeBorder(.white.opacity(0.55), lineWidth: 1))
                .shadow(color: list.tint.opacity(0.60), radius: 18, x: 0, y: 10)

            VStack(spacing: 6) {
                Text(searchText.isEmpty && !hasActiveFilter ? "Nothing here yet" : "No matching tasks")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                Text(emptyMessage)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
            }

            Button {
                showingAdd = true
            } label: {
                Label("Add a task", systemImage: "plus")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(colors: list.gradient,
                                       startPoint: .leading, endPoint: .trailing),
                        in: Capsule()
                    )
                    .overlay(Capsule().strokeBorder(.white.opacity(0.55), lineWidth: 1))
                    .shadow(color: list.tint.opacity(0.55), radius: 12, x: 0, y: 6)
            }
            .buttonStyle(.plain)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .glassCard(cornerRadius: 28)
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
    }

    private var emptyMessage: String {
        if !searchText.isEmpty {
            return "Try a different search, or add it as a new task in \(list.rawValue)."
        }
        if hasActiveFilter {
            return "No tasks match the current filters in \(list.rawValue)."
        }
        return "Add your first task to \(list.rawValue) and start the momentum."
    }
}

// MARK: - Task card row

struct TaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void

    private var isOverdue: Bool {
        guard let due = task.dueDate, !task.isCompleted else { return false }
        return Calendar.current.startOfDay(for: due) < Calendar.current.startOfDay(for: Date())
    }

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .strokeBorder(
                            task.isCompleted
                                ? AnyShapeStyle(Color.ttTeal)
                                : AnyShapeStyle(LinearGradient(colors: task.priority.gradient,
                                                               startPoint: .topLeading,
                                                               endPoint: .bottomTrailing)),
                            lineWidth: 2.5
                        )
                        .frame(width: 30, height: 30)
                    if task.isCompleted {
                        Circle()
                            .fill(LinearGradient(colors: [Color.ttTeal, Color.ttSky],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 30, height: 30)
                        Image(systemName: "checkmark")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(.white)
                    }
                }
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Mark as not completed" : "Mark as completed")

            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.body.weight(.semibold))
                    .strikethrough(task.isCompleted, color: Color.ttInk.opacity(0.7))
                    .foregroundStyle(task.isCompleted ? Color.ttInk.opacity(0.78) : Color.ttInk)
                    .fixedSize(horizontal: false, vertical: true)

                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(.subheadline)
                        .foregroundStyle(Color.ttInk.opacity(0.80))
                        .lineLimit(2)
                }

                FlowLayout(spacing: 6) {
                    chip(task.priority.rawValue, icon: "flag.fill", colour: task.priority.tint)
                    chip(task.project, icon: "folder.fill", colour: Color.ttViolet)
                    if let due = task.dueDate {
                        chip(isOverdue
                                ? "Overdue • \(due.formatted(date: .abbreviated, time: .omitted))"
                                : due.formatted(date: .abbreviated, time: .omitted),
                             icon: isOverdue ? "exclamationmark.circle.fill" : "calendar",
                             colour: isOverdue ? Color.ttCoral : Color.ttAmber)
                    }
                    ForEach(task.tags, id: \.self) { tag in
                        chip("#\(tag)", icon: "tag.fill", colour: Color.ttTeal)
                    }
                }
                .opacity(task.isCompleted ? 0.92 : 1)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Color.ttInk.opacity(0.65))
                .padding(.top, 7)
                .accessibilityHidden(true)
        }
        .padding(.leading, 18)
        .padding(.trailing, 14)
        .padding(.vertical, 15)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(task.isCompleted ? Color.white.opacity(0.94) : Color.white.opacity(0.98))
        )
        .overlay(alignment: .leading) {
            // Priority accent bar hugging the card's leading edge.
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(LinearGradient(colors: task.isCompleted
                                        ? [Color.ttTeal, Color.ttSky]
                                        : task.priority.gradient,
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 6)
                .padding(.vertical, 14)
                .padding(.leading, 6)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.65), lineWidth: 1)
        )
        .shadow(color: Color.ttInk.opacity(0.20), radius: 14, x: 0, y: 8)
        .opacity(1)
    }

    private func chip(_ text: String, icon: String, colour: Color) -> some View {
        Label(text, systemImage: icon)
            .font(.footnote.weight(.bold))
            .foregroundStyle(Color.ttInk)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(colour.opacity(0.34), in: Capsule())
            .overlay(Capsule().strokeBorder(colour.opacity(0.65), lineWidth: 1))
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
    @FocusState private var titleFocused: Bool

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

    private var isNew: Bool { initial.title.isEmpty }

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackground(colours: list.gradient)

                Form {
                    Section {
                        editorHeader
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    }

                    Section {
                        TextField("What needs doing?", text: $title)
                            .font(.body.weight(.semibold))
                            .focused($titleFocused)
                            .submitLabel(.done)
                        TextField("Notes (optional)", text: $notes, axis: .vertical)
                            .lineLimit(3...6)
                    } header: {
                        sectionHeader("Task", icon: "checkmark.circle.fill", colour: list.tint)
                    }

                    Section {
                        Picker("List", selection: $list) {
                            ForEach(TaskList.allCases) { option in
                                Label(option.rawValue, systemImage: option.icon).tag(option)
                            }
                        }
                        priorityPicker
                        TextField("Project", text: $project)
                        TextField("Tags, separated by commas", text: $tagsText)
                            .autocorrectionDisabled()
                    } header: {
                        sectionHeader("Organise", icon: "square.grid.2x2.fill", colour: Color.ttViolet)
                    }

                    Section {
                        Toggle("Set a due date", isOn: $hasDueDate.animation())
                            .tint(Color.ttMagenta)
                        if hasDueDate {
                            DatePicker("Due", selection: $dueDate, displayedComponents: .date)
                                .tint(Color.ttMagenta)
                        }
                    } header: {
                        sectionHeader("Due date", icon: "calendar", colour: Color.ttAmber)
                    }

                    Section {
                        Button {
                            save()
                        } label: {
                            Label(isNew ? "Add Task" : "Save Changes",
                                  systemImage: isNew ? "plus.circle.fill" : "checkmark.circle.fill")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                        }
                        .disabled(trimmedTitle.isEmpty)
                        .listRowBackground(
                            LinearGradient(colors: trimmedTitle.isEmpty
                                                ? [Color(hex: 0x64748B), Color(hex: 0x475569)]
                                                : list.gradient,
                                           startPoint: .leading, endPoint: .trailing)
                        )
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(isNew ? "New Task" : "Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.ttInk)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.bold)
                        .foregroundStyle(trimmedTitle.isEmpty ? Color.ttInk.opacity(0.55) : Color(hex: 0xA21CAF))
                        .disabled(trimmedTitle.isEmpty)
                }
            }
            .onAppear {
                if isNew { titleFocused = true }
            }
            .animation(.easeInOut(duration: 0.35), value: list)
        }
    }

    private var editorHeader: some View {
        HStack(spacing: 14) {
            Image(systemName: list.icon)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(
                    LinearGradient(colors: list.gradient,
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(.white.opacity(0.55), lineWidth: 1)
                )
                .shadow(color: list.tint.opacity(0.55), radius: 10, x: 0, y: 5)

            VStack(alignment: .leading, spacing: 3) {
                Text(isNew ? "New \(list.rawValue) task" : "Editing task")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(list.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .glassCard(cornerRadius: 22)
    }

    private func sectionHeader(_ title: String, icon: String, colour: Color) -> some View {
        Label(title, systemImage: icon)
            .font(.footnote.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.ttInk.opacity(0.92), in: Capsule())
            .overlay(Capsule().strokeBorder(colour, lineWidth: 1.5))
            .textCase(nil)
    }

    /// Colour-coded priority pills, replacing the plain segmented control.
    private var priorityPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Priority")
                .font(.subheadline)
                .foregroundStyle(Color.ttInk.opacity(0.80))
            HStack(spacing: 8) {
                ForEach(Priority.allCases) { option in
                    let selected = priority == option
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            priority = option
                        }
                    } label: {
                        Label(option.rawValue, systemImage: "flag.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(selected ? .white : Color.ttInk)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                selected
                                    ? AnyShapeStyle(LinearGradient(colors: option.gradient,
                                                                   startPoint: .leading,
                                                                   endPoint: .trailing))
                                    : AnyShapeStyle(option.tint.opacity(0.32)),
                                in: Capsule()
                            )
                            .overlay(
                                Capsule().strokeBorder(
                                    selected ? .white.opacity(0.55) : option.tint.opacity(0.35),
                                    lineWidth: 1
                                )
                            )
                            .shadow(color: selected ? option.tint.opacity(0.45) : .clear,
                                    radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(option.rawValue) priority")
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
        .padding(.vertical, 4)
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
