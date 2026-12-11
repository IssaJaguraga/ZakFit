import SwiftUI

struct AddMealView: View {
    @State private var viewModel = AddMealViewModel()
    @State private var isCreatingFood = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Button("‹ Annuler") {
                    dismiss()
                }

                Text("Ajouter un repas")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.titleGray)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(viewModel.types, id: \.self) { type in
                            OptionButton(title: viewModel.label(type), isSelected: viewModel.type == type) {
                                viewModel.type = type
                            }
                        }
                    }
                }

                InputField(icon: "magnifyingglass", placeholder: "Rechercher un aliment", text: $viewModel.search)
                    .autocorrectionDisabled()

                ForEach(viewModel.results) { food in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(food.name)
                            Text("\(Int(food.calories)) kcal pour 100 g")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            viewModel.add(food)
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                    .foregroundStyle(.titleGray)
                    .cardStyle()
                }

                Button("Créer un aliment personnalisé") {
                    isCreatingFood = true
                }
                .frame(maxWidth: .infinity)

                if !viewModel.items.isEmpty {
                    Text("Aliments ajoutés")
                        .font(.headline)
                        .foregroundStyle(.titleGray)
                }

                ForEach($viewModel.items) { $item in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(item.food.name)
                            Spacer()
                            Button {
                                viewModel.remove(item)
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                        HStack {
                            Text("Quantité")
                                .font(.subheadline)
                            TextField("0", text: $item.quantity)
                                .keyboardType(.decimalPad)
                                .padding(8)
                                .frame(width: 80)
                                .background(Color(.systemGray6))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            if item.food.unitWeight != nil {
                                Picker("Unité", selection: $item.unit) {
                                    Text("g").tag("g")
                                    Text("unité").tag("unité")
                                }
                                .pickerStyle(.segmented)
                            } else {
                                Text("g")
                            }
                        }
                    }
                    .foregroundStyle(.titleGray)
                }

                NutritionTotalCard(title: "Total du repas", nutrition: viewModel.total)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }

                PrimaryButton(title: "Enregistrer le repas") {
                    Task {
                        if await viewModel.save() {
                            dismiss()
                        }
                    }
                }
                .disabled(viewModel.isLoading)
            }
            .padding(24)
        }
        // Relance la recherche à chaque lettre tapée
        .task(id: viewModel.search) {
            await viewModel.searchFoods()
        }
        .sheet(isPresented: $isCreatingFood) {
            CreateFoodView { food in
                viewModel.add(food)
            }
        }
    }
}

#Preview {
    AddMealView()
}
