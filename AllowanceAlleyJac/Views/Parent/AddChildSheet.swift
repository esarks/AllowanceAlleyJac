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
    @State private var birthdateText = ""
    @State private var birthdate: Date?
    @State private var showDatePicker = false
    @State private var pin = ""
    @State private var confirmPin = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    let familyId: String
    let onAdd: (FamilyMember) -> Void

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        return formatter
    }()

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

                    HStack {
                        TextField("Birthdate (YYYY-MM-DD)", text: $birthdateText)
                            .keyboardType(.numbersAndPunctuation)
                            .onChange(of: birthdateText) { _, newValue in
                                // Try to parse the date as user types
                                if let date = dateFormatter.date(from: newValue) {
                                    birthdate = date
                                }
                            }

                        Button(action: { showDatePicker.toggle() }) {
                            Image(systemName: "calendar")
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.borderless)
                    }

                    if showDatePicker {
                        DatePicker(
                            "Select birthdate",
                            selection: Binding(
                                get: { birthdate ?? Date() },
                                set: { newDate in
                                    birthdate = newDate
                                    birthdateText = dateFormatter.string(from: newDate)
                                }
                            ),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                    }

                    Text("Optional - used to calculate age")
                        .font(.caption)
                        .foregroundStyle(.secondary)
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
                // Use birthdate text if valid, otherwise nil
                let birthdateString = birthdateText.isEmpty ? nil : birthdateText
                let request = AddMemberRequest(childName: childName, birthdate: birthdateString, pin: pin)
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
