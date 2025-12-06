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

/// Actual data inside: { "token": "...", "user": {...} }
struct LoginData: Decodable {
    let token: String
    let user: UserInfo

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
    let pin: String
}

/// Actual data for child login
struct ChildLoginData: Decodable {
    let token: String
    let user: ChildUserInfo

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

/// Actual data for registration
struct RegisterData: Decodable {
    let token: String
    let user: LoginData.UserInfo
    let family: FamilyInfo

    struct FamilyInfo: Decodable {
        let id: String
        let name: String
        let ownerId: String?
    }
}
