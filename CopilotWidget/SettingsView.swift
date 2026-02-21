import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var manager: CopilotManager

    @State private var username: String = ""
    @State private var token: String = ""
    @State private var selectedPlan: CopilotPlan = .pro
    @State private var showSavedConfirmation = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Copilot Widget Settings")
                .font(.headline)

            GroupBox("GitHub Credentials") {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("GitHub Username", text: $username)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Personal Access Token", text: $token)
                        .textFieldStyle(.roundedBorder)

                    Text("Generate a Classic PAT at github.com/settings/tokens")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Required scopes: copilot, user")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 4)
            }

            GroupBox("Copilot Plan") {
                Picker("Plan", selection: $selectedPlan) {
                    ForEach(CopilotPlan.allCases, id: \.self) { plan in
                        Text("\(plan.rawValue) (\(plan.monthlyLimit) requests/month)")
                            .tag(plan)
                    }
                }
                .pickerStyle(.radioGroup)
                .padding(.top, 4)
            }

            HStack {
                Spacer()
                if showSavedConfirmation {
                    Text("Saved")
                        .foregroundColor(.green)
                        .font(.caption)
                        .transition(.opacity)
                }
                Button("Save") {
                    save()
                }
                .buttonStyle(.borderedProminent)
                .disabled(username.isEmpty || token.isEmpty)
            }
        }
        .padding(20)
        .frame(width: 400)
        .onAppear {
            username = KeychainHelper.githubUsername ?? ""
            token = KeychainHelper.githubToken ?? ""
            selectedPlan = manager.selectedPlan
        }
    }

    private func save() {
        KeychainHelper.githubUsername = username
        KeychainHelper.githubToken = token
        manager.selectedPlan = selectedPlan
        manager.onCredentialsUpdated()

        withAnimation {
            showSavedConfirmation = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                showSavedConfirmation = false
            }
        }
    }
}
