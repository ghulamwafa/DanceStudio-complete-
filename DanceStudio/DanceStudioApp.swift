//
//  DanceStudioApp.swift
//  DanceStudio
//
//  Created by Ghulam Abbas Wafa on 29.12.2025.
//

import SwiftUI

@main
struct DanceStudioApp: App {

    init() {
        // ✅ TEMP (for development): always start logged out
        // This will make Login / Sign Up appear again in Simulator.
        TokenStore.shared.clear()
        SessionStore.shared.logout()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
