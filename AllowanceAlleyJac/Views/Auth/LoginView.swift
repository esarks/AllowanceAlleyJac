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
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showSignUp = false
    @State private var showChildLogin = false
    @State private var rememberMe = false

    private let authService = AuthService.shared

    // Purple gradient colors matching browser
    private let primaryColor = Color(red: 0.4, green: 0.49, blue: 0.92)
    private let secondaryColor = Color(red: 0.46, green: 0.29, blue: 0.64)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Logo/Header - matching browser style
                    VStack(spacing: 8) {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(primaryColor)

                        Text("AllowanceAlley")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(primaryColor)

                        Text("Sign in to your account")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)

                    // Role Toggle - matching browser style
                    HStack(spacing: 0) {
                        Button(action: {}) {
                            Text("Parent")
                                .fontWeight(.medium)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white)
                                .foregroundStyle(primaryColor)
                        }

                        Button(action: { showChildLogin = true }) {
                            Text("Child")
                                .fontWeight(.medium)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.clear)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .background(Color(.systemGray5))
                    .cornerRadius(8)
                    .padding(.horizontal)

                    // Login Form
                    VStack(spacing: 16) {
                        // Email
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.subheadline)
                                .fontWeight(.medium)

                            TextField("parent@example.com", text: $email)
                                .textFieldStyle(.roundedBorder)
                                .textContentType(.emailAddress)
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                        }

                        // Password
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.subheadline)
                                .fontWeight(.medium)

                            SecureField("Enter your password", text: $password)
                                .textFieldStyle(.roundedBorder)
                                .textContentType(.password)
                        }

                        // Remember Me
                        Toggle("Remember me", isOn: $rememberMe)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        if let error = errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.center)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                        }

                        // Sign In Button - matching browser gradient style
                        Button(action: login) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Sign In as Parent")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [primaryColor, secondaryColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(10)
                        .disabled(isLoading || email.isEmpty || password.isEmpty)
                        .opacity((email.isEmpty || password.isEmpty) ? 0.6 : 1.0)
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 40)

                    // Footer Links
                    VStack(spacing: 12) {
                        Button("I'm a Kid") {
                            showChildLogin = true
                        }
                        .foregroundStyle(primaryColor)

                        HStack {
                            Text("New family?")
                                .foregroundStyle(.secondary)
                            Button("Create one") {
                                showSignUp = true
                            }
                            .foregroundStyle(primaryColor)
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
