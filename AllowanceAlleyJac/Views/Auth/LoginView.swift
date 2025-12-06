//
//  LoginView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var useSystemDate = true
    @State private var effectiveDate = Date()
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showSignUp = false
    @State private var showChildLogin = false

    private let authService = AuthService.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Logo/Header
                    VStack(spacing: 8) {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(.green)

                        Text("Allowance Alley")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Family Chore & Rewards")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)

                    // Login Form
                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.emailAddress)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)

                        SecureField("Password", text: $password)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.password)

                        // Effective Date Section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Test Effective Date")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Toggle("Use current system date", isOn: $useSystemDate)
                                .font(.subheadline)

                            if !useSystemDate {
                                DatePicker(
                                    "Select date",
                                    selection: $effectiveDate,
                                    displayedComponents: .date
                                )
                                .datePickerStyle(.compact)
                            }

                            Text("Uncheck to test with a specific date")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(10)

                        if let error = errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.center)
                        }

                        Button(action: login) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Sign In")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundStyle(.white)
                        .cornerRadius(10)
                        .disabled(isLoading || email.isEmpty || password.isEmpty)
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 40)

                    // Footer Links
                    VStack(spacing: 12) {
                        Button("I'm a Kid") {
                            showChildLogin = true
                        }
                        .foregroundStyle(.blue)

                        HStack {
                            Text("New family?")
                                .foregroundStyle(.secondary)
                            Button("Sign Up") {
                                showSignUp = true
                            }
                            .foregroundStyle(.green)
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
            .sheet(isPresented: $showSignUp) {
                SignUpView()
            }
            .sheet(isPresented: $showChildLogin) {
                ChildLoginView()
            }
        }
    }

    private func login() {
        guard !email.isEmpty, !password.isEmpty else { return }

        isLoading = true
        errorMessage = nil

        // Store the effective date for testing
        if !useSystemDate {
            EffectiveDateManager.shared.setDate(effectiveDate)
        } else {
            EffectiveDateManager.shared.useSystemDate()
        }

        Task {
            do {
                try await authService.login(email: email, password: password)
            } catch let error as APIError {
                errorMessage = error.errorDescription
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

#Preview {
    LoginView()
}
