import SwiftUI

struct PasswordView: View {
    @State private var viewModel = PasswordViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            InputField(icon: "lock", placeholder: "Nouveau mot de passe", text: $viewModel.password, isSecure: true, hint: "8 caractères minimum, dont 1 lettre et 1 chiffre")
            InputField(icon: "lock", placeholder: "Confirmation du mot de passe", text: $viewModel.confirmation, isSecure: true)

            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundStyle(.red)
            }

            PrimaryButton(title: "Enregistrer") {
                Task {
                    if await viewModel.save() {
                        dismiss()
                    }
                }
            }
            .disabled(viewModel.isLoading)

            Spacer()
        }
        .padding(24)
        .navigationTitle("Mot de passe")
    }
}
