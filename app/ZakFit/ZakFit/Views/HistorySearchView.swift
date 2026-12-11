import SwiftUI

struct HistorySearchView: View {
    @Bindable var viewModel: HistoryViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            DatePicker("Du", selection: $viewModel.fromDate, in: ...viewModel.toDate, displayedComponents: .date)
            DatePicker("Au", selection: $viewModel.toDate, in: viewModel.fromDate...Date(), displayedComponents: .date)
            Button("Rechercher") {
                Task {
                    await viewModel.load()
                    dismiss()
                }
            }
        }
        .presentationDetents([.medium])
    }
}
