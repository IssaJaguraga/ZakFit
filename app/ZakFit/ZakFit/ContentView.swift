import SwiftUI

struct ContentView: View {
    private let session = SessionViewModel.shared

    var body: some View {
        // Affiche les onglets si l'utilisateur est connecté, sinon l'écran de connexion
        if session.isLoggedIn {
            TabBarView()
        } else {
            NavigationStack {
                LoginView()
            }
        }
    }
}

#Preview {
    ContentView()
}
