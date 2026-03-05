import SwiftUI

struct MacroCheatSheetView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {

                    // Targets Card
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Your Macro Targets", systemImage: "target")
                            .font(.headline)

                        HStack(spacing: 8) {
                            MacroTargetCard(label: "Protein", value: "175g", sub: "training", color: .red)
                            MacroTargetCard(label: "Carbs", value: "200g", sub: "training", color: .blue)
                            MacroTargetCard(label: "Fat", value: "65g", sub: "training", color: .yellow)
                            MacroTargetCard(label: "Cals", value: "2000", sub: "training", color: .green)
                        }

                        Divider()

                        HStack(spacing: 8) {
                            MacroTargetCard(label: "Protein", value: "175g", sub: "rest day", color: .red)
                            MacroTargetCard(label: "Carbs", value: "200g", sub: "rest day", color: .blue)
                            MacroTargetCard(label: "Fat", value: "56g", sub: "rest day", color: .yellow)
                            MacroTargetCard(label: "Steps", value: "10k", sub: "daily", color: .blue)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)

                    // 80/20 rule
                    FoodGroupCard(
                        title: "The 80/20 Rule",
                        icon: "chart.pie.fill",
                        color: .green,
                        text: "80% whole foods, 20% anything else (as long as it fits your macros). Aim for 5–10 servings of fruit and veg daily. Low-cal green vegetables don't need to be tracked."
                    )

                    // Food Lists
                    FoodListCard(
                        title: "Protein Sources",
                        icon: "flame.fill",
                        color: .red,
                        sections: [
                            ("Lean", "Chicken breast · Turkey breast · Whey protein · Fat-free greek yoghurt · Egg whites · White fish · Tuna"),
                            ("Higher Fat", "Red meat · Whole eggs · Chicken thighs · Salmon · Lean mince beef")
                        ]
                    )

                    FoodListCard(
                        title: "Carb Sources",
                        icon: "leaf.fill",
                        color: .blue,
                        sections: [
                            ("Good Choices", "Rice · White/sweet potato · Fruits · Rice cakes · Wholegrain bread · Sourdough · Bagels · Oats · Pasta · Wraps · Beans")
                        ]
                    )

                    FoodListCard(
                        title: "Fat Sources",
                        icon: "drop.fill",
                        color: .yellow,
                        sections: [
                            ("Good Choices", "Nuts · Nut butters · Avocado · Olive oil · Hummus · Dark chocolate (85%) · Oily fish · Eggs")
                        ]
                    )

                    FoodListCard(
                        title: "Free Vegetables (don't need tracking)",
                        icon: "leaf.circle.fill",
                        color: .green,
                        sections: [
                            ("Low Calorie", "Mixed leaf salad · Broccoli · Zucchini · Cauliflower · Asparagus · Spinach · Cucumber · Mushrooms · Bell peppers · Tomatoes · Celery")
                        ]
                    )

                    // Tracking tips
                    FoodGroupCard(
                        title: "Tracking Tips",
                        icon: "app.fill",
                        color: .blue,
                        text: "Use MyFitnessPal to track in real time. Pre-plan your day's food the night before. Weigh all food before cooking. Track everything except low-calorie green veg if you eat them consistently daily."
                    )

                    // Hydration
                    FoodGroupCard(
                        title: "Hydration",
                        icon: "drop.circle.fill",
                        color: .cyan,
                        text: "Aim for approximately a pint of water with each meal. Staying hydrated aids digestion and increases satiety."
                    )
                }
                .padding()
            }
            .navigationTitle("Nutrition")
        }
    }
}

struct MacroTargetCard: View {
    let label: String
    let value: String
    let sub: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.subheadline).bold().foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(.secondary)
            Text(sub).font(.system(size: 8)).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct FoodGroupCard: View {
    let title: String
    let icon: String
    let color: Color
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundColor(color)
            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct FoodListCard: View {
    let title: String
    let icon: String
    let color: Color
    let sections: [(String, String)]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundColor(color)
            ForEach(sections, id: \.0) { section in
                VStack(alignment: .leading, spacing: 4) {
                    if sections.count > 1 {
                        Text(section.0)
                            .font(.caption).bold()
                            .foregroundColor(.secondary)
                    }
                    Text(section.1)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}
