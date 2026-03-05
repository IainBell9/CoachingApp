import SwiftUI

struct DailyTrackerView: View {
    @EnvironmentObject var store: DataStore

    @State private var selectedDate: Date = Date()
    @State private var showDatePicker: Bool = false
    @State private var loadedDateKey: String = ""

    // Field state — these are the source of truth, loaded from DayFields
    @State private var weightText: String = ""
    @State private var stepsText: String = ""
    @State private var cardioText: String = ""
    @State private var proteinText: String = ""
    @State private var carbsText: String = ""
    @State private var fatText: String = ""
    @State private var sleepHoursText: String = ""
    @State private var sleepScoreText: String = ""
    @State private var trainingSession: String = ""
    @State private var trainingPerf: Int = 0
    @State private var stressLevel: Int = 3
    @State private var hungerRating: Int = 3
    @State private var notes: String = ""

    @State private var savedFields: Set<String> = []
    @FocusState private var weightFocused: Bool

    var isToday: Bool { Calendar.current.isDateInToday(selectedDate) }

    var dateString: String {
        let f = DateFormatter(); f.dateFormat = "EEEE, d MMMM yyyy"
        return f.string(from: selectedDate)
    }

    var estimatedCals: Double? {
        guard let p = Double(proteinText), let c = Double(carbsText), let f = Double(fatText) else { return nil }
        return (p * 4) + (c * 4) + (f * 9)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {

                    // MARK: Header
                    VStack(spacing: 10) {
                        Button(action: { withAnimation { showDatePicker.toggle() } }) {
                            HStack(spacing: 6) {
                                Image(systemName: "calendar").foregroundColor(.blue)
                                Text(isToday ? "Today — " + dateString : dateString)
                                    .font(.subheadline).bold()
                                    .foregroundColor(isToday ? .primary : .blue)
                                Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                                    .font(.caption).foregroundColor(.secondary)
                            }
                        }

                        if showDatePicker {
                            DatePicker("Select Date", selection: $selectedDate, in: ...Date(), displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .accentColor(.blue)
                                .onChange(of: selectedDate) {
                                    showDatePicker = false
                                    switchToDate(selectedDate)
                                }
                        }

                        if !isToday {
                            HStack(spacing: 6) {
                                Image(systemName: "clock.arrow.circlepath").foregroundColor(.blue).font(.caption)
                                Text("Logging for a past date").font(.caption).foregroundColor(.blue)
                                Spacer()
                                Button("Go to Today") { selectedDate = Date(); switchToDate(Date()) }
                                    .font(.caption).bold().foregroundColor(.blue)
                            }
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(Color.blue.opacity(0.1)).cornerRadius(8)
                        }

                        HStack(spacing: 16) {
                            StreakBadge(value: store.currentStreak, label: "Day Streak", icon: "flame.fill", color: .blue)
                            StreakBadge(value: store.longestStreak, label: "Best Streak", icon: "trophy.fill", color: .blue)
                            StreakBadge(value: store.totalDaysLogged, label: "Days Logged", icon: "checkmark.seal.fill", color: .blue)
                        }

                        Text("Fields save automatically as you type")
                            .font(.caption).foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity).padding()
                    .background(Color(.secondarySystemBackground)).cornerRadius(12)

                    // MARK: Weight
                    AutoSaveCard(title: "Body Weight", icon: "scalemass.fill", saved: savedFields.contains("weight")) {
                        HStack {
                            TextField("e.g. 75.2", text: $weightText)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .focused($weightFocused)
                                .onChange(of: weightFocused) { if !weightFocused { saveFields("weight") } }
                            Text("kg").foregroundColor(.secondary)
                            if !weightText.isEmpty {
                                Button(action: { saveFields("weight") }) {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                }
                            }
                        }
                        if let w = Double(weightText) {
                            let diff = w - store.startWeight
                            HStack {
                                Text("Start: \(store.startWeight, specifier: "%.1f")kg").font(.caption).foregroundColor(.secondary)
                                Spacer()
                                Text("\(diff >= 0 ? "+" : "")\(diff, specifier: "%.1f")kg")
                                    .font(.caption).bold().foregroundColor(diff <= 0 ? .green : .red)
                            }
                        }
                    }

                    // MARK: Activity
                    AutoSaveCard(title: "Activity", icon: "figure.walk", saved: savedFields.contains("steps")) {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Steps").font(.caption).foregroundColor(.secondary)
                                HStack {
                                    TextField("10000", text: $stepsText)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .onChange(of: stepsText) { saveFields("steps") }
                                    if !stepsText.isEmpty {
                                        Button(action: { saveFields("steps") }) {
                                            Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                        }
                                    }
                                }
                                if let steps = Int(stepsText) {
                                    ProgressBar(value: Double(steps), total: 10000, color: .blue)
                                    Text("\(steps) / 10,000").font(.caption2).foregroundColor(.secondary)
                                }
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Cardio (mins)").font(.caption).foregroundColor(.secondary)
                                HStack {
                                    TextField("0", text: $cardioText)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .onChange(of: cardioText) { saveFields("steps") }
                                    if !cardioText.isEmpty {
                                        Button(action: { saveFields("steps") }) {
                                            Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // MARK: Macros
                    AutoSaveCard(title: "Macros", icon: "chart.pie.fill", saved: savedFields.contains("macros")) {
                        VStack(spacing: 10) {
                            HStack(spacing: 8) {
                                MacroInputField(label: "Protein", unit: "g", target: WeeklyTargets.trainingProtein, text: $proteinText, color: .red)
                                    .onChange(of: proteinText) { saveFields("macros") }
                                MacroInputField(label: "Carbs", unit: "g", target: WeeklyTargets.trainingCarbs, text: $carbsText, color: .blue)
                                    .onChange(of: carbsText) { saveFields("macros") }
                                MacroInputField(label: "Fat", unit: "g", target: WeeklyTargets.trainingFat, text: $fatText, color: .yellow)
                                    .onChange(of: fatText) { saveFields("macros") }
                            }
                            if let cals = estimatedCals {
                                HStack {
                                    Text("Calories:").font(.subheadline).foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(Int(cals)) / \(Int(WeeklyTargets.trainingCals)) kcal")
                                        .font(.subheadline).bold()
                                        .foregroundColor(cals <= WeeklyTargets.trainingCals ? .green : .red)
                                }
                                ProgressBar(value: cals, total: WeeklyTargets.trainingCals, color: .blue)
                            }
                        }
                    }

                    // MARK: Training
                    AutoSaveCard(title: "Training", icon: "dumbbell.fill", saved: savedFields.contains("training")) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Session").font(.caption).foregroundColor(.secondary)
                            TextField("e.g. Chest / Triceps / Shoulders", text: $trainingSession)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .onChange(of: trainingSession) { saveFields("training") }
                            Text("Performance").font(.caption).foregroundColor(.secondary)
                            HStack {
                                ForEach(1...5, id: \.self) { i in
                                    Image(systemName: i <= trainingPerf ? "star.fill" : "star")
                                        .foregroundColor(.blue)
                                        .onTapGesture { trainingPerf = i; saveFields("training") }
                                }
                                Spacer()
                                if trainingPerf > 0 { Text(perfLabel(trainingPerf)).font(.caption).foregroundColor(.secondary) }
                            }
                        }
                    }

                    // MARK: Sleep & Wellbeing
                    AutoSaveCard(title: "Sleep & Wellbeing", icon: "moon.zzz.fill", saved: savedFields.contains("sleep")) {
                        VStack(spacing: 12) {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Sleep (hrs)").font(.caption).foregroundColor(.secondary)
                                    HStack {
                                        TextField("8.0", text: $sleepHoursText)
                                            .keyboardType(.decimalPad)
                                            .textFieldStyle(RoundedBorderTextFieldStyle())
                                            .onChange(of: sleepHoursText) { saveFields("sleep") }
                                        if !sleepHoursText.isEmpty {
                                            Button(action: { saveFields("sleep") }) {
                                                Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                            }
                                        }
                                    }
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Sleep Score").font(.caption).foregroundColor(.secondary)
                                    HStack {
                                        TextField("0-100", text: $sleepScoreText)
                                            .keyboardType(.numberPad)
                                            .textFieldStyle(RoundedBorderTextFieldStyle())
                                            .onChange(of: sleepScoreText) { saveFields("sleep") }
                                        if !sleepScoreText.isEmpty {
                                            Button(action: { saveFields("sleep") }) {
                                                Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                            }
                                        }
                                    }
                                }
                            }
                            RatingRow(label: "Stress Level", value: $stressLevel, low: "Low", high: "High", color: .red)
                                .onChange(of: stressLevel) { saveFields("sleep") }
                            RatingRow(label: "Hunger Rating", value: $hungerRating, low: "Low", high: "High", color: .blue)
                                .onChange(of: hungerRating) { saveFields("sleep") }
                        }
                    }

                    // MARK: Notes
                    AutoSaveCard(title: "Daily Notes", icon: "note.text", saved: savedFields.contains("notes")) {
                        ZStack(alignment: .topLeading) {
                            if notes.isEmpty {
                                Text("Add any notes for today...").foregroundColor(.secondary.opacity(0.6)).padding(8)
                            }
                            TextEditor(text: $notes)
                                .frame(minHeight: 80)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3)))
                                .onChange(of: notes) {
                                    SaveDebouncer.shared.perform(after: 1.0) { saveFields("notes") }
                                }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Daily Tracker")
            .onAppear {
                let key = DataStore.dateKey(Date())
                if loadedDateKey != key {
                    selectedDate = Date()
                    switchToDate(Date())
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { weightFocused = false; hideKeyboard() }
                        .bold().foregroundColor(.blue)
                }
            }
        }
    }

    // MARK: - Switch date — load fields for that day

    func switchToDate(_ date: Date) {
        loadedDateKey = DataStore.dateKey(date)
        let f = store.fields(for: date)
        weightText      = f.weight
        stepsText       = f.steps
        cardioText      = f.cardio
        proteinText     = f.protein
        carbsText       = f.carbs
        fatText         = f.fat
        sleepHoursText  = f.sleepHours
        sleepScoreText  = f.sleepScore
        trainingSession = f.trainingSession
        trainingPerf    = f.trainingPerf
        stressLevel     = f.stressLevel
        hungerRating    = f.hungerRating
        notes           = f.notes

        // Mark which sections have data
        savedFields = []
        if !f.weight.isEmpty                        { savedFields.insert("weight") }
        if !f.steps.isEmpty || !f.cardio.isEmpty    { savedFields.insert("steps") }
        if !f.protein.isEmpty                       { savedFields.insert("macros") }
        if !f.trainingSession.isEmpty || f.trainingPerf > 0 { savedFields.insert("training") }
        if !f.sleepHours.isEmpty                    { savedFields.insert("sleep") }
        if !f.notes.isEmpty                         { savedFields.insert("notes") }
    }

    // MARK: - Save fields + sync log

    func saveFields(_ section: String) {
        savedFields.insert(section)

        // Save field values for this day
        var f = DayFields(dateKey: loadedDateKey)
        f.weight          = weightText
        f.steps           = stepsText
        f.cardio          = cardioText
        f.protein         = proteinText
        f.carbs           = carbsText
        f.fat             = fatText
        f.sleepHours      = sleepHoursText
        f.sleepScore      = sleepScoreText
        f.trainingSession = trainingSession
        f.trainingPerf    = trainingPerf
        f.stressLevel     = stressLevel
        f.hungerRating    = hungerRating
        f.notes           = notes
        store.saveFields(f)

        // Also sync to the log so Progress tab stays up to date
        var log = store.logs.first(where: {
            Calendar.current.isDate($0.date, inSameDayAs: selectedDate)
        }) ?? DailyLog(date: selectedDate, week: store.weekNumber(for: selectedDate))

        log.weight           = Double(weightText)
        log.steps            = Int(stepsText)
        log.cardioMins       = Int(cardioText)
        log.protein          = Double(proteinText)
        log.carbs            = Double(carbsText)
        log.fat              = Double(fatText)
        log.sleepHours       = Double(sleepHoursText)
        log.sleepScore       = Int(sleepScoreText)
        log.trainingSession  = trainingSession.isEmpty ? nil : trainingSession
        log.trainingPerformance = trainingPerf > 0 ? Double(trainingPerf) : nil
        log.stressLevel      = stressLevel
        log.hungerRating     = hungerRating
        log.notes            = notes.isEmpty ? nil : notes
        store.addOrUpdateLog(log)
    }

    func perfLabel(_ v: Int) -> String {
        switch v { case 1: return "Poor" case 2: return "Below Avg" case 3: return "Average" case 4: return "Good" case 5: return "Excellent" default: return "" }
    }
}

// MARK: - Macro Input Field

struct MacroInputField: View {
    let label: String; let unit: String; let target: Double
    @Binding var text: String; let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundColor(.secondary)
            HStack(spacing: 2) {
                TextField("\(Int(target))", text: $text)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Text(unit).font(.caption).foregroundColor(.secondary)
            }
            if let val = Double(text), val > 0 {
                let pct = val / target
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4).fill(Color.secondary.opacity(0.2)).frame(height: 6)
                        RoundedRectangle(cornerRadius: 4).fill(pct > 1 ? Color.red : color)
                            .frame(width: min(geo.size.width * pct, geo.size.width), height: 6)
                    }
                }.frame(height: 6)
                Text("\(Int(val))/\(Int(target))g").font(.system(size: 9)).foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Shared UI Components

struct AutoSaveCard<Content: View>: View {
    let title: String; let icon: String; let saved: Bool; let content: Content
    init(title: String, icon: String, saved: Bool, @ViewBuilder content: () -> Content) {
        self.title = title; self.icon = icon; self.saved = saved; self.content = content()
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon).foregroundColor(.blue)
                Text(title).font(.headline)
                Spacer()
                if saved {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                        Text("Saved").font(.caption).foregroundColor(.green)
                    }
                }
            }
            content
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(saved ? Color.green.opacity(0.4) : Color.clear, lineWidth: 1.5))
    }
}

struct StreakBadge: View {
    let value: Int; let label: String; let icon: String; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundColor(color).font(.title3)
            Text("\(value)").font(.title2).bold().foregroundColor(color)
            Text(label).font(.system(size: 10)).foregroundColor(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(color.opacity(0.1)).cornerRadius(10)
    }
}

struct ProgressBar: View {
    let value: Double; let total: Double; let color: Color
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4).fill(Color.secondary.opacity(0.2)).frame(height: 8)
                RoundedRectangle(cornerRadius: 4).fill(value >= total ? Color.green : color)
                    .frame(width: min(geo.size.width * (value / total), geo.size.width), height: 8)
            }
        }.frame(height: 8)
    }
}

struct RatingRow: View {
    let label: String; @Binding var value: Int; let low: String; let high: String; let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label).font(.caption).foregroundColor(.secondary)
                Spacer()
                Text("\(value)/5").font(.caption).bold()
            }
            HStack {
                Text(low).font(.system(size: 10)).foregroundColor(.secondary)
                HStack(spacing: 8) {
                    ForEach(1...5, id: \.self) { i in
                        Circle().fill(i <= value ? color : Color.secondary.opacity(0.3))
                            .frame(width: 28, height: 28)
                            .overlay(Text("\(i)").font(.system(size: 11)).foregroundColor(.white))
                            .onTapGesture { value = i }
                    }
                }
                Text(high).font(.system(size: 10)).foregroundColor(.secondary)
            }
        }
    }
}

class SaveDebouncer: NSObject {
    static let shared = SaveDebouncer()
    private var workItem: DispatchWorkItem?
    func perform(after delay: TimeInterval, action: @escaping () -> Void) {
        workItem?.cancel()
        let item = DispatchWorkItem(block: action)
        workItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }
}

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
