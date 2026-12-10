import SwiftUI

struct TabBarView: View {
    var body: some View {
        TabView {
            Tab("Accueil", systemImage: "house") {
                DashboardView()
            }
            Tab("Repas", systemImage: "fork.knife") {
                Text("Repas")
            }
            Tab("Activités", systemImage: "figure.run") {
                Text("Activités")
            }
            Tab("Historique", systemImage: "clock") {
                Text("Historique")
            }
            Tab("Profil", systemImage: "person.crop.circle") {
                Button("Se déconnecter") {
                    SessionViewModel.shared.logout()
                }
            }
        }
    }
}
