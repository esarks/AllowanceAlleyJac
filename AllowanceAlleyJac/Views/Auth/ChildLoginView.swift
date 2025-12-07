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
    @State private var children: [FamilyChildrenResponse.ChildInfo] = []
    @State private var selectedChild: FamilyChildrenResponse.ChildInfo?
    @State private var pin1 = ""
    @State private var pin2 = ""
    @State private var pin3 = ""
    @State private var pin4 = ""
    @State private var isLoading = false
    @State private var isLoadingChildren = false
    @State private var errorMessage: String?
    @State private var lastLoadedEmail = ""
    @State private var debounceTask: Task<Void, Never>?

    @FocusState private var focusedField: PinField?

    private let authService = AuthService.shared

    enum PinField: Hashable {
        case pin1, pin2, pin3, pin4
    }

    private var fullPin: String {
        pin1 + pin2 + pin3 + pin4
    }

    private var canLogin: Bool {
        !familyEmail.isEmpty && selectedChild != nil && fullPin.count == 4
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header - matching browser style
                    VStack(spacing: 8) {
                        Image(systemName: "face.smiling.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(Color(red: 0.4, green: 0.49, blue: 0.92)) // Match browser purple

                        Text("AllowanceAlley")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(Color(red: 0.4, green: 0.49, blue: 0.92))

                        Text("Sign in to your account")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)

                    // Login Form
                    VStack(spacing: 20) {
                        // Parent's Email
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Parent's Email")
                                .font(.subheadline)
                                .fontWeight(.medium)

                            TextField("parent@example.com", text: $familyEmail)
                                .textFieldStyle(.roundedBorder)
                                .textContentType(.emailAddress)
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                                .onChange(of: familyEmail) { _, newValue in
                                    // Clear children when email changes
                                    if !children.isEmpty && newValue != lastLoadedEmail {
                                        children = []
                                        selectedChild = nil
                                        lastLoadedEmail = ""
                                    }
                                    // Auto-load children when email looks complete
                                    if newValue.contains("@") && newValue.contains(".") {
                                        loadChildrenDebounced()
                                    }
                                }
                                .onSubmit {
                                    loadChildren()
                                }

                            Text("Enter your parent's email address")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            if isLoadingChildren {
                                HStack {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Loading...")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        // Child Selection - shown after loading children
                        if !children.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Who are you?")
                                    .font(.subheadline)
                                    .fontWeight(.medium)

                                Picker("Select your name", selection: $selectedChild) {
                                    Text("Select your name").tag(nil as FamilyChildrenResponse.ChildInfo?)
                                    ForEach(children) { child in
                                        Text(child.name).tag(child as FamilyChildrenResponse.ChildInfo?)
                                    }
                                }
                                .pickerStyle(.menu)
                                .frame(maxWidth: .infinity)
                                .padding(12)
                                .background(Color(.systemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color(.systemGray4), lineWidth: 2)
                                )
                            }
                        }

                        // PIN Entry - 4 individual boxes
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Enter your 4-digit PIN")
                                .font(.subheadline)
                                .fontWeight(.medium)

                            HStack(spacing: 12) {
                                PinDigitField(text: $pin1, focused: $focusedField, field: .pin1)
                                    .onChange(of: pin1) { _, newValue in
                                        if newValue.count == 1 {
                                            focusedField = .pin2
                                        }
                                    }

                                PinDigitField(text: $pin2, focused: $focusedField, field: .pin2)
                                    .onChange(of: pin2) { _, newValue in
                                        if newValue.count == 1 {
                                            focusedField = .pin3
                                        } else if newValue.isEmpty {
                                            focusedField = .pin1
                                        }
                                    }

                                PinDigitField(text: $pin3, focused: $focusedField, field: .pin3)
                                    .onChange(of: pin3) { _, newValue in
                                        if newValue.count == 1 {
                                            focusedField = .pin4
                                        } else if newValue.isEmpty {
                                            focusedField = .pin2
                                        }
                                    }

                                PinDigitField(text: $pin4, focused: $focusedField, field: .pin4)
                                    .onChange(of: pin4) { _, newValue in
                                        if newValue.count == 1 {
                                            focusedField = nil
                                        } else if newValue.isEmpty {
                                            focusedField = .pin3
                                        }
                                    }
                            }
                            .frame(maxWidth: .infinity)

                            Text("Ask your parent if you forgot your PIN")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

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
                                Text("Sign In as Child")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.4, green: 0.49, blue: 0.92),
                                    Color(red: 0.46, green: 0.29, blue: 0.64)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(10)
                        .disabled(isLoading || !canLogin)
                        .opacity(canLogin ? 1.0 : 0.6)
                    }
                    .padding(.horizontal)

                    // Footer
                    VStack(spacing: 12) {
                        Button("Parent login") {
                            dismiss()
                        }
                        .foregroundStyle(Color(red: 0.4, green: 0.49, blue: 0.92))
                    }
                    .padding(.bottom, 24)
                }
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

    private func loadChildrenDebounced() {
        // Cancel any pending debounce
        debounceTask?.cancel()

        // Don't reload if we already loaded for this email
        guard familyEmail != lastLoadedEmail else { return }

        // Debounce: wait 500ms after user stops typing
        debounceTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                loadChildren()
            }
        }
    }

    private func loadChildren() {
        guard !familyEmail.isEmpty, familyEmail.contains("@") else { return }
        guard familyEmail != lastLoadedEmail else { return }

        isLoadingChildren = true
        errorMessage = nil
        lastLoadedEmail = familyEmail

        Task {
            do {
                children = try await authService.fetchChildren(forFamilyEmail: familyEmail)
                if children.isEmpty {
                    errorMessage = "No children found for this email"
                }
            } catch let error as APIError {
                errorMessage = error.errorDescription
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoadingChildren = false
        }
    }

    private func login() {
        guard let child = selectedChild, fullPin.count == 4 else { return }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                try await authService.childLogin(familyEmail: familyEmail, childId: child.id, pin: fullPin)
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

// MARK: - PIN Digit Field

struct PinDigitField: View {
    @Binding var text: String
    var focused: FocusState<ChildLoginView.PinField?>.Binding
    let field: ChildLoginView.PinField

    var body: some View {
        SecureField("", text: $text)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .font(.system(size: 24, weight: .bold))
            .frame(width: 50, height: 60)
            .background(Color(.systemBackground))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        focused.wrappedValue == field
                            ? Color(red: 0.4, green: 0.49, blue: 0.92)
                            : Color(.systemGray4),
                        lineWidth: 2
                    )
            )
            .focused(focused, equals: field)
            .onChange(of: text) { _, newValue in
                // Limit to 1 digit and only numbers
                if newValue.count > 1 {
                    text = String(newValue.suffix(1))
                }
                text = text.filter { $0.isNumber }
            }
    }
}

#Preview {
    ChildLoginView()
}
