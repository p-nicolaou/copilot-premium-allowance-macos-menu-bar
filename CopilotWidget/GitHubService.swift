import Foundation

// MARK: - Copilot Plan

enum CopilotPlan: String, CaseIterable, Codable {
    case free = "Free"
    case pro = "Pro"
    case proPlus = "Pro+"

    var monthlyLimit: Int {
        switch self {
        case .free:   return 50
        case .pro:    return 300
        case .proPlus: return 1500
        }
    }
}

// MARK: - Response Models

struct UsageItem: Codable {
    let product: String?
    let grossQuantity: Double
}

struct UsageResponse: Codable {
    let usageItems: [UsageItem]?
}

// MARK: - Processed Data

struct CopilotData {
    let totalRequests: Int
    let totalRequestsLimit: Int
    let percentage: Double
    let percentageInt: Int
}

// MARK: - Errors

enum GitHubServiceError: Error, LocalizedError {
    case missingCredentials
    case invalidURL
    case httpError(statusCode: Int, body: String)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .missingCredentials:
            return "GitHub token or username not configured. Open Settings to set them up."
        case .invalidURL:
            return "Failed to construct the GitHub API URL."
        case .httpError(let code, let body):
            return "GitHub API returned HTTP \(code): \(body)"
        case .decodingError(let err):
            return "Failed to parse GitHub API response: \(err.localizedDescription)"
        case .networkError(let err):
            return "Network error: \(err.localizedDescription)"
        }
    }
}

// MARK: - Service

enum GitHubService {

    private static let baseURL = "https://api.github.com"

    /// GET /users/{username}/settings/billing/premium_request/usage?year={year}&month={month}
    static func fetchUsage(token: String, username: String, plan: CopilotPlan) async throws -> CopilotData {
        let now = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)

        guard var components = URLComponents(string: "\(baseURL)/users/\(username)/settings/billing/premium_request/usage") else {
            throw GitHubServiceError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "year", value: String(year)),
            URLQueryItem(name: "month", value: String(month)),
        ]
        guard let url = components.url else {
            throw GitHubServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("token \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 30

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw GitHubServiceError.networkError(error)
        }

        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            let body = String(data: data, encoding: .utf8) ?? "<no body>"
            throw GitHubServiceError.httpError(statusCode: httpResponse.statusCode, body: body)
        }

        let usageResponse: UsageResponse
        do {
            usageResponse = try JSONDecoder().decode(UsageResponse.self, from: data)
        } catch {
            throw GitHubServiceError.decodingError(error)
        }

        return formatUsageData(response: usageResponse, planLimit: plan.monthlyLimit)
    }

    // MARK: - Private

    private static func formatUsageData(response: UsageResponse, planLimit: Int) -> CopilotData {
        let totalFloat = response.usageItems?
            .filter { $0.product == "Copilot" }
            .reduce(0.0) { $0 + $1.grossQuantity } ?? 0.0

        let totalInt = Int(totalFloat)
        var pct = planLimit > 0 ? (totalFloat * 100.0 / Double(planLimit)) : 0.0
        if pct > 100.0 {
            pct = 100.0
        }

        return CopilotData(
            totalRequests: totalInt,
            totalRequestsLimit: planLimit,
            percentage: pct,
            percentageInt: Int(pct)
        )
    }
}
