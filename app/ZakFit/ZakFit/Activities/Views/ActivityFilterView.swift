import SwiftUI

struct ActivityFilterView: View {
    @Bindable var viewModel: ActivitiesViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Filtrer et trier")
                .font(.title2)
                .bold()

            Text("Période")
                .font(.headline)
            // 6 jours avant aujourd'hui, donc 7 jours en tout (et 30 pour le mois)
            HStack {
                OptionButton(title: "Toutes", isSelected: viewModel.periodDays == nil) { viewModel.periodDays = nil }
                OptionButton(title: "Cette semaine", isSelected: viewModel.periodDays == 6) { viewModel.periodDays = 6 }
                OptionButton(title: "Ce mois", isSelected: viewModel.periodDays == 29) { viewModel.periodDays = 29 }
            }

            Text("Durée minimum (minutes)")
                .font(.headline)
            InputField(icon: "clock", placeholder: "Ex. : 30", text: $viewModel.minDuration)
                .keyboardType(.numberPad)

            Text("Trier par")
                .font(.headline)
            HStack {
                OptionButton(title: "Date", isSelected: viewModel.sort == "date") { viewModel.sort = "date" }
                OptionButton(title: "Type", isSelected: viewModel.sort == "type") { viewModel.sort = "type" }
                OptionButton(title: "Durée", isSelected: viewModel.sort == "duration") { viewModel.sort = "duration" }
            }

            Text("Ordre")
                .font(.headline)
            HStack {
                OptionButton(title: "Croissant", isSelected: viewModel.order == "asc") { viewModel.order = "asc" }
                OptionButton(title: "Décroissant", isSelected: viewModel.order == "desc") { viewModel.order = "desc" }
            }

            PrimaryButton(title: "Appliquer") {
                Task {
                    await viewModel.load()
                    dismiss()
                }
            }
        }
        .foregroundStyle(.titleGray)
        .padding(24)
        .presentationDetents([.large])
    }
}
