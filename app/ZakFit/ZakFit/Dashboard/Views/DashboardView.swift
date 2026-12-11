import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Bonjour \(viewModel.firstname)")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.titleGray)
                Text(Date().fullDateText)
                    .foregroundStyle(.secondary)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }

                if let dashboard = viewModel.dashboard {
                    caloriesCard(dashboard)
                    macrosCard(dashboard)
                    activityCard(dashboard)
                    Text(dashboard.message)
                        .cardStyle()
                }
            }
            .padding(24)
        }
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load()
        }
    }

    private func caloriesCard(_ dashboard: Dashboard) -> some View {
        let progress = viewModel.progress(dashboard.consumed.calories, goal: dashboard.caloriesGoal.map { Double($0) })

        return HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Calories du jour")
                    .font(.headline)
                Text(Int(dashboard.consumed.calories.rounded()).formatted())
                    .font(.largeTitle)
                    .bold()
                if let goal = dashboard.caloriesGoal {
                    Text("/ \(goal.formatted()) kcal consommées")
                        .font(.subheadline)
                } else {
                    Text("kcal consommées")
                        .font(.subheadline)
                }
            }
            Spacer()
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(progress * 100)) %")
                    .font(.headline)
            }
            .frame(width: 100, height: 100)
        }
        .foregroundStyle(.titleGray)
        .cardStyle()
    }

    private func macrosCard(_ dashboard: Dashboard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Macronutriments")
                .font(.headline)
            macroRow("Protéines", value: dashboard.consumed.proteins, goal: dashboard.proteinsGoal)
            macroRow("Glucides", value: dashboard.consumed.carbs, goal: dashboard.carbsGoal)
            macroRow("Lipides", value: dashboard.consumed.fats, goal: dashboard.fatsGoal)
        }
        .foregroundStyle(.titleGray)
        .cardStyle()
    }

    private func macroRow(_ title: String, value: Double, goal: Double?) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                if let goal {
                    Text("\(Int(value.rounded())) / \(Int(goal.rounded())) g")
                } else {
                    Text("\(Int(value.rounded())) g")
                }
            }
            .font(.subheadline)
            ProgressView(value: viewModel.progress(value, goal: goal))
                .tint(.accentColor)
        }
    }

    private func activityCard(_ dashboard: Dashboard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Activité du jour")
                    .font(.headline)
                Spacer()
                Image(systemName: "figure.run")
            }
            HStack {
                VStack(alignment: .leading) {
                    Text(dashboard.minutesGoal.map { "\(dashboard.activityMinutes) / \($0) min" } ?? "\(dashboard.activityMinutes) min")
                        .font(.title3)
                        .bold()
                    Text(dashboard.activityTypeGoal.map { "Minutes de \($0)" } ?? "Minutes actives")
                        .font(.caption)
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text(dashboard.caloriesBurnedGoal.map { "\(dashboard.caloriesBurned) / \($0) kcal" } ?? "\(dashboard.caloriesBurned) kcal")
                        .font(.title3)
                        .bold()
                    Text("Calories brûlées")
                        .font(.caption)
                }
            }
        }
        .foregroundStyle(.titleGray)
        .cardStyle()
    }
}

#Preview {
    DashboardView()
}
