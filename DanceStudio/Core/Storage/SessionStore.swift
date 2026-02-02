import Foundation
import Combine

final class SessionStore: ObservableObject {
    static let shared = SessionStore()
    private init() {
        // ✅ Restore session flags on app start
        self.isLoggedIn = TokenStore.shared.token != nil
        self.isAdmin = UserDefaults.standard.bool(forKey: Keys.isAdmin)
        self.email = UserDefaults.standard.string(forKey: Keys.email)
        self.fullName = UserDefaults.standard.string(forKey: Keys.fullName)
    }

    // MARK: - Keys
    private enum Keys {
        static let isAdmin = "session_isAdmin"
        static let email = "session_email"
        static let fullName = "session_fullName"
    }

    // MARK: - Published state
    @Published var isLoggedIn: Bool = false
    @Published var isAdmin: Bool = false
    @Published var email: String? = nil
    @Published var fullName: String? = nil

    // MARK: - Display name
    var displayName: String {
        if let name = fullName, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name
        }

        if let email = email,
           let firstPart = email.split(separator: "@").first {
            return String(firstPart)
        }

        return "Dancer"
    }

    // MARK: - Login / Logout
    func login(email: String, token: String, isAdmin: Bool, fullName: String? = nil) {
        // Save token
        TokenStore.shared.token = token

        // Update memory
        self.email = email
        self.fullName = fullName
        self.isAdmin = isAdmin
        self.isLoggedIn = true

        // ✅ Persist for iPhone restarts
        UserDefaults.standard.set(isAdmin, forKey: Keys.isAdmin)
        UserDefaults.standard.set(email, forKey: Keys.email)
        UserDefaults.standard.set(fullName, forKey: Keys.fullName)
    }

    func logout() {
        // Clear token
        TokenStore.shared.clear()

        // Clear memory
        self.email = nil
        self.fullName = nil
        self.isAdmin = false
        self.isLoggedIn = false

        // ✅ Clear persisted values
        UserDefaults.standard.removeObject(forKey: Keys.isAdmin)
        UserDefaults.standard.removeObject(forKey: Keys.email)
        UserDefaults.standard.removeObject(forKey: Keys.fullName)
    }
}
