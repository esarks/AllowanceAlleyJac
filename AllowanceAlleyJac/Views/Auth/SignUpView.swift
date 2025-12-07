//
//  SignUpView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var familyName = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showErrorAlert = false
    @State private var showVerificationSheet = false
    @State private var registeredEmail: String?

    private let authService = AuthService.shared

    private var isFormValid: Bool {
        !email.isEmpty &&
        !password.isEmpty &&
        password == confirmPassword &&
        !familyName.isEmpty &&
        password.count >= 6
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Family Info") {
                    TextField("Family Name (e.g., The Smiths)", text: $familyName)
                        .textContentType(.organizationName)
                }

                Section("Account") {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)

                    SecureField("Password (min 6 characters)", text: $password)
                        .textContentType(.newPassword)

                    SecureField("Confirm Password", text: $confirmPassword)
                        .textContentType(.newPassword)
                }

                Section {
                    Button(action: signUp) {
                        if isLoading {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Text("Create Family Account")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                    }
                    .disabled(!isFormValid || isLoading)
                }
            }
            .navigationTitle("Sign Up")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Registration Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage ?? "An error occurred")
            }
            .sheet(isPresented: $showVerificationSheet) {
                if let email = registeredEmail {
                    EmailVerificationView(email: email) {
                        // Verification successful - dismiss SignUpView
                        dismiss()
                    }
                }
            }
        }
    }

    private func signUp() {
        guard isFormValid else { return }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                let result = try await authService.register(
                    email: email,
                    password: password,
                    familyName: familyName
                )

                // Registration successful - show verification screen
                if result.requiresVerification {
                    registeredEmail = result.email
                    showVerificationSheet = true
                }
            } catch let error as APIError {
                errorMessage = error.errorDescription
                showErrorAlert = true
            } catch {
                errorMessage = error.localizedDescription
                showErrorAlert = true
            }
            isLoading = false
        }
    }
}

#Preview {
    SignUpView()
}
