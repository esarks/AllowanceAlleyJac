//
//  ChildLoginView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct ChildLoginView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var familyEmail = ""
    @State private var pin = ""
    @State private var useSystemDate = true
    @State private var effectiveDate = Date()
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let authService = AuthService.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "face.smiling.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.orange)

                    Text("Kid Login")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Ask a parent for your family email")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)

                Spacer()

                // Login Form
                VStack(spacing: 16) {
                    TextField("Family Email", text: $familyEmail)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)

                    SecureField("Your PIN", text: $pin)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)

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
                            Text("Enter")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundStyle(.white)
                    .cornerRadius(10)
                    .disabled(isLoading || familyEmail.isEmpty || pin.isEmpty)
                }
                .padding(.horizontal)

                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func login() {
        guard !familyEmail.isEmpty, !pin.isEmpty else { return }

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
                try await authService.childLogin(familyEmail: familyEmail, pin: pin)
                dismiss()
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
    ChildLoginView()
}
