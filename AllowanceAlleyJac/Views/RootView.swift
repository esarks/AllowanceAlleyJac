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
            if authService.isAuthenticated {
                if authService.isParent {
                    ParentTabView()
                } else {
                    ChildTabView()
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
