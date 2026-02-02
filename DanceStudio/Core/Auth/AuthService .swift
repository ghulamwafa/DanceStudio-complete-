import Foundation

// MARK: - Requests
struct LoginRequest: Codable {
    let email: String
    let password: String
}

// If backend uses username instead of email
struct LoginUsernameRequest: Codable {
    let username: String
    let password: String
}

struct RegisterRequest: Codable {
    let name: String
    let email: String
    let phone: String
    let password: String

    let role: String          // "student" or "admin"
    let danceLevel: String
    let interests: [String]
}

struct EmptyResponse: Codable {}

// MARK: - Possible backend responses (we support multiple)
private struct TokenOnlyResponse: Codable {
    let token: String
}

private struct JWTResponse: Codable {
    let access: String
    let refresh: String?
}

private struct UserInfo: Codable {
    let role: String?
    let email: String?
}

private struct TokenWithUserResponse: Codable {
    let token: String
    let user: UserInfo?
}

// MARK: - Auth Service
final class AuthService {

    // ✅ Change anytime (offline demo)
    private let adminCode = "1234"

    // ✅ If backend expects username instead of email, set this true
    private let backendUsesUsername = false

    func login(email: String, password: String) async throws {

        // ----------------------------
        // ✅ MOCK MODE (offline)
        // ----------------------------
        if AppConfig.useMockAuth {
            let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanPass = password.trimmingCharacters(in: .whitespacesAndNewlines)

            if cleanEmail.isEmpty || cleanPass.isEmpty {
                throw APIError.server("Please enter email and password.")
            }

            // Admin quick login (optional)
            if cleanEmail.lowercased() == "admin@demo.com" && cleanPass == "admin" {
                SessionStore.shared.login(email: cleanEmail, token: "mock_admin_token", isAdmin: true)
                return
            }

            guard let user = UserStore.shared.findUser(email: cleanEmail, password: cleanPass) else {
                throw APIError.server("Invalid email or password. Please register first.")
            }

            let isAdmin = user.role.lowercased() == "admin"
            SessionStore.shared.login(email: user.email, token: "mock_token_123", isAdmin: isAdmin)
            return
        }

        // ----------------------------
        // ✅ REAL BACKEND MODE
        // BaseURL: https://dance.arlidi.dev/api/v1/
        // Endpoint: auth/login/
        // ----------------------------

        // 1) Try login with email
        if !backendUsesUsername {
            let data: Data = try await rawRequest(
                path: "auth/login/",
                method: "POST",
                body: LoginRequest(email: email, password: password)
            )
            try handleLoginResponse(data: data, fallbackEmail: email)
            return
        }

        // 2) Or login with username (some backends)
        let data: Data = try await rawRequest(
            path: "auth/login/",
            method: "POST",
            body: LoginUsernameRequest(username: email, password: password)
        )
        try handleLoginResponse(data: data, fallbackEmail: email)
    }

    func register(_ req: RegisterRequest, adminCodeInput: String?) async throws {

        // ----------------------------
        // ✅ MOCK MODE (offline)
        // ----------------------------
        if AppConfig.useMockAuth {

            // Protect admin registration
            if req.role.lowercased() == "admin" {
                let input = (adminCodeInput ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                if input != adminCode {
                    throw APIError.server("Wrong admin code.")
                }
            }

            let user = LocalUser(
                name: req.name,
                email: req.email,
                phone: req.phone,
                password: req.password,
                role: req.role,
                danceLevel: req.danceLevel,
                interests: req.interests
            )

            do {
                try UserStore.shared.register(user: user)
            } catch {
                throw APIError.server(error.localizedDescription)
            }
            return
        }

        // ----------------------------
        // ✅ REAL BACKEND MODE
        // Endpoint: auth/register/
        // (If your teacher uses a different endpoint, tell me and I’ll adjust.)
        // ----------------------------
        let _: EmptyResponse = try await APIClient.shared.request(
            "auth/register/",
            method: "POST",
            body: req
        )
    }

    func logout() {
        SessionStore.shared.logout()
    }
}

// MARK: - Helpers
private extension AuthService {

    /// We use APIClient for Decodable responses, but login response format may vary.
    /// So here we fetch raw Data once, then try decoding multiple shapes.
    func rawRequest(
        path: String,
        method: String,
        body: Encodable
    ) async throws -> Data {

        var request = URLRequest(url: APIConfig.url(path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(AnyEncodable(body))

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw APIError.badResponse
        }

        if http.statusCode == 401 {
            throw APIError.unauthorized
        }

        guard (200...299).contains(http.statusCode) else {
            let raw = String(data: data, encoding: .utf8) ?? "Server error"
            let short = String(raw.prefix(400))
            throw APIError.server("HTTP \(http.statusCode): \(short)")
        }

        return data
    }

    func handleLoginResponse(data: Data, fallbackEmail: String) throws {
        let decoder = JSONDecoder()

        // A) { "token": "..." }
        if let r = try? decoder.decode(TokenOnlyResponse.self, from: data) {
            SessionStore.shared.login(email: fallbackEmail, token: r.token, isAdmin: false)
            return
        }

        // B) { "access": "...", "refresh": "..." }
        if let r = try? decoder.decode(JWTResponse.self, from: data) {
            SessionStore.shared.login(email: fallbackEmail, token: r.access, isAdmin: false)
            return
        }

        // C) { "token": "...", "user": { "role": "admin" } }
        if let r = try? decoder.decode(TokenWithUserResponse.self, from: data) {
            let role = (r.user?.role ?? "").lowercased()
            let isAdmin = (role == "admin")
            let email = r.user?.email ?? fallbackEmail
            SessionStore.shared.login(email: email, token: r.token, isAdmin: isAdmin)
            return
        }

        // If backend returns something else
        let raw = String(data: data, encoding: .utf8) ?? "Unknown response"
        throw APIError.server("Unknown login response: \(String(raw.prefix(250)))")
    }
}
