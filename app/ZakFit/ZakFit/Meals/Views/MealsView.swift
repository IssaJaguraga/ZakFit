import SwiftUI

struct MealsView: View {
    @State private var viewModel = MealsViewModel()
    @State private var expandedMeals: Set<UUID> = []
    @State private var isAddingMeal = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Repas")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(.titleGray)
                    Spacer()
                    Button {
                        isAddingMeal = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title2)
                    }
                }

                dayPicker

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        OptionButton(title: "Tous", isSelected: viewModel.selectedType == nil) {
                            Task { await viewModel.select(nil) }
                        }
                        ForEach(viewModel.types, id: \.self) { type in
                            OptionButton(title: viewModel.label(type), isSelected: viewModel.selectedType == type) {
                                Task { await viewModel.select(type) }
                            }
                        }
                    }
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }

                if let dayMeals = viewModel.dayMeals {
                    if dayMeals.meals.isEmpty {
                        Text("Aucun repas enregistré ce jour-là.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(dayMeals.meals) { meal in
                        mealCard(meal)
                    }
                    NutritionTotalCard(title: "Total du jour", nutrition: dayMeals.total)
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
        .sheet(isPresented: $isAddingMeal, onDismiss: {
            // Le repas est enregistré aujourd'hui, donc on revient sur aujourd'hui pour le voir
            viewModel.date = Date()
            Task { await viewModel.load() }
        }) {
            AddMealView()
        }
    }

    private var dayPicker: some View {
        HStack {
            Button {
                Task { await viewModel.changeDay(by: -1) }
            } label: {
                Image(systemName: "chevron.left")
            }
            Spacer()
            Text(viewModel.date.shortDateText)
                .fontWeight(.semibold)
            Spacer()
            Button {
                Task { await viewModel.changeDay(by: 1) }
            } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(viewModel.isToday)
        }
        .foregroundStyle(.titleGray)
        .cardStyle()
    }

    private func mealCard(_ meal: Meal) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(viewModel.label(meal.type))
                    .font(.headline)
                Spacer()
                Text("\(Int(meal.total.calories.rounded())) kcal")
            }
            Text(macrosText(meal.total))
                .font(.caption)
                .foregroundStyle(.secondary)

            if expandedMeals.contains(meal.id) {
                ForEach(meal.foods, id: \.foodID) { food in
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text("\(food.name) · \(food.quantity.formatted()) \(food.unit)")
                            Spacer()
                            Text("\(Int(food.nutrition.calories.rounded())) kcal")
                        }
                        .font(.subheadline)
                        Text(macrosText(food.nutrition))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Button(expandedMeals.contains(meal.id) ? "Masquer le détail" : "Voir le détail") {
                if expandedMeals.contains(meal.id) {
                    expandedMeals.remove(meal.id)
                } else {
                    expandedMeals.insert(meal.id)
                }
            }
            .font(.subheadline)
            .foregroundStyle(Color.accentColor)
        }
        .foregroundStyle(.titleGray)
        .cardStyle()
    }

    private func macrosText(_ nutrition: Nutrition) -> String {
        "Prot. \(Int(nutrition.proteins.rounded())) g · Gluc. \(Int(nutrition.carbs.rounded())) g · Lip. \(Int(nutrition.fats.rounded())) g"
    }
}

#Preview {
    MealsView()
}
