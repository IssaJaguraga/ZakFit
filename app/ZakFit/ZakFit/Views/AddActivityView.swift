import SwiftUI

struct AddActivityView: View {
    @State private var viewModel = AddActivityViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button("‹ Annuler") {
                dismiss()
            }

            Text("Ajouter une activité")
                .font(.largeTitle)
                .bold()

            Text("Type d'activité")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(viewModel.types, id: \.self) { type in
                        OptionButton(title: type.capitalized, isSelected: viewModel.type == type) {
                            viewModel.type = type
                        }
                    }
                }
            }

            Text("Durée (minutes)")
                .font(.headline)
            InputField(icon: "clock", placeholder: "Ex. : 30", text: $viewModel.duration)
                .keyboardType(.numberPad)

            Text("Calories brûlées")
                .font(.headline)
            InputField(icon: "flame", placeholder: "Ex. : 180", text: $viewModel.calories, hint: "Facultatif")
                .keyboardType(.numberPad)

            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundStyle(.red)
            }

            Spacer()

            PrimaryButton(title: "Enregistrer l'activité") {
                Task {
                    if await viewModel.save() {
                        dismiss()
                    }
                }
            }
            .disabled(viewModel.isLoading)
        }
        .foregroundStyle(.titleGray)
        .padding(24)
    }
}

#Preview {
    AddActivityView()
}
