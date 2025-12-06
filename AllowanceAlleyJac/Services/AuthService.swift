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
    }

    // MARK: - Child Login

    func childLogin(familyEmail: String, pin: String) async throws {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        // Server expects raw PIN, it will hash it
        let request = ChildLoginRequest(familyEmail: familyEmail, pin: pin)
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
    }

    // MARK: - Registration

    func register(email: String, password: String, familyName: String) async throws {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        let request = RegisterRequest(
            email: email,
            password: password,
            familyName: familyName
        )
        let response: APIResponse<RegisterData> = try await APIClient.shared.post("/auth/register", body: request)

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
        } catch {
            // Token invalid, clear it
            await APIClient.shared.setToken(nil)
        }
    }
}
