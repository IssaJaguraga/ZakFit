import SwiftUI

struct CreateFoodView: View {
    let onCreate: (Food) -> Void

    @State private var viewModel = CreateFoodViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Button("‹ Annuler") {
                    dismiss()
                }

                Text("Créer un aliment")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.titleGray)

                InputField(icon: "fork.knife", placeholder: "Nom de l'aliment", text: $viewModel.name)
                    .keyboardType(.default)

                Text("Valeurs pour 100 g")
                    .font(.headline)
                    .foregroundStyle(.titleGray)

                InputField(icon: "flame", placeholder: "Calories (kcal)", text: $viewModel.calories)
                InputField(icon: "number", placeholder: "Protéines (g)", text: $viewModel.proteins)
                InputField(icon: "number", placeholder: "Glucides (g)", text: $viewModel.carbs)
                InputField(icon: "number", placeholder: "Lipides (g)", text: $viewModel.fats)
                InputField(icon: "scalemass", placeholder: "Poids d'une unité (g)", text: $viewModel.unitWeight, hint: "Facultatif : par exemple 1 œuf = 50 g")
                    .padding(.bottom, 8)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }

                PrimaryButton(title: "Créer l'aliment") {
                    Task {
                        if let food = await viewModel.create() {
                            // L'aliment créé est ajouté directement au repas en cours
                            onCreate(food)
                            dismiss()
                        }
                    }
                }
                .disabled(viewModel.isLoading)
            }
            .padding(24)
        }
        .keyboardType(.decimalPad)
    }
}

#Preview {
    CreateFoodView { _ in }
}
