//
//  RootView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct RootView: View {
    @State private var authService = AuthService.shared

    var body: some View {
        Group {
            if authService.isAuthenticated, let user = authService.currentUser {
                // Use WebView to show the web app after login
                // The web app has its own Sign Out button which triggers .webViewLogout
                MainWebView(token: user.token, isParent: user.isParent)
                    .onReceive(NotificationCenter.default.publisher(for: .webViewLogout)) { _ in
                        // Handle logout from web app
                        authService.signOut()
                    }
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: authService.isAuthenticated)
    }
}

#Preview {
    RootView()
}
