import SwiftUI

struct ProgressTrackingView: View {
    @EnvironmentObject var store: DataStore
    @State private var selectedLog: DailyLog? = nil

    var sortedLogs: [DailyLog] {
        store.logs.sorted { $0.date > $1.date }
    }

    var dateData: [(date: Date, weight: Double)] {
        store.logs
            .filter { $0.weight != nil }
            .sorted { $0.date < $1.date }
            .map { (date: $0.date, weight: $0.weight!) }
    }

    var totalChange: Double? {
        guard let first = dateData.first?.weight, let last = dateData.last?.weight else { return nil }
        return last - first
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {

                    // Stats row
                    HStack(spacing: 10) {
                        SummaryCard(title: "Start", value: "\(store.startWeight)kg", color: .secondary)
                        if let change = totalChange {
                            SummaryCard(
                                title: "Change",
                                value: "\(change >= 0 ? "+" : "")\(String(format: "%.1f", change))kg",
                                color: change <= 0 ? .green : .red
                            )
                        }
                        if let latest = dateData.last?.weight {
                            SummaryCard(title: "Current", value: "\(String(format: "%.1f", latest))kg", color: .blue)
                        }
                        SummaryCard(title: "Days", value: "\(store.totalDaysLogged)", color: .blue)
                    }

                    // Streak row
                    HStack(spacing: 10) {
                        SummaryCard(title: "🔥 Streak", value: "\(store.currentStreak) days", color: store.currentStreak > 0 ? .blue : .secondary)
                        SummaryCard(title: "🏆 Best", value: "\(store.longestStreak) days", color: .blue)
                    }

                    // Weight chart
                    if dateData.count > 1 {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Bodyweight Over Time", systemImage: "chart.line.uptrend.xyaxis")
                                .font(.headline).padding(.horizontal)
                            WeightLineChart(data: dateData)
                                .frame(height: 200).padding(.horizontal)
                        }
                        .padding(.vertical)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                    } else {
                        EmptyChartPlaceholder()
                    }

                    // Full log history
                    if !sortedLogs.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Label("All Logs", systemImage: "list.bullet.clipboard.fill")
                                    .font(.headline)
                                Spacer()
                                Text("\(sortedLogs.count) entries")
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            .padding()

                            ForEach(sortedLogs) { log in
                                LogDetailRow(log: log)
                                    .onTapGesture { selectedLog = selectedLog?.id == log.id ? nil : log }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            deleteLog(log)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                if selectedLog?.id == log.id {
                                    LogExpandedDetail(log: log, onDelete: { deleteLog(log) })
                                        .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                                Divider().padding(.leading)
                            }
                        }
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "doc.text").font(.system(size: 36)).foregroundColor(.blue.opacity(0.4))
                            Text("No logs yet. Start tracking daily to see your history here.")
                                .font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity).padding(40)
                        .background(Color(.secondarySystemBackground)).cornerRadius(12)
                    }
                }
                .padding()
            }
            .navigationTitle("Progress")
            .animation(.easeInOut(duration: 0.2), value: selectedLog?.id)
        }
    }

    func deleteLog(_ log: DailyLog) {
        if selectedLog?.id == log.id { selectedLog = nil }
        store.logs.removeAll { $0.id == log.id }
        store.save()
    }
}

// MARK: - Log Detail Row (compact, tappable)

struct LogDetailRow: View {
    let log: DailyLog

    var dateString: String {
        let f = DateFormatter(); f.dateFormat = "EEE d MMM yyyy"; return f.string(from: log.date)
    }

    var body: some View {
        HStack(spacing: 12) {
            // Date column
            VStack(alignment: .leading, spacing: 2) {
                Text(dateString).font(.subheadline).bold()
                if let session = log.trainingSession, !session.isEmpty {
                    Text(session).font(.caption).foregroundColor(.blue).lineLimit(1)
                }
            }
            Spacer()
            // Quick stats
            HStack(spacing: 14) {
                if let w = log.weight {
                    StatChip(value: "\(String(format: "%.1f", w))kg", icon: "scalemass.fill", color: .blue)
                }
                if let cals = log.calories {
                    StatChip(value: "\(Int(cals))kcal", icon: "flame.fill", color: .orange)
                }
                if let steps = log.steps {
                    StatChip(value: "\(steps)", icon: "figure.walk", color: .green)
                }
            }
            Image(systemName: "chevron.down").font(.caption2).foregroundColor(.secondary)
        }
        .padding(.horizontal).padding(.vertical, 10)
    }
}

// MARK: - Expanded log detail

struct LogExpandedDetail: View {
    let log: DailyLog
    var onDelete: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()

            // Macros
            if log.protein != nil || log.carbs != nil || log.fat != nil {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Macros", systemImage: "chart.pie.fill").font(.caption).bold().foregroundColor(.blue)
                    HStack(spacing: 10) {
                        if let p = log.protein { MacroChip(label: "Protein", value: "\(Int(p))g", color: .red) }
                        if let c = log.carbs { MacroChip(label: "Carbs", value: "\(Int(c))g", color: .blue) }
                        if let f = log.fat { MacroChip(label: "Fat", value: "\(Int(f))g", color: .yellow) }
                        if let cal = log.calories { MacroChip(label: "Cals", value: "\(Int(cal))", color: .orange) }
                    }
                }
            }

            // Activity
            if log.steps != nil || log.cardioMins != nil {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Activity", systemImage: "figure.walk").font(.caption).bold().foregroundColor(.blue)
                    HStack(spacing: 10) {
                        if let s = log.steps { MacroChip(label: "Steps", value: "\(s)", color: .green) }
                        if let c = log.cardioMins { MacroChip(label: "Cardio", value: "\(c) mins", color: .blue) }
                    }
                }
            }

            // Sleep & wellbeing
            if log.sleepHours != nil || log.stressLevel != nil || log.hungerRating != nil {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Sleep & Wellbeing", systemImage: "moon.zzz.fill").font(.caption).bold().foregroundColor(.blue)
                    HStack(spacing: 10) {
                        if let s = log.sleepHours { MacroChip(label: "Sleep", value: "\(s)hrs", color: .blue) }
                        if let sc = log.sleepScore { MacroChip(label: "Score", value: "\(sc)", color: .blue) }
                        if let st = log.stressLevel { MacroChip(label: "Stress", value: "\(st)/5", color: .red) }
                        if let h = log.hungerRating { MacroChip(label: "Hunger", value: "\(h)/5", color: .orange) }
                    }
                }
            }

            // Training performance
            if let perf = log.trainingPerformance, perf > 0 {
                HStack(spacing: 4) {
                    Label("Performance:", systemImage: "star.fill").font(.caption).bold().foregroundColor(.blue)
                    ForEach(1...5, id: \.self) { i in
                        Image(systemName: i <= Int(perf) ? "star.fill" : "star")
                            .font(.caption2).foregroundColor(.blue)
                    }
                }
            }

            // Notes
            if let notes = log.notes, !notes.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Label("Notes", systemImage: "note.text").font(.caption).bold().foregroundColor(.blue)
                    Text(notes).font(.caption).foregroundColor(.secondary)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.blue.opacity(0.06))
                        .cornerRadius(8)
                }
            }

            // Delete button
            if let onDelete = onDelete {
                Button(role: .destructive, action: onDelete) {
                    Label("Delete This Log", systemImage: "trash")
                        .font(.caption).bold()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.red.opacity(0.1))
                        .foregroundColor(.red)
                        .cornerRadius(8)
                }
            }
        }
        .padding(.horizontal).padding(.bottom, 12)
        .background(Color.blue.opacity(0.04))
    }
}

// MARK: - Subviews

struct StatChip: View {
    let value: String; let icon: String; let color: Color
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon).font(.system(size: 9)).foregroundColor(color)
            Text(value).font(.system(size: 11)).bold()
        }
    }
}

struct MacroChip: View {
    let label: String; let value: String; let color: Color
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.caption).bold().foregroundColor(color)
            Text(label).font(.system(size: 9)).foregroundColor(.secondary)
        }
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(color.opacity(0.1)).cornerRadius(8)
    }
}

struct EmptyChartPlaceholder: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 40)).foregroundColor(.blue.opacity(0.4))
            Text("Log your weight daily to see your progress chart.")
                .font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(40)
        .background(Color(.secondarySystemBackground)).cornerRadius(12)
    }
}

struct WeightLineChart: View {
    let data: [(date: Date, weight: Double)]
    var minWeight: Double { (data.map { $0.weight }.min() ?? 70) - 1 }
    var maxWeight: Double { (data.map { $0.weight }.max() ?? 80) + 1 }

    var dateLabel: (Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM"
        return { f.string(from: $0) }
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width; let h = geo.size.height; let range = maxWeight - minWeight
            ZStack {
                // Grid lines
                ForEach(0..<5) { i in
                    let y = h * CGFloat(i) / 4
                    let weight = maxWeight - (range * Double(i) / 4)
                    Path { p in p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: w, y: y)) }
                        .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
                    Text("\(String(format: "%.1f", weight))").font(.system(size: 9))
                        .foregroundColor(.secondary).position(x: 22, y: y)
                }
                if data.count > 1 {
                    // Gradient fill
                    Path { path in
                        for (i, point) in data.enumerated() {
                            let x = w * CGFloat(i) / CGFloat(data.count - 1)
                            let y = h * CGFloat(1 - (point.weight - minWeight) / range)
                            if i == 0 { path.move(to: CGPoint(x: x, y: h)); path.addLine(to: CGPoint(x: x, y: y)) }
                            else { path.addLine(to: CGPoint(x: x, y: y)) }
                        }
                        path.addLine(to: CGPoint(x: w, y: h))
                        path.closeSubpath()
                    }
                    .fill(LinearGradient(colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.0)], startPoint: .top, endPoint: .bottom))

                    // Line
                    Path { path in
                        for (i, point) in data.enumerated() {
                            let x = w * CGFloat(i) / CGFloat(data.count - 1)
                            let y = h * CGFloat(1 - (point.weight - minWeight) / range)
                            if i == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
                        }
                    }.stroke(Color.blue, lineWidth: 2.5)

                    // Dots + date labels at first, last and every 5th
                    ForEach(Array(data.enumerated()), id: \.offset) { i, point in
                        let x = w * CGFloat(i) / CGFloat(data.count - 1)
                        let y = h * CGFloat(1 - (point.weight - minWeight) / range)
                        Circle().fill(Color.blue).frame(width: 8, height: 8).position(x: x, y: y)
                        if i == 0 || i == data.count - 1 || i % 5 == 0 {
                            Text(dateLabel(point.date))
                                .font(.system(size: 8)).foregroundColor(.secondary)
                                .position(x: x, y: h - 10)
                        }
                    }
                } else if data.count == 1 {
                    // Single point
                    let x = w / 2
                    let y = h / 2
                    Circle().fill(Color.blue).frame(width: 10, height: 10).position(x: x, y: y)
                    Text("\(String(format: "%.1f", data[0].weight))kg")
                        .font(.caption).foregroundColor(.blue).position(x: x, y: y - 16)
                }
            }
        }
    }
}

struct SummaryCard: View {
    let title: String; let value: String; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.subheadline).bold().foregroundColor(color).minimumScaleFactor(0.7)
            Text(title).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(Color(.secondarySystemBackground)).cornerRadius(10)
    }
}
