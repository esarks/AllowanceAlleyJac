//
//  AddChildSheet.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct AddChildSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var childName = ""
    @State private var age = ""
    @State private var pin = ""
    @State private var confirmPin = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    let familyId: String
    let onAdd: (FamilyMember) -> Void

    private var isFormValid: Bool {
        !childName.isEmpty &&
        pin.count == 4 &&
        pin == confirmPin &&
        pin.allSatisfy { $0.isNumber }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Child Info") {
                    TextField("Child's Name", text: $childName)
                        .textContentType(.name)

                    TextField("Age (optional)", text: $age)
                        .keyboardType(.numberPad)
                }

                Section("PIN Code") {
                    SecureField("4-digit PIN", text: $pin)
                        .keyboardType(.numberPad)

                    SecureField("Confirm PIN", text: $confirmPin)
                        .keyboardType(.numberPad)

                    Text("Your child will use this PIN to log in")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Button(action: addChild) {
                        if isLoading {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Text("Add Child")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                    }
                    .disabled(!isFormValid || isLoading)
                }
            }
            .navigationTitle("Add Child")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func addChild() {
        guard isFormValid else { return }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                let ageInt = Int(age)
                let request = AddMemberRequest(childName: childName, age: ageInt, pin: pin)
                let response: AddMemberResponse = try await APIClient.shared.post("/families/\(familyId)/members", body: request)
                onAdd(response.member)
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
    AddChildSheet(familyId: "test-id") { _ in }
}
