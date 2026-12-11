import SwiftUI

struct DayDetailView: View {
    @State private var viewModel: DayDetailViewModel

    // On reçoit la date du jour choisi dans l'historique
    init(date: String) {
        _viewModel = State(initialValue: DayDetailViewModel(date: date))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }

                if let dayMeals = viewModel.dayMeals {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("\(Int(dayMeals.total.calories.rounded()))")
                                .font(.title2)
                                .bold()
                                .foregroundStyle(Color.accentColor)
                            Text("kcal consommées")
                                .font(.caption)
                        }
                        Spacer()
                        VStack(alignment: .leading) {
                            Text("\(viewModel.caloriesBurned)")
                                .font(.title2)
                                .bold()
                            Text("kcal brûlées")
                                .font(.caption)
                        }
                    }
                    .cardStyle()

                    NutritionTotalCard(title: "Total du jour", nutrition: dayMeals.total)

                    Text("Repas")
                        .font(.headline)
                    if dayMeals.meals.isEmpty {
                        Text("Aucun repas ce jour-là.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(dayMeals.meals) { meal in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(meal.type.firstCapitalized)
                                    .font(.headline)
                                Spacer()
                                Text("\(Int(meal.total.calories.rounded())) kcal")
                            }
                            ForEach(meal.foods, id: \.foodID) { food in
                                Text("\(food.name) · \(food.quantity.formatted()) \(food.unit)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .cardStyle()
                    }
                }

                Text("Activités")
                    .font(.headline)
                if viewModel.activities.isEmpty {
                    Text("Aucune activité ce jour-là.")
                        .foregroundStyle(.secondary)
                }
                ForEach(viewModel.activities) { activity in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(activity.type.firstCapitalized)
                            Text("\(activity.duration) min")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(activity.caloriesBurned.map { "\($0) kcal" } ?? "- kcal")
                    }
                    .cardStyle()
                }
            }
            .foregroundStyle(.titleGray)
            .padding(24)
        }
        .navigationTitle(viewModel.title)
        .task {
            await viewModel.load()
        }
    }
}
