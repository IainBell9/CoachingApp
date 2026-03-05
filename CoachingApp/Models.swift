import Foundation
import SwiftUI
import Combine

// MARK: - Daily Log
struct DailyLog: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var week: Int
    var weight: Double?
    var steps: Int?
    var cardioMins: Int?
    var protein: Double?
    var carbs: Double?
    var fat: Double?
    var trainingSession: String?
    var trainingPerformance: Double?
    var sleepHours: Double?
    var sleepScore: Int?
    var stressLevel: Int?
    var hungerRating: Int?
    var notes: String?

    var calories: Double? {
        guard let p = protein, let c = carbs, let f = fat else { return nil }
        return (p * 4) + (c * 4) + (f * 9)
    }
}

// MARK: - Exercise
struct Exercise: Identifiable, Codable {
    var id: UUID
    var name: String
    var setsReps: String
    var notes: String
    var cues: String

    init(id: UUID = UUID(), name: String, setsReps: String, notes: String = "", cues: String = "") {
        self.id = id; self.name = name; self.setsReps = setsReps; self.notes = notes; self.cues = cues
    }
}

// MARK: - Training Session
struct TrainingSession: Identifiable, Codable {
    var id: UUID
    var name: String
    var exercises: [Exercise]

    init(id: UUID = UUID(), name: String, exercises: [Exercise]) {
        self.id = id; self.name = name; self.exercises = exercises
    }
}

// MARK: - Goal
struct Goal: Identifiable, Codable {
    var id: UUID
    var title: String
    var reason: String
    var keyActions: String
    var avoid: String
    var timeframe: GoalTimeframe

    init(id: UUID = UUID(), title: String, reason: String, keyActions: String, avoid: String, timeframe: GoalTimeframe) {
        self.id = id
        self.title = title
        self.reason = reason
        self.keyActions = keyActions
        self.avoid = avoid
        self.timeframe = timeframe
    }
}

enum GoalTimeframe: String, Codable {
    case threeMonths = "3 Months"
    case oneYear = "1 Year"
}

// MARK: - Targets
struct WeeklyTargets {
    static let trainingProtein: Double = 175
    static let trainingCarbs: Double = 200
    static let trainingFat: Double = 65
    static let trainingCals: Double = 2000
    static let restProtein: Double = 175
    static let restCarbs: Double = 200
    static let restFat: Double = 56
    static let dailySteps: Int = 10000
    static let weeklyCardioMins: Int = 60
}

// MARK: - Default Training Data
private let defaultSessions: [TrainingSession] = [
    TrainingSession(name: "Session 1: Chest (Upper Focus) / Triceps / Shoulders", exercises: [
        Exercise(name: "Machine Pec Dec Fly", setsReps: "8-15, 8-15", notes: "Pre-activation", cues: "Controlled reps, feel the stretch at the bottom, squeeze at the top."),
        Exercise(name: "Incline DB Chest Press", setsReps: "6-8, 12-15", notes: "35kg for 7, 27.5kg for 15", cues: "3-second eccentric. Drive through the chest. Don't lock out at the top."),
        Exercise(name: "Flat Machine Chest Press", setsReps: "6-8, 12-15", notes: "54 for 19, 68 for 7", cues: "Keep chest tall, shoulder blades pinned back. Full range of motion."),
        Exercise(name: "Machine Shoulder Press", setsReps: "6-8, 12-15, 12-15", notes: "36 for 16, 40 for 15, 36 for 10", cues: "Keep core braced. Full range of motion. Control the descent."),
        Exercise(name: "Standing Cable Chest Fly", setsReps: "6-8, 12-15", notes: "35 for 12, 25 for 15", cues: "Slight forward lean. Squeeze at the front. Feel the stretch at full extension."),
        Exercise(name: "Cable Rope Triceps Extension", setsReps: "6-8, 10-15, 10-15", notes: "42.5 for 20, 55 for 15, 45 for 9", cues: "Keep elbows pinned to sides. Full extension at the bottom. Squeeze the tricep."),
        Exercise(name: "DB Lateral Raises", setsReps: "10-15, 10-15, 10-15", notes: "15kg x3 sets of 15", cues: "Lead with elbows. Don't shrug. Control the descent slowly."),
    ]),
    TrainingSession(name: "Session 2: Lower (Anterior)", exercises: [
        Exercise(name: "Machine Leg Press", setsReps: "12-15", notes: "96.2kg", cues: "Warm-up set. Feet shoulder width, mid-low on platform. Drive through heels."),
        Exercise(name: "Barbell Back Squat", setsReps: "6-8, 12-15", notes: "80kg for 8, 60kg for 14", cues: "Abs braced, ribs down. Weight through heels. Knees track over toes."),
        Exercise(name: "Bulgarian Split Squats", setsReps: "6-8, 12-15", notes: "50kg Smith for 8", cues: "Keep hips square. Weight through front heel. 90 degrees at both knees at the bottom."),
        Exercise(name: "Machine Seated Leg Extension", setsReps: "6-8, 12-15, 12-15", notes: "93lbs for 20, 15", cues: "Contract quad hard at top. Slow controlled descent."),
        Exercise(name: "Machine Seated Leg Curl", setsReps: "6-8, 12-15", notes: "", cues: "Drive heels to glutes. Keep hips pressed down throughout."),
        Exercise(name: "Seated Calf Raises", setsReps: "12-15, 12-15, 12-15", notes: "", cues: "Full range of motion. Pause and squeeze at the top."),
        Exercise(name: "Lying Crunches", setsReps: "20-30, 20-30, 20-30", notes: "", cues: "Controlled. Don't pull on your neck. Focus on contracting the abs."),
    ]),
    TrainingSession(name: "Session 3: Upper", exercises: [
        Exercise(name: "Machine Pec Dec Fly", setsReps: "8-15, 8-15", notes: "Pre-activation", cues: "Controlled reps, feel the stretch at the bottom, squeeze at the top."),
        Exercise(name: "Flat BB Chest Press", setsReps: "6-8, 12-15", notes: "60kg for 15, 80kg for 6", cues: "Shoulder blades pinned back. Lower to chest. Drive through the chest not shoulders."),
        Exercise(name: "Wide-Grip Cable Row", setsReps: "6-8, 12-15", notes: "110 for 15, 130 for 8", cues: "Drive elbows back and wide. Squeeze shoulder blades together at the back."),
        Exercise(name: "Incline Machine Chest Press", setsReps: "6-8, 12-15", notes: "50kg for 15 x2", cues: "Keep chest tall. Full range of motion. 3-second eccentric."),
        Exercise(name: "D-Handle Single-Arm Lat Pulldown", setsReps: "6-8, 12-15", notes: "70lbs for 6-8 x3", cues: "Lean back slightly. Drive elbow to hip. Stretch fully at the top."),
        Exercise(name: "Weighted Dips", setsReps: "8-10, 12-15", notes: "Assisted, unweighted or weighted", cues: "Slight forward lean for chest focus. Full depth. Control the descent."),
        Exercise(name: "Chin Ups", setsReps: "8-10, 12-15", notes: "Assisted, unweighted or weighted", cues: "Full hang at the bottom. Drive elbows down to hips. Chin over bar."),
    ]),
    TrainingSession(name: "Session 4: Shoulders and Arms (SARMS)", exercises: [
        Exercise(name: "Machine Shoulder Press", setsReps: "6-8, 12-15", notes: "50 for 16, 70 for 6", cues: "Keep core braced. Full range of motion. Control the descent."),
        Exercise(name: "DB Lateral Raises", setsReps: "6-8, 12-15", notes: "12.5-15kg x2 sets", cues: "Lead with elbows. Don't shrug. Slow controlled descent."),
        Exercise(name: "EZ Bar Cable Curl", setsReps: "6-8, 12-15", notes: "30 for 15, 45 for 8 x2", cues: "Keep elbows pinned to sides. Supinate at the top. Full stretch at the bottom."),
        Exercise(name: "Overhead Cable Rope Triceps Extension", setsReps: "6-8, 12-15", notes: "45 for 20, 60 for 9", cues: "Keep elbows close to head. Full extension. Squeeze tricep at the bottom."),
        Exercise(name: "Single-Arm Cable Lateral Raises", setsReps: "8-10, 12-15", notes: "", cues: "Lead with elbow. Don't shrug. Control the descent."),
        Exercise(name: "Dual Low Cable Curl", setsReps: "8-10, 12-15", notes: "", cues: "Keep elbows pinned. Supinate at the top. Full stretch at the bottom."),
        Exercise(name: "Cable Crossover Triceps Extension", setsReps: "8-10, 12-15", notes: "", cues: "Keep elbows still. Full extension. Squeeze at the bottom."),
    ]),
    TrainingSession(name: "Session 5: Back", exercises: [
        Exercise(name: "Bodyweight Pull Ups", setsReps: "8-12, 8-12", notes: "Assisted if needed", cues: "Full hang at the bottom. Drive elbows down. Chin over bar."),
        Exercise(name: "Wide-Grip Lat Pulldown", setsReps: "6-8, 12-15", notes: "150lbs for 8, 130lbs for 12", cues: "Lean back slightly. Drive elbows down and wide. Stretch fully at the top."),
        Exercise(name: "Wide-Grip Cable Row", setsReps: "6-8, 12-15", notes: "130 for 12 x2", cues: "Drive elbows back and wide. Squeeze shoulder blades together at the back."),
        Exercise(name: "BB Row", setsReps: "6-8, 12-15", notes: "40kg for 8, 40kg for 15", cues: "Hinge at hips. Drive elbows back. Squeeze lats at the top."),
        Exercise(name: "Straight Arm Pull-Down", setsReps: "12-15, 12-15", notes: "55lbs for 15 x2", cues: "Keep arms straight. Drive the bar to your thighs. Feel the lat stretch at the top."),
        Exercise(name: "EZ Bar Cable Curl", setsReps: "6-8, 10-15, 10-15", notes: "", cues: "Keep elbows pinned. Supinate at the top. Full stretch at the bottom."),
    ]),
    TrainingSession(name: "Session 6: Lower (Posterior)", exercises: [
        Exercise(name: "45 Degree Leg Press (Hip Dominant)", setsReps: "6-8, 12-15", notes: "", cues: "Feet mid-high on platform. Push through heels. Drive hips forward and engage glutes at top."),
        Exercise(name: "Barbell Back Squat", setsReps: "6-8, 12-15", notes: "", cues: "Abs braced, ribs down. Weight through heels. Knees track over toes."),
        Exercise(name: "Machine Seated Leg Extension", setsReps: "6-8, 12-15", notes: "", cues: "Contract quad hard at top. Slow controlled descent."),
        Exercise(name: "Machine Seated Leg Curl", setsReps: "6-8, 12-15", notes: "", cues: "Drive heels to glutes. Keep hips pressed down throughout."),
        Exercise(name: "DB Romanian Deadlift", setsReps: "6-8, 12-15", notes: "", cues: "Push hips back. Keep back neutral. Chase the hamstring stretch. Drive hips forward at top."),
        Exercise(name: "Heel-Elevated Split Squat", setsReps: "6-8, 12-15", notes: "", cues: "Keep hips square. Weight through front heel. 90 degrees at both knees at the bottom."),
        Exercise(name: "Machine Standing Calf Raises", setsReps: "12-15, 12-15, 12-15", notes: "", cues: "Full range of motion. Pause and squeeze at the top."),
    ]),
]


// MARK: - Day Fields (persistent field values per date, independent of logs)
struct DayFields: Codable {
    var dateKey: String  // "yyyy-MM-dd"
    var weight: String = ""
    var steps: String = ""
    var cardio: String = ""
    var protein: String = ""
    var carbs: String = ""
    var fat: String = ""
    var sleepHours: String = ""
    var sleepScore: String = ""
    var trainingSession: String = ""
    var trainingPerf: Int = 0
    var stressLevel: Int = 3
    var hungerRating: Int = 3
    var notes: String = ""
}

// MARK: - Data Store
class DataStore: ObservableObject {
    @Published var logs: [DailyLog] = []
    @Published var goals: [Goal] = [
        Goal(title: "Become Leaner", reason: "I want to look better and be more confident", keyActions: "Stay on top of coaching, log every session, fill in the tracker every day and strive for progression in the gym.", avoid: "Alcohol", timeframe: .threeMonths),
        Goal(title: "Become Stronger", reason: "Consistently progressive overload in sessions", keyActions: "Stay on top of protein while cutting to ensure muscles recover well.", avoid: "Poor discipline", timeframe: .threeMonths),
        Goal(title: "Build Better Habits", reason: "", keyActions: "", avoid: "", timeframe: .threeMonths)
    ]
    @Published var sessions: [TrainingSession] = defaultSessions
    @Published var weeklyPhotos: [WeeklyPhotos] = []
    @Published var dayFields: [String: DayFields] = [:]

    let startWeight: Double = 76.6
    let startDate: Date = {
        var comps = DateComponents()
        comps.year = 2025; comps.month = 5; comps.day = 5
        return Calendar.current.date(from: comps) ?? Date()
    }()

    static let shared = DataStore()

    private let logsKey = "coaching_logs"
    private let goalsKey = "coaching_goals"
    private let sessionsKey = "coaching_sessions"
    private let photosKey = "coaching_photos"
    private let dayFieldsKey = "coaching_day_fields"

    init() { load() }

    func weekNumber(for date: Date) -> Int {
        let days = Calendar.current.dateComponents([.day], from: startDate, to: date).day ?? 0
        return max(1, (days / 7) + 1)
    }

    func weeklyAverageWeight(for week: Int) -> Double? {
        let weekLogs = logs.filter { $0.week == week && $0.weight != nil }
        guard !weekLogs.isEmpty else { return nil }
        return weekLogs.compactMap { $0.weight }.reduce(0, +) / Double(weekLogs.count)
    }

    func save() {
        if let data = try? JSONEncoder().encode(logs) { UserDefaults.standard.set(data, forKey: logsKey) }
        if let data = try? JSONEncoder().encode(goals) { UserDefaults.standard.set(data, forKey: goalsKey) }
        if let data = try? JSONEncoder().encode(sessions) { UserDefaults.standard.set(data, forKey: sessionsKey) }
        if let data = try? JSONEncoder().encode(weeklyPhotos) { UserDefaults.standard.set(data, forKey: photosKey) }
        if let data = try? JSONEncoder().encode(dayFields) { UserDefaults.standard.set(data, forKey: dayFieldsKey) }
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: logsKey),
           let decoded = try? JSONDecoder().decode([DailyLog].self, from: data) { logs = decoded }
        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([Goal].self, from: data) { goals = decoded }
        if let data = UserDefaults.standard.data(forKey: photosKey),
           let decoded = try? JSONDecoder().decode([WeeklyPhotos].self, from: data) { weeklyPhotos = decoded }
        if let data = UserDefaults.standard.data(forKey: dayFieldsKey),
           let decoded = try? JSONDecoder().decode([String: DayFields].self, from: data) { dayFields = decoded }
        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([TrainingSession].self, from: data) { sessions = decoded }
    }

    func logForToday() -> DailyLog? {
        let today = Calendar.current.startOfDay(for: Date())
        return logs.first { Calendar.current.startOfDay(for: $0.date) == today }
    }

    func addOrUpdateLog(_ log: DailyLog) {
        let calendar = Calendar.current
        // Match by id first, then fall back to same calendar day to prevent duplicates
        if let idx = logs.firstIndex(where: { $0.id == log.id }) {
            logs[idx] = log
        } else if let idx = logs.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: log.date) }) {
            logs[idx] = log
        } else {
            logs.append(log)
        }
        save()
    }

    func updateExercise(_ exercise: Exercise, inSession sessionID: UUID) {
        guard let sIdx = sessions.firstIndex(where: { $0.id == sessionID }),
              let eIdx = sessions[sIdx].exercises.firstIndex(where: { $0.id == exercise.id }) else { return }
        sessions[sIdx].exercises[eIdx] = exercise
        save()
    }

    func deleteExercise(id: UUID, inSession sessionID: UUID) {
        guard let sIdx = sessions.firstIndex(where: { $0.id == sessionID }) else { return }
        sessions[sIdx].exercises.removeAll { $0.id == id }
        save()
    }

    func addExercise(_ exercise: Exercise, toSession sessionID: UUID) {
        guard let sIdx = sessions.firstIndex(where: { $0.id == sessionID }) else { return }
        sessions[sIdx].exercises.append(exercise)
        save()
    }
}

// MARK: - Day Fields helpers
extension DataStore {
    static func dateKey(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f.string(from: date)
    }

    func fields(for date: Date) -> DayFields {
        dayFields[Self.dateKey(date)] ?? DayFields(dateKey: Self.dateKey(date))
    }

    func saveFields(_ fields: DayFields) {
        dayFields[fields.dateKey] = fields
        save()
    }
}

// MARK: - Streak calculation
extension DataStore {
    var currentStreak: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let loggedDays = Set(logs.map { calendar.startOfDay(for: $0.date) })
        var streak = 0
        var checking = today
        // If today isn't logged yet, start from yesterday
        if !loggedDays.contains(today) {
            checking = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        }
        while loggedDays.contains(checking) {
            streak += 1
            checking = calendar.date(byAdding: .day, value: -1, to: checking) ?? checking
        }
        return streak
    }

    var longestStreak: Int {
        let calendar = Calendar.current
        let sortedDays = Set(logs.map { calendar.startOfDay(for: $0.date) }).sorted()
        guard !sortedDays.isEmpty else { return 0 }
        var longest = 1, current = 1
        for i in 1..<sortedDays.count {
            let diff = calendar.dateComponents([.day], from: sortedDays[i-1], to: sortedDays[i]).day ?? 0
            if diff == 1 { current += 1; longest = max(longest, current) }
            else { current = 1 }
        }
        return longest
    }

    var totalDaysLogged: Int { Set(logs.map { Calendar.current.startOfDay(for: $0.date) }).count }
}

// MARK: - Photo week streak
extension DataStore {
    var nextPhotoWeek: Int {
        guard let latest = weeklyPhotos.max(by: { $0.date < $1.date }) else { return 1 }
        let daysSince = Calendar.current.dateComponents([.day], from: latest.date, to: Date()).day ?? 999
        // If more than 13 days have passed (missed a week), reset to 1
        if daysSince > 13 { return 1 }
        return latest.week + 1
    }
}
