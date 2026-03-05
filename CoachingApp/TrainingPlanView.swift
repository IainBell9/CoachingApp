import SwiftUI

struct TrainingPlanView: View {
    @EnvironmentObject var store: DataStore
    @State private var showingAddSession = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 8) {
                        Text("The Aesthetic Physique Plan")
                            .font(.title3).bold()
                        Text("High Intensity · Low Volume · Train to Failure")
                            .font(.subheadline).foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.15))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            TrainingPill(icon: "3.circle.fill", text: "3-1-1 Tempo")
                            TrainingPill(icon: "timer", text: "2–3 min rest")
                            TrainingPill(icon: "exclamationmark.circle.fill", text: "Train to failure")
                            TrainingPill(icon: "arrow.up.circle.fill", text: "Progressive overload")
                        }
                        .padding()
                    }

                    VStack(spacing: 16) {
                        ForEach($store.sessions) { $session in
                            SessionCard(session: $session)
                        }

                        // Add new session
                        Button(action: { showingAddSession = true }) {
                            HStack {
                                Image(systemName: "plus.circle.fill").foregroundColor(.blue)
                                Text("Add New Session").foregroundColor(.blue).bold()
                            }
                            .frame(maxWidth: .infinity).padding()
                            .background(Color.blue.opacity(0.1)).cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.blue.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [6])))
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Training Plan")
            .sheet(isPresented: $showingAddSession) {
                SessionEditSheet()
                    .environmentObject(store)
            }
        }
    }
}

// MARK: - Session Card

struct SessionCard: View {
    @EnvironmentObject var store: DataStore
    @Binding var session: TrainingSession
    @State private var isExpanded = true
    @State private var isEditing = false
    @State private var showingAddExercise = false
    @State private var showingEditSession = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header row
            HStack {
                Button(action: { withAnimation { isExpanded.toggle() } }) {
                    HStack {
                        Text(session.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .foregroundColor(.blue)
                    }
                }
                .padding()
                Button(action: { showingEditSession = true }) {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.blue.opacity(0.7))
                        .padding(.trailing)
                }

                // Reorder toggle
                if isExpanded {
                    Button(action: { withAnimation { isEditing.toggle() } }) {
                        Text(isEditing ? "Done" : "Reorder")
                            .font(.caption).bold()
                            .foregroundColor(isEditing ? .green : .blue)
                            .padding(.trailing)
                    }
                }
            }
            .background(Color.blue.opacity(0.1))

            if isExpanded {
                // Use List for built-in drag-to-reorder
                List {
                    ForEach(Array(session.exercises.enumerated()), id: \.element.id) { idx, exercise in
                        ExerciseRow(number: idx + 1, exercise: exercise, sessionID: session.id)
                            .listRowBackground(Color(.secondarySystemBackground))
                            .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                    }
                    .onMove { from, to in
                        guard let sIdx = store.sessions.firstIndex(where: { $0.id == session.id }) else { return }
                        store.sessions[sIdx].exercises.move(fromOffsets: from, toOffset: to)
                        store.save()
                    }
                    .onDelete { offsets in
                        guard let sIdx = store.sessions.firstIndex(where: { $0.id == session.id }) else { return }
                        store.sessions[sIdx].exercises.remove(atOffsets: offsets)
                        store.save()
                    }
                }
                .listStyle(.plain)
                .environment(\.editMode, .constant(isEditing ? .active : .inactive))
                .frame(height: CGFloat(session.exercises.count) * 70 + 50)
                .background(Color(.secondarySystemBackground))

                // Add exercise button
                Button(action: { showingAddExercise = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill").foregroundColor(.blue)
                        Text("Add Exercise").foregroundColor(.blue)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                }
            }
        }
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.blue.opacity(0.3), lineWidth: 1))
        .sheet(isPresented: $showingAddExercise) {
            ExerciseEditSheet(exercise: Exercise(name: "", setsReps: "", notes: "", cues: ""), sessionID: session.id, isNew: true)
                .environmentObject(store)
        }
        .sheet(isPresented: $showingEditSession) {
            SessionNameEditSheet(session: session)
                .environmentObject(store)
        }
    }
}

// MARK: - Exercise Row

struct ExerciseRow: View {
    @EnvironmentObject var store: DataStore
    let number: Int
    let exercise: Exercise
    let sessionID: UUID
    @State private var showCues = false
    @State private var showingEdit = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Text("\(number)")
                    .font(.caption).bold()
                    .frame(width: 22, height: 22)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name)
                        .font(.subheadline).bold()
                    HStack(spacing: 8) {
                        Label(exercise.setsReps.isEmpty ? "Sets/Reps" : exercise.setsReps, systemImage: "repeat")
                            .font(.caption).foregroundColor(.blue)
                        if !exercise.notes.isEmpty {
                            Text("· \(exercise.notes)")
                                .font(.caption).foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                }

                Spacer()

                HStack(spacing: 12) {
                    if !exercise.cues.isEmpty {
                        Button(action: { withAnimation { showCues.toggle() } }) {
                            Image(systemName: showCues ? "info.circle.fill" : "info.circle")
                                .foregroundColor(.secondary)
                        }
                    }
                    Button(action: { showingEdit = true }) {
                        Image(systemName: "pencil.circle.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)

            if showCues && !exercise.cues.isEmpty {
                Text(exercise.cues)
                    .font(.caption).foregroundColor(.secondary)
                    .padding(.horizontal).padding(.bottom, 10).padding(.leading, 34)
                    .transition(.opacity)
            }
        }
        .sheet(isPresented: $showingEdit) {
            ExerciseEditSheet(exercise: exercise, sessionID: sessionID, isNew: false)
                .environmentObject(store)
        }
    }
}

// MARK: - Exercise Edit Sheet

struct ExerciseEditSheet: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    let sessionID: UUID
    let isNew: Bool

    @State private var name: String
    @State private var setsReps: String
    @State private var notes: String
    @State private var cues: String
    private let exerciseID: UUID

    init(exercise: Exercise, sessionID: UUID, isNew: Bool) {
        self.sessionID = sessionID
        self.isNew = isNew
        self.exerciseID = exercise.id
        _name = State(initialValue: exercise.name)
        _setsReps = State(initialValue: exercise.setsReps)
        _notes = State(initialValue: exercise.notes)
        _cues = State(initialValue: exercise.cues)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    ExerciseField(icon: "dumbbell.fill", label: "Exercise Name", placeholder: "e.g. Incline DB Chest Press", text: $name, color: .blue)
                    ExerciseField(icon: "repeat", label: "Sets / Reps", placeholder: "e.g. 6-8, 12-15", text: $setsReps, color: .blue)
                    ExerciseFieldEditor(icon: "note.text", label: "Notes", placeholder: "e.g. 35kg for 7 | 27.5kg for 15", text: $notes, color: .secondary)
                    ExerciseFieldEditor(icon: "info.circle.fill", label: "Form Cues", placeholder: "e.g. 3-second eccentric. Drive through the chest.", text: $cues, color: .blue)

                    if !isNew {
                        Button(role: .destructive) {
                            store.deleteExercise(id: exerciseID, inSession: sessionID)
                            dismiss()
                        } label: {
                            Label("Delete Exercise", systemImage: "trash")
                                .frame(maxWidth: .infinity).padding()
                                .background(Color.red.opacity(0.1)).foregroundColor(.red)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(isNew ? "New Exercise" : "Edit Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let ex = Exercise(id: exerciseID, name: name, setsReps: setsReps, notes: notes, cues: cues)
                        if isNew { store.addExercise(ex, toSession: sessionID) }
                        else { store.updateExercise(ex, inSession: sessionID) }
                        dismiss()
                    }
                    .bold()
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Subviews

struct ExerciseField: View {
    let icon: String; let label: String; let placeholder: String
    @Binding var text: String; let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon).font(.headline).foregroundColor(color)
            TextField(placeholder, text: $text).textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding().background(Color(.secondarySystemBackground)).cornerRadius(12)
    }
}

struct ExerciseFieldEditor: View {
    let icon: String; let label: String; let placeholder: String
    @Binding var text: String; let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon).font(.headline).foregroundColor(color)
            ZStack(alignment: .topLeading) {
                if text.isEmpty { Text(placeholder).foregroundColor(.secondary.opacity(0.6)).padding(8) }
                TextEditor(text: $text).frame(minHeight: 70)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3)))
            }
        }
        .padding().background(Color(.secondarySystemBackground)).cornerRadius(12)
    }
}

struct TrainingPill: View {
    let icon: String; let text: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon).foregroundColor(.blue)
            Text(text).font(.caption).bold()
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(Color(.secondarySystemBackground)).cornerRadius(20)
    }
}

// MARK: - Session Edit Sheet (Add new session from scratch)

struct SessionEditSheet: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss
    @State private var sessionName: String = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Session Name", systemImage: "dumbbell.fill")
                        .font(.headline).foregroundColor(.blue)
                    TextField("e.g. Session 7: Arms / Biceps", text: $sessionName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    Text("You can add exercises to this session after creating it.")
                        .font(.caption).foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)

                Spacer()
            }
            .padding()
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let session = TrainingSession(name: sessionName, exercises: [])
                        store.sessions.append(session)
                        store.save()
                        dismiss()
                    }
                    .bold()
                    .disabled(sessionName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Session Name Edit / Delete Sheet

struct SessionNameEditSheet: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss
    let session: TrainingSession
    @State private var name: String = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Session Name", systemImage: "dumbbell.fill")
                        .font(.headline).foregroundColor(.blue)
                    TextField("Session name", text: $name)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)

                Button(role: .destructive) {
                    store.sessions.removeAll { $0.id == session.id }
                    store.save()
                    dismiss()
                } label: {
                    Label("Delete Session", systemImage: "trash")
                        .frame(maxWidth: .infinity).padding()
                        .background(Color.red.opacity(0.1)).foregroundColor(.red)
                        .cornerRadius(12)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Edit Session")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { name = session.name }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let idx = store.sessions.firstIndex(where: { $0.id == session.id }) {
                            store.sessions[idx].name = name
                            store.save()
                        }
                        dismiss()
                    }
                    .bold()
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
