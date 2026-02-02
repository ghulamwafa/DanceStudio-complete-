import Foundation

// MARK: - Errors
enum APIError: Error, LocalizedError {
    case badResponse
    case unauthorized
    case server(String)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .badResponse:
            return "Bad server response."
        case .unauthorized:
            return "Unauthorized. Please login again."
        case .server(let msg):
            return msg
        case .decoding(let err):
            return "Decoding error: \(err.localizedDescription)"
        }
    }
}

// MARK: - API Client
final class APIClient {
    static let shared = APIClient()
    private init() {}

    private var token: String? { TokenStore.shared.token }

    func request<T: Decodable>(
        _ path: String,
        method: String = "GET",
        body: Encodable? = nil
    ) async throws -> T {

        var request = URLRequest(url: APIConfig.url(path))
        request.httpMethod = method

        // ✅ Always ask for JSON
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        // ✅ Attach token if exists
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        // ✅ Only set Content-Type if sending a body
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw APIError.badResponse
        }

        if http.statusCode == 401 {
            throw APIError.unauthorized
        }

        guard (200...299).contains(http.statusCode) else {
            // ✅ Make long HTML errors shorter (like Django RuntimeError pages)
            let raw = String(data: data, encoding: .utf8) ?? "Server error"
            let short = String(raw.prefix(400))
            throw APIError.server("HTTP \(http.statusCode): \(short)")
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }
}

// MARK: - Helper to encode any Encodable
struct AnyEncodable: Encodable {
    private let encodeFunc: (Encoder) throws -> Void

    init(_ encodable: Encodable) {
        self.encodeFunc = encodable.encode
    }

    func encode(to encoder: Encoder) throws {
        try encodeFunc(encoder)
    }
}
