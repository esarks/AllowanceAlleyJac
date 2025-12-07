//
//  AppUser.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import Foundation

enum UserRole: String, Codable {
    case parent
    case child
}

struct AppUser: Codable, Identifiable {
    let id: String
    let email: String?
    let familyName: String?
    let childName: String?
    let role: UserRole
    let familyId: String
    let token: String

    var isParent: Bool { role == .parent }
    var isChild: Bool { role == .child }

    var displayName: String {
        familyName ?? childName ?? email ?? "User"
    }
}

// MARK: - Generic API Response Wrapper

/// All API responses are wrapped: { "success": true, "data": {...} }
struct APIResponse<T: Decodable>: Decodable {
    let success: Bool
    let data: T
}

// MARK: - Auth Request/Response Types

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

/// Actual data inside: { "token": "...", "user": {...}, "effectiveDate": "2025-12-07" }
struct LoginData: Decodable {
    let token: String
    let user: UserInfo
    let effectiveDate: String?  // Optional - returned if a test date is saved

    struct UserInfo: Decodable {
        let id: String
        let email: String
        let role: UserRole
        let familyId: String
        let familyName: String?
    }
}

/// Child login sends raw PIN, server hashes it
struct ChildLoginRequest: Encodable {
    let familyEmail: String
    let childId: String
    let pin: String
}

// MARK: - Family Children Types

/// Response from /api/family-children?email=...
struct FamilyChildrenResponse: Decodable {
    let success: Bool
    let familyId: String?
    let children: [ChildInfo]?
    let error: String?

    struct ChildInfo: Decodable, Identifiable, Hashable {
        let id: String
        let name: String
    }
}

/// Actual data for child login
struct ChildLoginData: Decodable {
    let token: String
    let user: ChildUserInfo
    let effectiveDate: String?  // Optional - returned if a test date is saved

    struct ChildUserInfo: Decodable {
        let id: String
        let email: String?
        let role: UserRole
        let familyId: String
        let childName: String
    }
}

struct RegisterRequest: Encodable {
    let email: String
    let password: String
    let familyName: String
}

/// Registration response - now requires email verification
/// Server returns: {"success":true,"data":{"requiresVerification":true,"email":"...","familyId":"...","familyName":"...","message":"..."}}
struct RegisterData: Decodable {
    let requiresVerification: Bool
    let email: String
    let familyId: String
    let familyName: String
    let message: String
}

/// Email verification request
struct VerifyEmailRequest: Encodable {
    let email: String
    let code: String
}

/// Email verification response - returns token on success
struct VerifyEmailData: Decodable {
    let token: String
    let user: LoginData.UserInfo
}
