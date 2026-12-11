import SwiftUI

struct ActivitiesView: View {
    @State private var viewModel = ActivitiesViewModel()
    @State private var isFiltering = false
    @State private var isAddingActivity = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Activités")
                        .font(.largeTitle)
                        .bold()
                    Spacer()
                    Button {
                        isAddingActivity = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title2)
                            .foregroundStyle(Color.accentColor)
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        OptionButton(title: "Toutes", isSelected: viewModel.selectedType == nil) {
                            Task { await viewModel.select(nil) }
                        }
                        ForEach(viewModel.types, id: \.self) { type in
                            OptionButton(title: type.capitalized, isSelected: viewModel.selectedType == type) {
                                Task { await viewModel.select(type) }
                            }
                        }
                    }
                }

                Button {
                    isFiltering = true
                } label: {
                    Label("Filtrer et trier", systemImage: "line.3.horizontal.decrease")
                        .frame(maxWidth: .infinity)
                }
                .cardStyle()

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }

                if viewModel.activities.isEmpty {
                    Text("Aucune activité trouvée.")
                        .foregroundStyle(.secondary)
                }

                ForEach(viewModel.activities) { activity in
                    HStack(spacing: 12) {
                        Image(systemName: viewModel.icon(for: activity.type))
                            .font(.title2)
                            .frame(width: 32)
                        VStack(alignment: .leading) {
                            Text(activity.type.capitalized)
                                .font(.headline)
                            Text(viewModel.dateText(activity))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("\(activity.duration) min")
                            if let calories = activity.caloriesBurned {
                                Text("\(calories) kcal")
                                    .font(.subheadline)
                            } else {
                                Text("- kcal")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .cardStyle()
                }
            }
            .foregroundStyle(.titleGray)
            .padding(24)
        }
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load()
        }
        .sheet(isPresented: $isFiltering) {
            ActivityFilterView(viewModel: viewModel)
        }
        .sheet(isPresented: $isAddingActivity, onDismiss: {
            Task { await viewModel.load() }
        }) {
            AddActivityView()
        }
    }
}

#Preview {
    ActivitiesView()
}
