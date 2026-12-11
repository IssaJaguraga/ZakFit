import SwiftUI

struct GoalsView: View {
    @State private var viewModel = GoalsViewModel()

    var body: some View {
        Form {
            Section("Objectif calorique") {
                Picker("Mode", selection: $viewModel.calorieMode) {
                    Text("Manuel").tag("manuel")
                    Text("Automatique").tag("automatique")
                }
                .pickerStyle(.segmented)

                if viewModel.calorieMode == "automatique" {
                    Text("En mode automatique, l'objectif est calculé à partir de ton profil.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let calories = viewModel.computedCalories {
                        LabeledContent("Calories par jour", value: "\(calories) kcal")
                    }
                } else {
                    numberRow("Calories par jour (kcal)", text: $viewModel.dailyCalories)
                }
            }

            Section("Nutrition") {
                numberRow("Protéines (g)", text: $viewModel.proteins)
                numberRow("Glucides (g)", text: $viewModel.carbs)
                numberRow("Lipides (g)", text: $viewModel.fats)
            }

            Section("Activité physique") {
                numberRow("Séances par semaine", text: $viewModel.weeklySessions)
                numberRow("Calories brûlées par jour", text: $viewModel.caloriesBurned)
                numberRow("Calories par séance", text: $viewModel.sessionCalories)
                numberRow("Minutes par jour", text: $viewModel.dailyMinutes)
                Picker("Type d'activité", selection: $viewModel.activityType) {
                    Text("Toutes").tag("")
                    ForEach(viewModel.activityTypes, id: \.self) { type in
                        Text(type.firstCapitalized).tag(type)
                    }
                }
            }

            Section {
                if let message = viewModel.message {
                    Text(message)
                        .foregroundStyle(.green)
                }
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }
                Button("Enregistrer") {
                    Task { await viewModel.save() }
                }
                .disabled(viewModel.isLoading)
            }
        }
        .navigationTitle("Mes objectifs")
        .task {
            await viewModel.load()
        }
    }

    private func numberRow(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
            TextField("-", text: text)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
        }
    }
}
