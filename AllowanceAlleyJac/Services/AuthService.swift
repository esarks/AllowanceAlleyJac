//
//  AuthService.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import Foundation

@MainActor
@Observable
class AuthService {
    static let shared = AuthService()

    private(set) var currentUser: AppUser?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    var isAuthenticated: Bool { currentUser != nil }
    var isParent: Bool { currentUser?.role == .parent }
    var isChild: Bool { currentUser?.role == .child }

    private init() {
        // Check for existing session on init
        Task {
            await restoreSession()
        }
    }

    // MARK: - Parent Login

    func login(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        let request = LoginRequest(email: email, password: password)
        let response: APIResponse<LoginData> = try await APIClient.shared.post("/auth/login", body: request)

        await APIClient.shared.setToken(response.data.token)

        currentUser = AppUser(
            id: response.data.user.id,
            email: response.data.user.email,
            familyName: response.data.user.familyName,
            childName: nil,
            role: response.data.user.role,
            familyId: response.data.user.familyId,
            token: response.data.token
        )

        // Use effectiveDate from login response if present, otherwise fetch it
        if let dateString = response.data.effectiveDate,
           let date = parseEffectiveDate(dateString) {
            EffectiveDateManager.shared.setDate(date)
            print("DEBUG - Using effectiveDate from login response: \(dateString)")
        } else {
            // Fallback to fetching from /effective-date endpoint
            await fetchEffectiveDate()
        }
    }

    // MARK: - Child Login

    /// Fetch list of children for a family by parent email (no auth required)
    func fetchChildren(forFamilyEmail email: String) async throws -> [FamilyChildrenResponse.ChildInfo] {
        let response: FamilyChildrenResponse = try await APIClient.shared.getRaw("/family-children?email=\(email.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? email)")

        if let error = response.error {
            throw APIError.serverError(message: error)
        }

        return response.children ?? []
    }

    func childLogin(familyEmail: String, childId: String, pin: String) async throws {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        // Server expects raw PIN, it will hash it
        let request = ChildLoginRequest(familyEmail: familyEmail, childId: childId, pin: pin)
        let response: APIResponse<ChildLoginData> = try await APIClient.shared.post("/auth/child-login", body: request)

        await APIClient.shared.setToken(response.data.token)

        currentUser = AppUser(
            id: response.data.user.id,
            email: response.data.user.email,
            familyName: nil,
            childName: response.data.user.childName,
            role: response.data.user.role,
            familyId: response.data.user.familyId,
            token: response.data.token
        )

        // Use effectiveDate from login response if present, otherwise fetch it
        if let dateString = response.data.effectiveDate,
           let date = parseEffectiveDate(dateString) {
            EffectiveDateManager.shared.setDate(date)
            print("DEBUG - Using effectiveDate from child login response: \(dateString)")
        } else {
            // Fallback to fetching from /effective-date endpoint
            await fetchEffectiveDate()
        }
    }

    // MARK: - Registration

    /// Register a new family account
    /// Returns RegisterData with requiresVerification=true - user must verify email before logging in
    func register(email: String, password: String, familyName: String) async throws -> RegisterData {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        let request = RegisterRequest(
            email: email,
            password: password,
            familyName: familyName
        )
        let response: APIResponse<RegisterData> = try await APIClient.shared.post("/auth/register", body: request)

        // Registration now requires email verification - don't set user yet
        return response.data
    }

    /// Verify email with 6-digit code sent to user's email
    /// Does not log in the user - they must log in manually after verification
    func verifyEmail(email: String, code: String) async throws {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        let request = VerifyEmailRequest(email: email, code: code)
        // Just verify - don't store token or set currentUser
        // User will need to log in after verification
        let _: APIResponse<VerifyEmailData> = try await APIClient.shared.post("/auth/verify-email", body: request)
    }

    // MARK: - Sign Out

    func signOut() {
        currentUser = nil
        Task {
            await APIClient.shared.setToken(nil)
        }
    }

    // MARK: - Session Restoration

    private func restoreSession() async {
        guard let token = await APIClient.shared.getToken() else { return }

        // Validate token by fetching user profile
        do {
            let response: APIResponse<LoginData.UserInfo> = try await APIClient.shared.get("/auth/me")
            currentUser = AppUser(
                id: response.data.id,
                email: response.data.email,
                familyName: response.data.familyName,
                childName: nil,
                role: response.data.role,
                familyId: response.data.familyId,
                token: token
            )

            // Fetch effective date from server
            await fetchEffectiveDate()
        } catch {
            // Token invalid, clear it
            await APIClient.shared.setToken(nil)
        }
    }

    // MARK: - Effective Date

    /// Fetch effective date (requires authentication)
    func fetchEffectiveDate() async {
        do {
            let response: APIResponse<EffectiveDateData> = try await APIClient.shared.get("/effective-date")
            if let dateString = response.data.effectiveDate,
               let date = parseEffectiveDate(dateString) {
                EffectiveDateManager.shared.setDate(date)
            } else if response.data.isUsingSystemDate {
                EffectiveDateManager.shared.useSystemDate()
            }
        } catch {
            // If we can't fetch effective date, use system date
            print("DEBUG - Failed to fetch effective date: \(error)")
        }
    }

    /// Fetch effective date from public endpoint (no auth required)
    /// This matches the browser behavior where the login page pre-fills the date
    func fetchEffectiveDatePublic() async {
        do {
            // This endpoint should return the most recent EFFECTIVE_DATE_* without auth
            let response: APIResponse<EffectiveDateData> = try await APIClient.shared.get("/effective-date")
            if let dateString = response.data.effectiveDate,
               let date = parseEffectiveDate(dateString) {
                EffectiveDateManager.shared.setDate(date)
                print("DEBUG - Fetched public effective date: \(dateString)")
            } else if response.data.isUsingSystemDate {
                EffectiveDateManager.shared.useSystemDate()
                print("DEBUG - Using system date (no effective date set)")
            }
        } catch {
            // If we can't fetch effective date, use system date
            print("DEBUG - Failed to fetch public effective date: \(error)")
            EffectiveDateManager.shared.useSystemDate()
        }
    }

    func setEffectiveDate(_ date: Date) async throws {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: date)

        let request = SetEffectiveDateRequest(effectiveDate: dateString)
        let _: APIResponse<EffectiveDateResponse> = try await APIClient.shared.post("/effective-date", body: request)
        EffectiveDateManager.shared.setDate(date)
    }

    func clearEffectiveDate() async throws {
        try await APIClient.shared.delete("/effective-date")
        EffectiveDateManager.shared.useSystemDate()
    }

    // MARK: - Private Helpers

    private func parseEffectiveDate(_ dateString: String) -> Date? {
        // Parse yyyy-MM-dd format in LOCAL timezone to avoid off-by-one day issues
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current  // Use local timezone, not UTC
        return formatter.date(from: dateString)
    }
}

// MARK: - Effective Date Types

struct EffectiveDateData: Decodable {
    let effectiveDate: String?
    let isUsingSystemDate: Bool
}

struct SetEffectiveDateRequest: Encodable {
    let effectiveDate: String
}

struct EffectiveDateResponse: Decodable {
    let effectiveDate: String
    let message: String
}
