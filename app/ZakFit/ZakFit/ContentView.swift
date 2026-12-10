import SwiftUI

struct ContentView: View {
    private let session = SessionViewModel.shared

    var body: some View {
        if session.isLoggedIn {
            Text("Tableau de bord")
            Button("Se déconnecter") {
                session.logout()
            }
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
