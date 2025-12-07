//
//  EmailVerificationView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/7/25.
//

import SwiftUI

struct EmailVerificationView: View {
    let email: String
    let onVerified: () -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var code = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showErrorAlert = false
    @State private var showSuccessAlert = false

    private let authService = AuthService.shared

    private var isCodeValid: Bool {
        code.count == 6 && code.allSatisfy { $0.isNumber }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("A 6-digit verification code has been sent to:")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(email)
                        .font(.headline)
                }

                Section("Enter Verification Code") {
                    TextField("6-digit code", text: $code)
                        .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .font(.title2.monospaced())
                        .multilineTextAlignment(.center)
                        .onChange(of: code) { _, newValue in
                            // Limit to 6 digits
                            if newValue.count > 6 {
                                code = String(newValue.prefix(6))
                            }
                            // Remove non-digits
                            code = code.filter { $0.isNumber }
                        }
                }

                Section {
                    Button(action: verifyCode) {
                        if isLoading {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Text("Verify Email")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                    }
                    .disabled(!isCodeValid || isLoading)
                }

                Section {
                    Text("Didn't receive the code? Check your spam folder or try registering again.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Verify Email")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Verification Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage ?? "An error occurred")
            }
            .alert("Email Verified", isPresented: $showSuccessAlert) {
                Button("OK") {
                    onVerified()
                    dismiss()
                }
            } message: {
                Text("Your email has been verified. Please log in with your email and password.")
            }
        }
    }

    private func verifyCode() {
        guard isCodeValid else { return }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                try await authService.verifyEmail(email: email, code: code)
                showSuccessAlert = true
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
    EmailVerificationView(email: "test@example.com") {
        print("Verified!")
    }
}
