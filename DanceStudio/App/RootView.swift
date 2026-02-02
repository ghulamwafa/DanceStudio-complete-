import SwiftUI

struct RootView: View {
    @ObservedObject private var session = SessionStore.shared

    var body: some View {
        Group {
            if session.isLoggedIn && session.isAdmin {
                // 🧑‍💼 ADMIN ONLY
                NavigationStack {
                    AdminPanelView(onLogout: handleLogout)   // ✅ FIXED
                }
            } else {
                // 🧑‍🎓 NORMAL USER / GUEST
                NavigationStack {
                    MainTabView(onLogout: handleLogout)
                }
            }
        }
    }

    private func handleLogout() {
        session.logout()
    }
}
