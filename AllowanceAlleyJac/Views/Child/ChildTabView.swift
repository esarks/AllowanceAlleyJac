//
//  ChildTabView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct ChildTabView: View {
    @State private var selectedTab = 0
    private let authService = AuthService.shared

    var body: some View {
        TabView(selection: $selectedTab) {
            ChildDashboardView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            ChildChoresView()
                .tabItem {
                    Label("Chores", systemImage: "checklist")
                }
                .tag(1)

            ChildRewardsView()
                .tabItem {
                    Label("Rewards", systemImage: "gift.fill")
                }
                .tag(2)

            ChildSettingsView()
                .tabItem {
                    Label("Me", systemImage: "person.fill")
                }
                .tag(3)
        }
    }
}

// MARK: - Child Dashboard

struct ChildDashboardView: View {
    private let authService = AuthService.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "star.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.yellow)
                Text("Welcome, \(authService.currentUser?.displayName ?? "Friend")!")
                    .font(.title)
                    .fontWeight(.bold)
                Text("Child dashboard coming soon")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Home")
        }
    }
}

// MARK: - Child Chores

struct ChildChoresView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "checklist")
                    .font(.system(size: 60))
                    .foregroundStyle(.secondary)
                Text("My Chores")
                    .font(.title)
                    .fontWeight(.bold)
                Text("Coming in next MVP iteration")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Chores")
        }
    }
}

// MARK: - Child Rewards

struct ChildRewardsView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "gift.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.secondary)
                Text("Rewards Store")
                    .font(.title)
                    .fontWeight(.bold)
                Text("Coming in next MVP iteration")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Rewards")
        }
    }
}

// MARK: - Child Settings

struct ChildSettingsView: View {
    private let authService = AuthService.shared

    var body: some View {
        NavigationStack {
            List {
                Section("Profile") {
                    if let user = authService.currentUser {
                        HStack {
                            Text("Name")
                            Spacer()
                            Text(user.displayName)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section {
                    Button("Log Out", role: .destructive) {
                        authService.signOut()
                    }
                }
            }
            .navigationTitle("Me")
        }
    }
}

#Preview {
    ChildTabView()
}
