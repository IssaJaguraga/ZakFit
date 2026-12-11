import SwiftUI

struct RegisterView: View {
    let onRegister: (String) -> Void

    @State private var viewModel = RegisterViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image(.logo)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 80)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 18)

                Text("Inscription")
                    .font(.title)
                    .bold()
                    .foregroundStyle(.titleGray)

                InputField(icon: "person.circle", placeholder: "Nom", text: $viewModel.lastname, error: viewModel.lastnameError)

                InputField(icon: "person.circle", placeholder: "Prénom", text: $viewModel.firstname, error: viewModel.firstnameError)

                InputField(icon: "envelope", placeholder: "Adresse e-mail", text: $viewModel.email, error: viewModel.emailError)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                InputField(icon: "lock", placeholder: "Mot de passe", text: $viewModel.password, isSecure: true, hint: "8 caractères minimum, dont 1 lettre et 1 chiffre", error: viewModel.passwordError)

                InputField(icon: "lock", placeholder: "Confirmation du mot de passe", text: $viewModel.confirmation, isSecure: true, error: viewModel.confirmationError)

                PrimaryButton(title: "Créer mon compte") {
                    Task {
                        if await viewModel.register() {
                            // Après l'inscription, on renvoie l'email à l'écran de connexion pour le préremplir
                            onRegister(viewModel.email)
                            dismiss()
                        }
                    }
                }
                .disabled(viewModel.isLoading)

                HStack {
                    Text("Déjà un compte ?")
                    Button("Se connecter") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
                .font(.footnote)
                .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack {
        RegisterView { _ in }
    }
}
