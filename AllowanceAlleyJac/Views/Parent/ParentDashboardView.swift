//
//  ParentDashboardView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct ParentDashboardView: View {
    private let authService = AuthService.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome Header
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.green)

                        Text("Welcome, \(authService.currentUser?.familyName ?? "Parent")!")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Successfully logged in")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)

                    // User Info Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Account Info")
                            .font(.headline)

                        if let user = authService.currentUser {
                            InfoRow(label: "Email", value: user.email ?? "-")
                            InfoRow(label: "Family", value: user.familyName ?? "-")
                            InfoRow(label: "Role", value: user.role.rawValue.capitalized)
                            InfoRow(label: "User ID", value: String(user.id.prefix(8)) + "...")
                            InfoRow(label: "Family ID", value: String(user.familyId.prefix(8)) + "...")
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)

                    // API Status Card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("API Status")
                            .font(.headline)

                        Label("Auth API: Working", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)

                        Text("Note: Family & Chores API endpoints return HTML instead of JSON. This needs to be fixed on the JAC server.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)

                    // Effective Date Status
                    if !EffectiveDateManager.shared.isUsingSystemDate {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Testing Mode", systemImage: "calendar.badge.clock")
                                .font(.headline)
                                .foregroundStyle(.orange)

                            Text("Effective Date: \(EffectiveDateManager.shared.currentDate, style: .date)")
                                .font(.subheadline)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(16)
                        .padding(.horizontal)
                    }

                    Spacer(minLength: 40)
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .monospaced()
        }
    }
}

#Preview {
    ParentDashboardView()
}
