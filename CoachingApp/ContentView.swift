import SwiftUI

@main
struct CoachingAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @StateObject private var store = DataStore.shared

    var body: some View {
        TabView {
            DailyTrackerView()
                .tabItem { Label("Today", systemImage: "checkmark.circle.fill") }
            TrainingPlanView()
                .tabItem { Label("Training", systemImage: "dumbbell.fill") }
            ProgressTrackingView()
                .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }
            ProgressPhotosView()
                .tabItem { Label("Photos", systemImage: "camera.fill") }
            GoalsView()
                .tabItem { Label("Goals", systemImage: "target") }
            MacroCheatSheetView()
                .tabItem { Label("Nutrition", systemImage: "fork.knife") }
        }
        .accentColor(.blue)
        .environmentObject(store)
    }
}
