import SwiftUI

struct GoalsView: View {
    @EnvironmentObject var store: DataStore

    var threeMonthGoals: [Goal] { store.goals.filter { $0.timeframe == .threeMonths } }
    var yearGoals: [Goal] { store.goals.filter { $0.timeframe == .oneYear } }

    @State private var showingAddGoal = false
    @State private var newGoalTimeframe: GoalTimeframe = .threeMonths

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {

                    // SMART explainer
                    HStack(spacing: 0) {
                        ForEach([("S", "Specific"), ("M", "Measurable"), ("A", "Achievable"), ("R", "Relevant"), ("T", "Time-Bound")], id: \.0) { letter, word in
                            VStack(spacing: 2) {
                                Text(letter)
                                    .font(.title3).bold()
                                    .foregroundColor(.blue)
                                Text(word)
                                    .font(.system(size: 8))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)

                    // 3 Month Goals
                    SectionHeader(title: "3 Month Goals", icon: "calendar.badge.clock")
                    ForEach(threeMonthGoals) { goal in
                        EditableGoalCard(goal: goal)
                    }
                    AddGoalButton(label: "Add 3-Month Goal") {
                        newGoalTimeframe = .threeMonths
                        showingAddGoal = true
                    }

                    // 1 Year Goals
                    SectionHeader(title: "1 Year Goals", icon: "star.circle.fill")
                    ForEach(yearGoals) { goal in
                        EditableGoalCard(goal: goal)
                    }
                    AddGoalButton(label: "Add 1-Year Goal") {
                        newGoalTimeframe = .oneYear
                        showingAddGoal = true
                    }

                    // Motivational quote
                    VStack(spacing: 6) {
                        Image(systemName: "quote.bubble.fill")
                            .foregroundColor(.blue.opacity(0.6))
                        Text("The only thing more painful than failing is wondering what could have been.")
                            .font(.subheadline)
                            .italic()
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue.opacity(0.08))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("My Goals")
            .sheet(isPresented: $showingAddGoal) {
                GoalEditSheet(goal: Goal(title: "", reason: "", keyActions: "", avoid: "", timeframe: newGoalTimeframe), isNew: true)
                    .environmentObject(store)
            }
        }
    }
}

// MARK: - Editable Goal Card

struct EditableGoalCard: View {
    @EnvironmentObject var store: DataStore
    let goal: Goal
    @State private var showingEdit = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.blue)
                Text(goal.title.isEmpty ? "Untitled Goal" : goal.title)
                    .font(.headline)
                Spacer()
                Button(action: { showingEdit = true }) {
                    Image(systemName: "pencil.circle.fill")
                        .foregroundColor(.blue)
                        .font(.title3)
                }
            }

            if !goal.reason.isEmpty {
                GoalRow(icon: "heart.fill", label: "Why", text: goal.reason, color: .red)
            }
            if !goal.keyActions.isEmpty {
                GoalRow(icon: "bolt.fill", label: "Key Actions", text: goal.keyActions, color: .blue)
            }
            if !goal.avoid.isEmpty {
                GoalRow(icon: "xmark.circle.fill", label: "Avoid", text: goal.avoid, color: .red)
            }

            if goal.reason.isEmpty && goal.keyActions.isEmpty && goal.avoid.isEmpty {
                Text("Tap the pencil to fill in this goal.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.blue.opacity(0.25), lineWidth: 1))
        .sheet(isPresented: $showingEdit) {
            GoalEditSheet(goal: goal, isNew: false)
                .environmentObject(store)
        }
    }
}

// MARK: - Goal Edit Sheet

struct GoalEditSheet: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    let isNew: Bool

    @State private var title: String
    @State private var reason: String
    @State private var keyActions: String
    @State private var avoid: String
    @State private var timeframe: GoalTimeframe

    private let goalID: UUID

    init(goal: Goal, isNew: Bool) {
        self.isNew = isNew
        self.goalID = goal.id
        _title = State(initialValue: goal.title)
        _reason = State(initialValue: goal.reason)
        _keyActions = State(initialValue: goal.keyActions)
        _avoid = State(initialValue: goal.avoid)
        _timeframe = State(initialValue: goal.timeframe)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {

                    GoalTextField(icon: "checkmark.seal.fill", label: "Goal Title", placeholder: "e.g. Become leaner", text: $title, color: .blue)
                    GoalTextField(icon: "heart.fill", label: "Why do you want this?", placeholder: "e.g. I want to feel more confident", text: $reason, color: .red)
                    GoalTextEditor(icon: "bolt.fill", label: "Key Actions", placeholder: "What will you do to achieve this?", text: $keyActions, color: .blue)
                    GoalTextField(icon: "xmark.circle.fill", label: "What to Avoid", placeholder: "e.g. Alcohol, poor discipline", text: $avoid, color: .red)

                    if isNew {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Timeframe", systemImage: "calendar")
                                .font(.headline)
                            Picker("Timeframe", selection: $timeframe) {
                                Text("3 Months").tag(GoalTimeframe.threeMonths)
                                Text("1 Year").tag(GoalTimeframe.oneYear)
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                    }

                    if !isNew {
                        Button(role: .destructive) {
                            store.goals.removeAll { $0.id == goalID }
                            store.save()
                            dismiss()
                        } label: {
                            Label("Delete Goal", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(isNew ? "New Goal" : "Edit Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveGoal() }
                        .bold()
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    func saveGoal() {
        if isNew {
            let newGoal = Goal(id: goalID, title: title, reason: reason, keyActions: keyActions, avoid: avoid, timeframe: timeframe)
            store.goals.append(newGoal)
        } else {
            if let idx = store.goals.firstIndex(where: { $0.id == goalID }) {
                store.goals[idx] = Goal(id: goalID, title: title, reason: reason, keyActions: keyActions, avoid: avoid, timeframe: timeframe)
            }
        }
        store.save()
        dismiss()
    }
}

// MARK: - Subviews

struct GoalTextField: View {
    let icon: String
    let label: String
    let placeholder: String
    @Binding var text: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon)
                .font(.headline)
                .foregroundColor(color)
            TextField(placeholder, text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct GoalTextEditor: View {
    let icon: String
    let label: String
    let placeholder: String
    @Binding var text: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon)
                .font(.headline)
                .foregroundColor(color)
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.secondary.opacity(0.6))
                        .padding(8)
                }
                TextEditor(text: $text)
                    .frame(minHeight: 80)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3)))
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct AddGoalButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text(label)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue.opacity(0.1))
            .foregroundColor(.blue)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.blue.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [6])))
        }
    }
}

struct GoalRow: View {
    let icon: String
    let label: String
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.caption)
                .frame(width: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption).bold().foregroundColor(.secondary)
                Text(text).font(.subheadline)
            }
        }
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon).foregroundColor(.blue)
            Text(title).font(.title3).bold()
            Spacer()
        }
    }
}
