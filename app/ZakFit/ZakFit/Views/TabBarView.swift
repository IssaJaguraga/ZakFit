import SwiftUI

struct TabBarView: View {
    var body: some View {
        TabView {
            Tab("Accueil", systemImage: "house") {
                DashboardView()
            }
            Tab("Repas", systemImage: "fork.knife") {
                MealsView()
            }
            Tab("Activités", systemImage: "figure.run") {
                ActivitiesView()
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
