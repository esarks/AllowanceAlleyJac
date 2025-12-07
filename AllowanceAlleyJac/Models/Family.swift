//
//  Family.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import Foundation

/// GET /api/families/me returns Family directly
struct Family: Codable, Identifiable {
    let id: String
    let name: String
    let ownerId: String
    let ownerEmail: String?
    let createdAt: String?
}

/// GET /api/families/:id/members returns { "members": [...] }
struct FamilyMembersResponse: Decodable {
    let members: [FamilyMember]
}

struct FamilyMember: Codable, Identifiable {
    let id: String
    let familyId: String
    let childName: String?
    let age: Int?
    let role: UserRole
    let createdAt: String?

    var isParent: Bool { role == .parent }
    var isChild: Bool { role == .child }

    var displayName: String {
        childName ?? "Parent"
    }
}

struct AddMemberRequest: Encodable {
    let childName: String
    let birthdate: String?
    let pin: String
}

/// POST /api/families/:id/members returns the created member
struct AddMemberResponse: Decodable {
    let member: FamilyMember
}
