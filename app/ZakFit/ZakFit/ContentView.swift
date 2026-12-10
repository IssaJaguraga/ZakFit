import SwiftUI

struct ContentView: View {
    private let session = SessionViewModel.shared

    var body: some View {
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
