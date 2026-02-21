import Foundation
import SwiftUI
import Combine

@MainActor
class CopilotManager: ObservableObject {

    // MARK: - Published State

    @Published var data: CopilotData?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastRefreshed: Date?

    @Published var selectedPlan: CopilotPlan {
        didSet {
            UserDefaults.standard.set(selectedPlan.rawValue, forKey: "copilot_plan")
        }
    }

    // MARK: - Configuration State

    var isConfigured: Bool {
        KeychainHelper.githubToken != nil && KeychainHelper.githubUsername != nil
    }

    // MARK: - Private

    private var refreshTimer: Timer?
    private let refreshInterval: TimeInterval = 900

    // MARK: - Init

    init() {
        if let raw = UserDefaults.standard.string(forKey: "copilot_plan"),
           let plan = CopilotPlan(rawValue: raw) {
            self.selectedPlan = plan
        } else {
            self.selectedPlan = .pro
        }

        if isConfigured {
            Task { await fetchData() }
        }

        startTimer()
    }

    // MARK: - Fetch

    func fetchData() async {
        guard let token = KeychainHelper.githubToken,
              let username = KeychainHelper.githubUsername else {
            errorMessage = "GitHub token or username not configured."
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let result = try await GitHubService.fetchUsage(
                token: token,
                username: username,
                plan: selectedPlan
            )
            data = result
            lastRefreshed = Date()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func onCredentialsUpdated() {
        Task { await fetchData() }
    }

    // MARK: - Color Logic

    var statusColor: Color {
        guard let p = data?.percentage else { return .secondary }

        if p < 80 {
            return .green
        } else if p < 90 {
            return .orange
        } else if p < 95 {
            return .red
        } else {
            return Color(red: 0.3, green: 0.0, blue: 0.5)
        }
    }

    // MARK: - Timer

    private func startTimer() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                await self.fetchData()
            }
        }
    }
}
