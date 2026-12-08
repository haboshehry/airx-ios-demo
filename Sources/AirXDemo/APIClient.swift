import Foundation

enum API {
    static let base = URL(string: "https://airxway.com")!

    static func absolute(_ path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        if path.hasPrefix("http") { return URL(string: path) }
        return URL(string: path, relativeTo: base)
    }
}

struct Plan: Decodable, Identifiable, Hashable {
    let code: String
    let title_fa: String
    let title_en: String
    let days: Int
    let price_usd: Double
    let badge: String?
    var id: String { code }

    var title: String { title_en.isEmpty ? code : title_en }
    var period: String {
        switch days {
        case 30: return "Monthly"
        case 90: return "3 months"
        case 180: return "6 months"
        case 365: return "Yearly"
        default: return "\(days) days"
        }
    }
}

struct Country: Decodable, Identifiable, Hashable {
    let code: String
    let name: String
    let servers: Int
    let protocols: [String]
    let flag: String?
    var id: String { code }

    var flagURL: URL? { API.absolute(flag) }
}

struct PlansResponse: Decodable { let plans: [Plan] }
struct NetworkResponse: Decodable { let countries: [Country] }

enum APIError: LocalizedError {
    case badStatus(Int)
    var errorDescription: String? {
        switch self {
        case .badStatus(let code): return "Server returned \(code)"
        }
    }
}

struct APIClient {
    private let decoder = JSONDecoder()

    private func get<T: Decodable>(_ path: String) async throws -> T {
        var request = URLRequest(url: URL(string: path, relativeTo: API.base)!)
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else { throw APIError.badStatus(status) }
        return try decoder.decode(T.self, from: data)
    }

    func plans() async throws -> [Plan] { try await get("/api/v1/plans").plans }
    func network() async throws -> [Country] { try await get("/api/v1/network").countries }
}

@MainActor
final class AppStore: ObservableObject {
    @Published var plans: [Plan] = []
    @Published var countries: [Country] = []
    @Published var loading = false
    @Published var error: String?
    @Published var signedIn = false
    @Published var selected: Country?

    private let client = APIClient()

    func bootstrap() async {
        guard plans.isEmpty else { return }
        await refresh()
    }

    func refresh() async {
        loading = true
        error = nil
        do {
            async let plansTask = client.plans()
            async let countriesTask = client.network()
            let (p, c) = try await (plansTask, countriesTask)
            plans = p.sorted { $0.days < $1.days }
            countries = c.sorted { $0.name < $1.name }
            selected = selected ?? countries.first
        } catch {
            self.error = error.localizedDescription
        }
        loading = false
    }

    /// Demo mode: the real app exchanges a Google/Apple id_token for a session.
    /// That needs the NetworkExtension entitlement and a paid developer account,
    /// so the demo simply unlocks the UI.
    func continueAsGuest() {
        signedIn = true
    }

    func signOut() {
        signedIn = false
    }
}
