import SwiftUI
import Charts

struct HistoryView: View {
    @State private var viewModel = HistoryViewModel()
    @State private var isSearching = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Période", selection: $viewModel.periodDays) {
                        Text("Semaine").tag(7)
                        Text("Mois").tag(30)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: viewModel.periodDays) {
                        Task { await viewModel.selectPeriod(days: viewModel.periodDays) }
                    }

                    HStack {
                        Button {
                            Task { await viewModel.move(by: -1) }
                        } label: {
                            Image(systemName: "chevron.left")
                                .foregroundStyle(Color.accentColor)
                        }
                        Spacer()
                        Text(viewModel.periodText)
                            .fontWeight(.semibold)
                        Spacer()
                        Button {
                            Task { await viewModel.move(by: 1) }
                        } label: {
                            Image(systemName: "chevron.right")
                                .foregroundStyle(Color.accentColor)
                        }
                        .disabled(Calendar.current.isDateInToday(viewModel.toDate))
                    }
                    .cardStyle()

                    Button {
                        isSearching = true
                    } label: {
                        Label("Rechercher une date ou une période", systemImage: "magnifyingglass")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .foregroundStyle(.secondary)
                    }
                    .cardStyle()

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundStyle(.red)
                    }

                    if let history = viewModel.history {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 12) {
                            summaryValue("\(Int(history.caloriesConsumed.rounded()))", label: "kcal consommées", highlighted: true)
                            summaryValue("\(history.caloriesBurned)", label: "kcal brûlées")
                            summaryValue("\(history.activityCount)", label: "Entraînements")
                            summaryValue("\(history.mealCount)", label: "Repas")
                        }
                        .cardStyle()

                        if history.days.isEmpty {
                            Text("Aucune donnée sur cette période.")
                                .foregroundStyle(.secondary)
                        } else {
                            caloriesChart(history)
                        }

                        ForEach(history.days.reversed()) { day in
                            NavigationLink {
                                DayDetailView(date: day.date)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(viewModel.dayText(day))
                                        Text("\(Int(day.caloriesConsumed.rounded())) kcal consommées · \(day.caloriesBurned) kcal brûlées")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .cardStyle()
                        }
                    }
                }
                .foregroundStyle(.titleGray)
                .padding(24)
            }
            .navigationTitle("Historique")
            .task {
                await viewModel.load()
            }
            .refreshable {
                await viewModel.load()
            }
            .sheet(isPresented: $isSearching) {
                HistorySearchView(viewModel: viewModel)
            }
        }
    }

    private func summaryValue(_ value: String, label: String, highlighted: Bool = false) -> some View {
        VStack(alignment: .leading) {
            Text(value)
                .font(.title2)
                .bold()
                .foregroundStyle(highlighted ? Color.accentColor : Color.titleGray)
            Text(label)
                .font(.caption)
        }
    }

    private func caloriesChart(_ history: History) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Calories par jour")
                .font(.headline)
            Chart(history.days) { day in
                let date = Date(dayText: day.date) ?? Date()
                BarMark(
                    x: .value("Jour", date, unit: .day),
                    y: .value("Calories", day.caloriesConsumed)
                )
                .foregroundStyle(by: .value("Type", "Consommées"))
                .position(by: .value("Type", "Consommées"))
                BarMark(
                    x: .value("Jour", date, unit: .day),
                    y: .value("Calories", day.caloriesBurned)
                )
                .foregroundStyle(by: .value("Type", "Brûlées"))
                .position(by: .value("Type", "Brûlées"))
            }
            .chartForegroundStyleScale(["Consommées": Color.accentColor, "Brûlées": Color.gray])
            .frame(height: 200)
            // Dates du graphique toujours en français
            .environment(\.locale, Locale(identifier: "fr_FR"))
        }
        .cardStyle()
    }
}

#Preview {
    HistoryView()
}
