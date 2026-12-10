import SwiftUI

struct LoginView: View {
    @State private var viewModel = LoginViewModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(.logo)
                .resizable()
                .scaledToFit()
                .frame(height: 80)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 32)

            Text("Connexion")
                .font(.title)
                .bold()
                .foregroundStyle(.titleGray)

            InputField(icon: "envelope", placeholder: "Adresse e-mail", text: $viewModel.email, error: viewModel.emailError)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            InputField(icon: "lock", placeholder: "Mot de passe", text: $viewModel.password, isSecure: true, error: viewModel.passwordError)

            PrimaryButton(title: "Se connecter") {
                Task { await viewModel.login() }
            }
            .disabled(viewModel.isLoading)

            HStack {
                Text("Pas encore de compte ?")
                NavigationLink("S'inscrire") {
                    RegisterView()
                }
                .fontWeight(.semibold)
            }
            .font(.footnote)
            .frame(maxWidth: .infinity)
        }
        .padding(24)
    }
}

#Preview {
    NavigationStack {
        LoginView()
    }
}
