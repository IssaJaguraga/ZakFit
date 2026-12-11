import SwiftUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Informations") {
                    TextField("Nom", text: $viewModel.lastname)
                    TextField("Prénom", text: $viewModel.firstname)
                    TextField("Email", text: $viewModel.email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Toggle("Date de naissance", isOn: $viewModel.hasBirthdate)
                    if viewModel.hasBirthdate {
                        DatePicker("Née le", selection: $viewModel.birthdate, in: ...Date(), displayedComponents: .date)
                    }
                    Picker("Sexe", selection: $viewModel.gender) {
                        Text("Non renseigné").tag("")
                        ForEach(viewModel.genders, id: \.self) { gender in
                            Text(gender.firstCapitalized).tag(gender)
                        }
                    }
                    HStack {
                        Text("Taille (cm)")
                        TextField("—", text: $viewModel.height)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                    }
                    HStack {
                        Text("Poids (kg)")
                        TextField("—", text: $viewModel.weight)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                    }
                }

                Section("Mode de vie") {
                    Picker("Objectif santé", selection: $viewModel.healthGoal) {
                        Text("Non renseigné").tag("")
                        ForEach(viewModel.healthGoals, id: \.self) { goal in
                            Text(goal.firstCapitalized).tag(goal)
                        }
                    }
                    Picker("Niveau d'activité", selection: $viewModel.activityLevel) {
                        Text("Non renseigné").tag("")
                        ForEach(viewModel.activityLevels, id: \.self) { level in
                            Text(level.firstCapitalized).tag(level)
                        }
                    }
                }

                Section("Préférences alimentaires") {
                    HStack {
                        ForEach(viewModel.preferences) { preference in
                            OptionButton(title: preference.name.firstCapitalized, isSelected: viewModel.selectedPreferences.contains(preference.id)) {
                                viewModel.toggle(preference)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section {
                    DatePicker("Heure du rappel", selection: $viewModel.reminderTime, displayedComponents: .hourAndMinute)
                    NavigationLink("Mes objectifs") {
                        GoalsView()
                    }
                    NavigationLink("Modifier le mot de passe") {
                        PasswordView()
                    }
                }

                Section {
                    if let message = viewModel.message {
                        Text(message)
                            .foregroundStyle(.green)
                    }
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                    Button("Enregistrer") {
                        Task { await viewModel.save() }
                    }
                    .disabled(viewModel.isLoading)
                    Button("Se déconnecter", role: .destructive) {
                        SessionViewModel.shared.logout()
                    }
                }
            }
            .navigationTitle("Profil")
            .task {
                await viewModel.load()
            }
        }
    }
}

#Preview {
    ProfileView()
}
