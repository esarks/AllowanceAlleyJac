# AllowanceAlleyJac iOS App - Build Plan

## Native SwiftUI Front-End for AllowanceAlley.com API

**Document Version:** 3.0
**Created:** December 6, 2025
**Target Platform:** iOS 17.0+
**Architecture:** Native SwiftUI UI + REST API Backend
**Backend:** AllowanceAlley.com (JAC REST API on Google Cloud)

---

## TABLE OF CONTENTS

1. [Executive Summary](#1-executive-summary)
2. [Architecture](#2-architecture)
3. [Project Configuration](#3-project-configuration)
4. [Data Models](#4-data-models)
5. [API Client](#5-api-client)
6. [Services](#6-services)
7. [Screen Inventory](#7-screen-inventory)
8. [Screen Designs](#8-screen-designs)
9. [Navigation Structure](#9-navigation-structure)
10. [Implementation Details](#10-implementation-details)
11. [App Store Requirements](#11-app-store-requirements)
12. [Testing Strategy](#12-testing-strategy)
13. [Implementation Phases](#13-implementation-phases)
14. [File Structure](#14-file-structure)

---

## 1. EXECUTIVE SUMMARY

### 1.1 Project Goal

Build a **native SwiftUI iOS application** that serves as the front-end for AllowanceAlley.com. The iOS app provides all user interface screens while the JAC backend on Google Cloud handles business logic, data storage, and API endpoints.

### 1.2 Division of Responsibilities

| Component | iOS App (Xcode/SwiftUI) | JAC Backend (Google Cloud) |
|-----------|-------------------------|---------------------------|
| User Interface | ✅ All screens built in SwiftUI | ❌ None |
| Navigation | ✅ TabView, NavigationStack | ❌ None |
| Forms & Input | ✅ TextField, buttons, pickers | ❌ None |
| Business Logic | ❌ None | ✅ All logic in JAC scripts |
| Database | ❌ None | ✅ PostgreSQL |
| Authentication | ✅ Calls API, stores token | ✅ Validates, issues JWT |
| Data Validation | ✅ Basic UI validation | ✅ Full server validation |
| Photo Storage | ✅ Uploads via API | ✅ Google Cloud Storage |

### 1.3 Key Benefits

- **100% App Store Compliant**: Fully native SwiftUI app
- **Fast & Responsive**: Native iOS performance
- **Offline Capable**: Can cache data locally
- **Platform Features**: Push notifications, Face ID, widgets possible
- **Single Backend**: Same API serves iOS, web, future Android

### 1.4 Screens to Build

| Category | Screens | Count |
|----------|---------|-------|
| Authentication | Login, SignUp, ChildLogin | 3 |
| Parent | Dashboard, Chores, Rewards, Settings | 4 |
| Parent Sheets | AddChild, AddChore, AddReward, Approvals | 4 |
| Child | MyChores, MyRewards, MyPoints, Settings | 4 |
| Shared | Loading, Error, Empty states | 3 |
| **Total** | | **18** |

---

## 2. ARCHITECTURE

### 2.1 System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        iOS App                                   │
│                    (SwiftUI Native)                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│   │    Views     │  │  ViewModels  │  │      Services        │  │
│   │   (SwiftUI)  │◄─┤ (Observable) │◄─┤  (API + Auth + etc)  │  │
│   └──────────────┘  └──────────────┘  └──────────────────────┘  │
│          │                 │                     │               │
│          │                 │                     │               │
│          ▼                 ▼                     ▼               │
│   ┌─────────────────────────────────────────────────────────┐   │
│   │                     Data Models                          │   │
│   │   User, Family, FamilyMember, Chore, ChoreAssignment,   │   │
│   │   ChoreCompletion, Reward, Redemption, PointsLedger     │   │
│   └─────────────────────────────────────────────────────────┘   │
│                              │                                   │
└──────────────────────────────┼───────────────────────────────────┘
                               │
                               │ HTTPS REST API
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                   AllowanceAlley.com                             │
│                   (JAC on Google Cloud)                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   ┌──────────────────────────────────────────────────────────┐  │
│   │                    REST API Endpoints                     │  │
│   │  POST /api/auth/login          GET  /api/chores          │  │
│   │  POST /api/auth/register       POST /api/chores          │  │
│   │  POST /api/auth/child-login    POST /api/assignments     │  │
│   │  GET  /api/families/me         POST /api/completions     │  │
│   │  GET  /api/families/:id/members PUT /api/completions/:id │  │
│   │  POST /api/members             GET  /api/rewards         │  │
│   │  GET  /api/points/balance/:id  POST /api/redemptions     │  │
│   └──────────────────────────────────────────────────────────┘  │
│                              │                                   │
│   ┌──────────────────────────┴───────────────────────────────┐  │
│   │                    PostgreSQL Database                    │  │
│   │  families, family_members, chores, chore_assignments,    │  │
│   │  chore_completions, rewards, redemptions, points_ledger  │  │
│   └──────────────────────────────────────────────────────────┘  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### 2.2 App Layer Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      PRESENTATION LAYER                      │
│  ┌─────────────────────────────────────────────────────────┐│
│  │                    SwiftUI Views                        ││
│  │  LoginView, DashboardView, ChoresView, RewardsView...   ││
│  └─────────────────────────────────────────────────────────┘│
│                            │                                 │
│                            ▼                                 │
│  ┌─────────────────────────────────────────────────────────┐│
│  │                    View Models                          ││
│  │  AuthViewModel, DashboardViewModel, ChoresViewModel...  ││
│  └─────────────────────────────────────────────────────────┘│
└─────────────────────────────┬───────────────────────────────┘
                              │
┌─────────────────────────────▼───────────────────────────────┐
│                       SERVICE LAYER                          │
│  ┌───────────────┐ ┌───────────────┐ ┌───────────────────┐  │
│  │  AuthService  │ │ FamilyService │ │   ChoreService    │  │
│  └───────────────┘ └───────────────┘ └───────────────────┘  │
│  ┌───────────────┐ ┌───────────────┐ ┌───────────────────┐  │
│  │ RewardService │ │ PointsService │ │  StorageService   │  │
│  └───────────────┘ └───────────────┘ └───────────────────┘  │
└─────────────────────────────┬───────────────────────────────┘
                              │
┌─────────────────────────────▼───────────────────────────────┐
│                      NETWORK LAYER                           │
│  ┌─────────────────────────────────────────────────────────┐│
│  │                     APIClient                           ││
│  │  - HTTP methods (GET, POST, PUT, DELETE)                ││
│  │  - Token management                                     ││
│  │  - Error handling                                       ││
│  │  - Request/Response encoding                            ││
│  └─────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────┘
```

---

## 3. PROJECT CONFIGURATION

### 3.1 Xcode Project Settings

```
Project: AllowanceAlleyJac
├── Bundle Identifier: com.esarks.AllowanceAlleyJac
├── Version: 1.0.0
├── Build: 1
├── Deployment Target: iOS 17.0
├── Devices: iPhone + iPad (Universal)
├── Orientations: Portrait (primary), Landscape (iPad)
└── Swift Version: 5.9+
```

### 3.2 Info.plist

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "...">
<plist version="1.0">
<dict>
    <!-- Camera for chore photos -->
    <key>NSCameraUsageDescription</key>
    <string>AllowanceAlley needs camera access to take photos of completed chores.</string>

    <!-- Photo Library -->
    <key>NSPhotoLibraryUsageDescription</key>
    <string>AllowanceAlley needs photo library access to select chore completion photos.</string>

    <!-- Face ID -->
    <key>NSFaceIDUsageDescription</key>
    <string>AllowanceAlley uses Face ID for quick parent login.</string>

    <!-- Background Modes for Push -->
    <key>UIBackgroundModes</key>
    <array>
        <string>remote-notification</string>
    </array>
</dict>
</plist>
```

### 3.3 Capabilities

Enable in Xcode → Signing & Capabilities:

- [x] Push Notifications
- [x] Background Modes → Remote notifications
- [x] Keychain Sharing (for secure token storage)

---

## 4. DATA MODELS

### 4.1 User Model

**File:** `Models/AppUser.swift`

```swift
import Foundation

enum UserRole: String, Codable {
    case parent
    case child
}

struct AppUser: Codable, Equatable {
    let id: String
    let email: String
    let role: UserRole
    let familyId: String
    let name: String?        // For children
    var token: String?
    var tokenExpiration: Date?

    var isTokenValid: Bool {
        guard let exp = tokenExpiration else { return false }
        return exp > Date()
    }
}
```

### 4.2 Family Model

**File:** `Models/Family.swift`

```swift
import Foundation

struct Family: Codable, Identifiable {
    let id: String
    let ownerId: String
    let ownerEmail: String?
    let name: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case ownerId = "owner_id"
        case ownerEmail = "owner_email"
        case name
        case createdAt = "created_at"
    }
}
```

### 4.3 FamilyMember Model

**File:** `Models/FamilyMember.swift`

```swift
import Foundation

struct FamilyMember: Codable, Identifiable {
    let id: String
    let familyId: String
    let userId: String?
    let childName: String?
    let age: Int?
    let role: UserRole
    let createdAt: Date

    var displayName: String {
        childName ?? "Parent"
    }

    // Points balance (fetched separately or included in response)
    var pointsBalance: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case familyId = "family_id"
        case userId = "user_id"
        case childName = "child_name"
        case age, role
        case createdAt = "created_at"
        case pointsBalance = "points_balance"
    }
}
```

### 4.4 Chore Model

**File:** `Models/Chore.swift`

```swift
import Foundation

struct Chore: Codable, Identifiable {
    let id: String
    let familyId: String
    let title: String
    let description: String?
    let points: Int
    let requirePhoto: Bool
    let recurrence: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case familyId = "family_id"
        case title, description, points
        case requirePhoto = "require_photo"
        case recurrence
        case createdAt = "created_at"
    }
}
```

### 4.5 ChoreAssignment Model

**File:** `Models/ChoreAssignment.swift`

```swift
import Foundation

struct ChoreAssignment: Codable, Identifiable {
    let id: String
    let familyId: String
    let choreId: String
    let memberId: String
    let dueDate: Date?
    let choreTitle: String
    let chorePoints: Int?
    let createdAt: Date

    // Completion status (joined from completions)
    var completion: ChoreCompletion?

    var isCompleted: Bool { completion != nil }
    var isPending: Bool { completion?.status == .pending }
    var isApproved: Bool { completion?.status == .approved }

    enum CodingKeys: String, CodingKey {
        case id
        case familyId = "family_id"
        case choreId = "chore_id"
        case memberId = "member_id"
        case dueDate = "due_date"
        case choreTitle = "chore_title"
        case chorePoints = "chore_points"
        case createdAt = "created_at"
        case completion
    }
}
```

### 4.6 ChoreCompletion Model

**File:** `Models/ChoreCompletion.swift`

```swift
import Foundation

enum CompletionStatus: String, Codable {
    case pending
    case approved
    case rejected
}

struct ChoreCompletion: Codable, Identifiable {
    let id: String
    let familyId: String
    let assignmentId: String
    let status: CompletionStatus
    let completedAt: Date
    let photoUrl: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case familyId = "family_id"
        case assignmentId = "assignment_id"
        case status
        case completedAt = "completed_at"
        case photoUrl = "photo_url"
        case createdAt = "created_at"
    }
}
```

### 4.7 Reward Model

**File:** `Models/Reward.swift`

```swift
import Foundation

struct Reward: Codable, Identifiable {
    let id: String
    let familyId: String
    let name: String
    let costPoints: Int
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case familyId = "family_id"
        case name
        case costPoints = "cost_points"
        case createdAt = "created_at"
    }
}
```

### 4.8 Redemption Model

**File:** `Models/Redemption.swift`

```swift
import Foundation

enum RedemptionStatus: String, Codable {
    case pending
    case approved
    case rejected
}

struct Redemption: Codable, Identifiable {
    let id: String
    let familyId: String
    let rewardId: String
    let memberId: String
    let status: RedemptionStatus
    let rewardName: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case familyId = "family_id"
        case rewardId = "reward_id"
        case memberId = "member_id"
        case status
        case rewardName = "reward_name"
        case createdAt = "created_at"
    }
}
```

### 4.9 PointsTransaction Model

**File:** `Models/PointsTransaction.swift`

```swift
import Foundation

enum PointsEvent: String, Codable {
    case choreApproved = "chore_approved"
    case redemptionApproved = "redemption_approved"
    case manualAdjust = "manual_adjust"
}

struct PointsTransaction: Codable, Identifiable {
    let id: String
    let familyId: String
    let memberId: String
    let delta: Int
    let reason: String?
    let event: PointsEvent
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case familyId = "family_id"
        case memberId = "member_id"
        case delta, reason, event
        case createdAt = "created_at"
    }
}

struct PointsBalance: Codable {
    let memberId: String
    let balance: Int
    let transactions: [PointsTransaction]

    enum CodingKeys: String, CodingKey {
        case memberId = "member_id"
        case balance, transactions
    }
}
```

---

## 5. API CLIENT

### 5.1 APIClient

**File:** `Services/APIClient.swift`

```swift
import Foundation

actor APIClient {
    static let shared = APIClient()

    private let baseURL = "https://allowancealley.com/api"
    private var token: String?

    private init() {}

    // MARK: - Token Management

    func setToken(_ token: String?) {
        self.token = token
    }

    // MARK: - HTTP Methods

    func get<T: Decodable>(_ endpoint: String) async throws -> T {
        try await request("GET", endpoint)
    }

    func post<T: Decodable, B: Encodable>(_ endpoint: String, body: B) async throws -> T {
        try await request("POST", endpoint, body: body)
    }

    func put<T: Decodable, B: Encodable>(_ endpoint: String, body: B) async throws -> T {
        try await request("PUT", endpoint, body: body)
    }

    func delete(_ endpoint: String) async throws {
        let _: EmptyResponse = try await request("DELETE", endpoint)
    }

    // MARK: - Core Request Method

    private func request<T: Decodable>(
        _ method: String,
        _ endpoint: String,
        body: (any Encodable)? = nil
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(T.self, from: data)
        case 401:
            throw APIError.unauthorized
        case 403:
            throw APIError.forbidden
        case 404:
            throw APIError.notFound
        case 422:
            if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                throw APIError.validationError(errorResponse.error.message)
            }
            throw APIError.validationError("Validation failed")
        case 500...599:
            throw APIError.serverError
        default:
            throw APIError.unknown(httpResponse.statusCode)
        }
    }

    // MARK: - File Upload

    func uploadImage(_ endpoint: String, imageData: Data, filename: String) async throws -> UploadResponse {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.uploadFailed
        }

        return try JSONDecoder().decode(UploadResponse.self, from: data)
    }
}

// MARK: - Supporting Types

struct EmptyResponse: Decodable {}

struct APIErrorResponse: Decodable {
    let success: Bool
    let error: APIErrorDetail
}

struct APIErrorDetail: Decodable {
    let code: String
    let message: String
}

struct UploadResponse: Decodable {
    let url: String
    let filename: String
}

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case forbidden
    case notFound
    case validationError(String)
    case serverError
    case uploadFailed
    case unknown(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid response"
        case .unauthorized: return "Please log in again"
        case .forbidden: return "Access denied"
        case .notFound: return "Not found"
        case .validationError(let msg): return msg
        case .serverError: return "Server error. Please try again."
        case .uploadFailed: return "Upload failed"
        case .unknown(let code): return "Error: \(code)"
        }
    }
}
```

### 5.2 API Endpoints Reference

**File:** `Services/APIEndpoints.swift`

```swift
enum APIEndpoints {
    // Authentication
    static let login = "/auth/login"
    static let register = "/auth/register"
    static let childLogin = "/auth/child-login"

    // Families
    static let familyMe = "/families/me"
    static func familyMembers(_ familyId: String) -> String {
        "/families/\(familyId)/members"
    }

    // Members
    static let members = "/members"
    static func member(_ id: String) -> String { "/members/\(id)" }

    // Chores
    static let chores = "/chores"
    static func chore(_ id: String) -> String { "/chores/\(id)" }

    // Assignments
    static let assignments = "/assignments"

    // Completions
    static let completions = "/completions"
    static func approveCompletion(_ id: String) -> String { "/completions/\(id)/approve" }
    static func rejectCompletion(_ id: String) -> String { "/completions/\(id)/reject" }

    // Rewards
    static let rewards = "/rewards"
    static func reward(_ id: String) -> String { "/rewards/\(id)" }

    // Redemptions
    static let redemptions = "/redemptions"
    static func approveRedemption(_ id: String) -> String { "/redemptions/\(id)/approve" }

    // Points
    static func pointsBalance(_ memberId: String) -> String { "/points/balance/\(memberId)" }
    static let pointsAdjust = "/points/adjust"

    // Storage
    static let upload = "/storage/upload"
}
```

---

## 6. SERVICES

### 6.1 AuthService

**File:** `Services/AuthService.swift`

```swift
import Foundation
import SwiftUI

@MainActor
@Observable
class AuthService {
    static let shared = AuthService()

    private(set) var currentUser: AppUser?
    private(set) var isLoading = false

    var isAuthenticated: Bool { currentUser != nil }
    var isParent: Bool { currentUser?.role == .parent }
    var isChild: Bool { currentUser?.role == .child }

    private let api = APIClient.shared
    private let keychain = KeychainHelper.shared

    private init() {
        Task { await loadStoredUser() }
    }

    // MARK: - Parent Auth

    func signUp(email: String, password: String, familyName: String) async throws {
        isLoading = true
        defer { isLoading = false }

        let request = SignUpRequest(email: email, password: password, familyName: familyName)
        let response: AuthResponse = try await api.post(APIEndpoints.register, body: request)
        await handleAuthResponse(response)
    }

    func login(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }

        let request = LoginRequest(email: email, password: password)
        let response: AuthResponse = try await api.post(APIEndpoints.login, body: request)
        await handleAuthResponse(response)
    }

    // MARK: - Child Auth

    func childLogin(familyEmail: String, pin: String) async throws {
        isLoading = true
        defer { isLoading = false }

        let pinHash = HashHelper.sha256(pin)
        let request = ChildLoginRequest(familyEmail: familyEmail, pinHash: pinHash)
        let response: AuthResponse = try await api.post(APIEndpoints.childLogin, body: request)
        await handleAuthResponse(response)
    }

    // MARK: - Sign Out

    func signOut() {
        currentUser = nil
        keychain.delete("user")
        keychain.delete("token")
        Task { await api.setToken(nil) }
    }

    // MARK: - Private

    private func handleAuthResponse(_ response: AuthResponse) async {
        let user = AppUser(
            id: response.userId,
            email: response.email,
            role: UserRole(rawValue: response.role) ?? .parent,
            familyId: response.familyId,
            name: response.name,
            token: response.token,
            tokenExpiration: ISO8601DateFormatter().date(from: response.expiresAt)
        )

        currentUser = user
        await api.setToken(response.token)

        // Persist
        if let data = try? JSONEncoder().encode(user) {
            keychain.save("user", data: data)
        }
    }

    private func loadStoredUser() async {
        guard let data = keychain.load("user"),
              let user = try? JSONDecoder().decode(AppUser.self, from: data),
              user.isTokenValid else { return }

        currentUser = user
        await api.setToken(user.token)
    }
}

// MARK: - Request/Response Types

struct SignUpRequest: Encodable {
    let email: String
    let password: String
    let familyName: String
}

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct ChildLoginRequest: Encodable {
    let familyEmail: String
    let pinHash: String
}

struct AuthResponse: Decodable {
    let userId: String
    let email: String
    let role: String
    let familyId: String
    let name: String?
    let token: String
    let expiresAt: String
}
```

### 6.2 FamilyService

**File:** `Services/FamilyService.swift`

```swift
import Foundation

@MainActor
@Observable
class FamilyService {
    static let shared = FamilyService()

    private(set) var family: Family?
    private(set) var members: [FamilyMember] = []
    private(set) var isLoading = false

    private let api = APIClient.shared

    var children: [FamilyMember] {
        members.filter { $0.role == .child }
    }

    func loadFamily() async throws {
        isLoading = true
        defer { isLoading = false }

        family = try await api.get(APIEndpoints.familyMe)
    }

    func loadMembers() async throws {
        guard let familyId = family?.id else { return }
        isLoading = true
        defer { isLoading = false }

        let response: MembersResponse = try await api.get(APIEndpoints.familyMembers(familyId))
        members = response.members
    }

    func addChild(name: String, age: Int?, pin: String?) async throws {
        let pinHash = pin.map { HashHelper.sha256($0) }
        let request = AddChildRequest(childName: name, age: age, pinHash: pinHash)
        let _: FamilyMember = try await api.post(APIEndpoints.members, body: request)
        try await loadMembers()
    }
}

struct MembersResponse: Decodable {
    let members: [FamilyMember]
}

struct AddChildRequest: Encodable {
    let childName: String
    let age: Int?
    let pinHash: String?
}
```

### 6.3 ChoreService

**File:** `Services/ChoreService.swift`

```swift
import Foundation

@MainActor
@Observable
class ChoreService {
    static let shared = ChoreService()

    private(set) var chores: [Chore] = []
    private(set) var assignments: [ChoreAssignment] = []
    private(set) var pendingApprovals: [ChoreCompletion] = []
    private(set) var isLoading = false

    private let api = APIClient.shared

    func loadChores(familyId: String) async throws {
        isLoading = true
        defer { isLoading = false }

        let response: ChoresResponse = try await api.get("\(APIEndpoints.chores)?familyId=\(familyId)")
        chores = response.chores
    }

    func loadAssignments(familyId: String, memberId: String? = nil) async throws {
        var endpoint = "\(APIEndpoints.assignments)?familyId=\(familyId)"
        if let memberId { endpoint += "&memberId=\(memberId)" }

        let response: AssignmentsResponse = try await api.get(endpoint)
        assignments = response.assignments
    }

    func createChore(title: String, description: String?, points: Int, requirePhoto: Bool) async throws {
        let request = CreateChoreRequest(
            title: title,
            description: description,
            points: points,
            requirePhoto: requirePhoto
        )
        let _: Chore = try await api.post(APIEndpoints.chores, body: request)
    }

    func assignChore(choreId: String, memberId: String, dueDate: Date?) async throws {
        let request = AssignChoreRequest(choreId: choreId, memberId: memberId, dueDate: dueDate)
        let _: ChoreAssignment = try await api.post(APIEndpoints.assignments, body: request)
    }

    func completeChore(assignmentId: String, photoUrl: String?) async throws {
        let request = CompleteChoreRequest(assignmentId: assignmentId, photoUrl: photoUrl)
        let _: ChoreCompletion = try await api.post(APIEndpoints.completions, body: request)
    }

    func approveCompletion(_ completionId: String) async throws {
        let _: ChoreCompletion = try await api.put(APIEndpoints.approveCompletion(completionId), body: EmptyBody())
    }

    func rejectCompletion(_ completionId: String) async throws {
        let _: ChoreCompletion = try await api.put(APIEndpoints.rejectCompletion(completionId), body: EmptyBody())
    }

    func loadPendingApprovals(familyId: String) async throws {
        let response: CompletionsResponse = try await api.get("\(APIEndpoints.completions)?familyId=\(familyId)&status=pending")
        pendingApprovals = response.completions
    }
}

struct ChoresResponse: Decodable { let chores: [Chore] }
struct AssignmentsResponse: Decodable { let assignments: [ChoreAssignment] }
struct CompletionsResponse: Decodable { let completions: [ChoreCompletion] }

struct CreateChoreRequest: Encodable {
    let title: String
    let description: String?
    let points: Int
    let requirePhoto: Bool
}

struct AssignChoreRequest: Encodable {
    let choreId: String
    let memberId: String
    let dueDate: Date?
}

struct CompleteChoreRequest: Encodable {
    let assignmentId: String
    let photoUrl: String?
}

struct EmptyBody: Encodable {}
```

### 6.4 RewardService

**File:** `Services/RewardService.swift`

```swift
import Foundation

@MainActor
@Observable
class RewardService {
    static let shared = RewardService()

    private(set) var rewards: [Reward] = []
    private(set) var redemptions: [Redemption] = []
    private(set) var isLoading = false

    private let api = APIClient.shared

    func loadRewards(familyId: String) async throws {
        isLoading = true
        defer { isLoading = false }

        let response: RewardsResponse = try await api.get("\(APIEndpoints.rewards)?familyId=\(familyId)")
        rewards = response.rewards
    }

    func createReward(name: String, costPoints: Int) async throws {
        let request = CreateRewardRequest(name: name, costPoints: costPoints)
        let _: Reward = try await api.post(APIEndpoints.rewards, body: request)
    }

    func requestRedemption(rewardId: String, memberId: String) async throws {
        let request = RedemptionRequest(rewardId: rewardId, memberId: memberId)
        let _: Redemption = try await api.post(APIEndpoints.redemptions, body: request)
    }

    func approveRedemption(_ redemptionId: String) async throws {
        let _: Redemption = try await api.put(APIEndpoints.approveRedemption(redemptionId), body: EmptyBody())
    }
}

struct RewardsResponse: Decodable { let rewards: [Reward] }

struct CreateRewardRequest: Encodable {
    let name: String
    let costPoints: Int
}

struct RedemptionRequest: Encodable {
    let rewardId: String
    let memberId: String
}
```

### 6.5 PointsService

**File:** `Services/PointsService.swift`

```swift
import Foundation

@MainActor
@Observable
class PointsService {
    static let shared = PointsService()

    private(set) var balances: [String: Int] = [:]  // memberId -> balance
    private(set) var transactions: [String: [PointsTransaction]] = [:]

    private let api = APIClient.shared

    func loadBalance(memberId: String) async throws -> PointsBalance {
        let balance: PointsBalance = try await api.get(APIEndpoints.pointsBalance(memberId))
        balances[memberId] = balance.balance
        transactions[memberId] = balance.transactions
        return balance
    }

    func adjustPoints(memberId: String, delta: Int, reason: String) async throws {
        let request = AdjustPointsRequest(memberId: memberId, delta: delta, reason: reason)
        let _: PointsTransaction = try await api.post(APIEndpoints.pointsAdjust, body: request)
    }

    func getBalance(for memberId: String) -> Int {
        balances[memberId] ?? 0
    }
}

struct AdjustPointsRequest: Encodable {
    let memberId: String
    let delta: Int
    let reason: String
}
```

### 6.6 Utility: KeychainHelper

**File:** `Utilities/KeychainHelper.swift`

```swift
import Foundation
import Security

class KeychainHelper {
    static let shared = KeychainHelper()
    private let service = "com.esarks.AllowanceAlleyJac"

    func save(_ key: String, data: Data) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    func load(_ key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        return result as? Data
    }

    func delete(_ key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
```

### 6.7 Utility: HashHelper

**File:** `Utilities/HashHelper.swift`

```swift
import Foundation
import CryptoKit

enum HashHelper {
    static func sha256(_ input: String) -> String {
        let data = Data(input.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
```

---

## 7. SCREEN INVENTORY

### 7.1 Complete Screen List

| # | Screen | File | Description |
|---|--------|------|-------------|
| **Authentication** ||||
| 1 | Login | `LoginView.swift` | Parent email/password login |
| 2 | Sign Up | `SignUpView.swift` | Parent registration with family name |
| 3 | Child Login | `ChildLoginView.swift` | Family email + 4-digit PIN |
| **Parent Screens** ||||
| 4 | Dashboard | `ParentDashboardView.swift` | Family overview, stats, quick actions |
| 5 | Chores | `ParentChoresView.swift` | List chores, manage assignments |
| 6 | Rewards | `ParentRewardsView.swift` | List rewards, manage catalog |
| 7 | Settings | `ParentSettingsView.swift` | Account, notifications, sign out |
| **Parent Sheets** ||||
| 8 | Add Child | `AddChildSheet.swift` | Create child with name, age, PIN |
| 9 | Add Chore | `AddChoreSheet.swift` | Create chore, assign to children |
| 10 | Add Reward | `AddRewardSheet.swift` | Create reward with point cost |
| 11 | Approvals | `ApprovalsSheet.swift` | Review pending completions |
| 12 | Adjust Points | `AdjustPointsSheet.swift` | Manual point adjustment |
| **Child Screens** ||||
| 13 | My Chores | `ChildChoresView.swift` | View assigned chores, mark complete |
| 14 | My Rewards | `ChildRewardsView.swift` | Browse rewards, request redemption |
| 15 | My Points | `ChildPointsView.swift` | Balance and transaction history |
| 16 | Settings | `ChildSettingsView.swift` | Profile, sign out |
| **Child Sheets** ||||
| 17 | Complete Chore | `CompleteChoreSheet.swift` | Photo capture, submit completion |
| **Shared** ||||
| 18 | Loading | `LoadingView.swift` | Full-screen loading indicator |

### 7.2 Screen Flow Diagram

```
                    ┌─────────────────┐
                    │   App Launch    │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │  Check Auth     │
                    │  (stored token) │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │              │              │
              ▼              ▼              ▼
        ┌──────────┐  ┌──────────┐  ┌──────────┐
        │  Login   │  │  Parent  │  │  Child   │
        │  Screen  │  │  Tabs    │  │  Tabs    │
        └────┬─────┘  └────┬─────┘  └────┬─────┘
             │             │             │
    ┌────────┼────────┐    │             │
    ▼        ▼        ▼    │             │
┌───────┐┌───────┐┌───────┐│             │
│Sign Up││Parent ││Child  ││             │
│Screen ││Login  ││Login  ││             │
└───┬───┘└───┬───┘└───┬───┘│             │
    │        │        │    │             │
    └────────┴────────┴────┘             │
             │                           │
             ▼                           │
    ┌─────────────────┐                  │
    │  Parent Tabs    │◄─────────────────┘
    ├─────────────────┤         (based on role)
    │ 🏠 Dashboard    │
    │ 📋 Chores       │
    │ 🎁 Rewards      │
    │ ⚙️ Settings     │
    └────────┬────────┘
             │
    ┌────────┴────────────────────┐
    │  Sheets (modals):           │
    │  • Add Child                │
    │  • Add Chore                │
    │  • Add Reward               │
    │  • Approvals                │
    │  • Adjust Points            │
    └─────────────────────────────┘


    ┌─────────────────┐
    │  Child Tabs     │
    ├─────────────────┤
    │ 📋 My Chores    │
    │ 🎁 My Rewards   │
    │ 💰 My Points    │
    │ ⚙️ Settings     │
    └────────┬────────┘
             │
    ┌────────┴────────────────────┐
    │  Sheets (modals):           │
    │  • Complete Chore (photo)   │
    └─────────────────────────────┘
```

---

## 8. SCREEN DESIGNS

### 8.1 Login Screen

```
┌─────────────────────────────────────────┐
│                                         │
│              💰                         │
│         AllowanceAlley                  │
│                                         │
│    ┌─────────────────────────────┐      │
│    │ Email                       │      │
│    └─────────────────────────────┘      │
│    ┌─────────────────────────────┐      │
│    │ Password                    │      │
│    └─────────────────────────────┘      │
│                                         │
│    ┌─────────────────────────────┐      │
│    │         Sign In             │      │ ← Blue button
│    └─────────────────────────────┘      │
│                                         │
│         Don't have an account?          │
│           Create Account                │ ← Link
│                                         │
│    ─────────── or ───────────           │
│                                         │
│         Sign in as Child                │ ← Link
│                                         │
└─────────────────────────────────────────┘
```

### 8.2 Parent Dashboard

```
┌─────────────────────────────────────────┐
│ Dashboard                          ⚙️   │
├─────────────────────────────────────────┤
│                                         │
│ Smith Family                            │
│                                         │
│ ┌─────────────┐ ┌─────────────┐        │
│ │Active Chores│ │  Pending    │        │
│ │    5/10     │ │  Approvals  │        │
│ │ ████████░░  │ │      3      │        │
│ └─────────────┘ └─────────────┘        │
│                                         │
│ Quick Actions                           │
│ ┌───────────┐ ┌───────────┐            │
│ │  👤 Add   │ │  ➕ Add   │            │
│ │   Child   │ │   Chore   │            │
│ └───────────┘ └───────────┘            │
│ ┌───────────┐ ┌───────────┐            │
│ │  🎁 Add   │ │  ✓ Review │            │
│ │  Reward   │ │   (3)     │ ← Badge    │
│ └───────────┘ └───────────┘            │
│                                         │
│ Family Members                          │
│ ┌─────────────────────────────────────┐│
│ │ 👤 Alice                    35 pts  ││
│ │    Child, Age 10                    ││
│ └─────────────────────────────────────┘│
│ ┌─────────────────────────────────────┐│
│ │ 👤 Bob                      20 pts  ││
│ │    Child, Age 8                     ││
│ └─────────────────────────────────────┘│
│                                         │
├─────────────────────────────────────────┤
│  🏠      📋      🎁      ⚙️            │
│ Home   Chores  Rewards  Settings        │
└─────────────────────────────────────────┘
```

### 8.3 Parent Chores Screen

```
┌─────────────────────────────────────────┐
│ Chores                             ➕   │
├─────────────────────────────────────────┤
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ ⚠️  3 Pending Approvals      →     ││ ← Tappable
│ └─────────────────────────────────────┘│
│                                         │
│ All Chores                              │
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ Clean Room                          ││
│ │ Organize toys and make bed          ││
│ │ 10 points  •  📷 Photo required     ││
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ Take Out Trash                      ││
│ │ 5 points                            ││
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ Walk the Dog                        ││
│ │ 15 points  •  📷 Photo required     ││
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ Do Homework                         ││
│ │ 20 points                           ││
│ └─────────────────────────────────────┘│
│                                         │
├─────────────────────────────────────────┤
│  🏠      📋      🎁      ⚙️            │
└─────────────────────────────────────────┘
```

### 8.4 Add Chore Sheet

```
┌─────────────────────────────────────────┐
│ Cancel       Add Chore            Save  │
├─────────────────────────────────────────┤
│                                         │
│ Chore Details                           │
│ ┌─────────────────────────────────────┐│
│ │ Title                               ││
│ └─────────────────────────────────────┘│
│ ┌─────────────────────────────────────┐│
│ │ Description (optional)              ││
│ │                                     ││
│ └─────────────────────────────────────┘│
│                                         │
│ Points                                  │
│ ┌─────────────────────────────────────┐│
│ │      ─        10        ＋          ││ ← Stepper
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ 📷  Require photo proof        🔘   ││ ← Toggle
│ └─────────────────────────────────────┘│
│                                         │
│ Assign to Children                      │
│ ┌─────────────────────────────────────┐│
│ │ ☑️  Alice                           ││
│ │ ☐   Bob                             ││
│ └─────────────────────────────────────┘│
│                                         │
│ Due Date                                │
│ ┌─────────────────────────────────────┐│
│ │ 📅  Tomorrow                        ││
│ └─────────────────────────────────────┘│
│                                         │
└─────────────────────────────────────────┘
```

### 8.5 Approvals Sheet

```
┌─────────────────────────────────────────┐
│ Done           Approvals                │
├─────────────────────────────────────────┤
│                                         │
│ 3 Pending Approvals                     │
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ Clean Room                          ││
│ │ Alice  •  Oct 22, 3:30 PM           ││
│ │ 10 points                           ││
│ │                                     ││
│ │ 📷 [Photo thumbnail]                ││
│ │                                     ││
│ │ ┌─────────┐  ┌─────────┐           ││
│ │ │ Reject  │  │ Approve │           ││
│ │ └─────────┘  └─────────┘           ││
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ Take Out Trash                      ││
│ │ Bob  •  Oct 22, 4:15 PM             ││
│ │ 5 points                            ││
│ │                                     ││
│ │ ┌─────────┐  ┌─────────┐           ││
│ │ │ Reject  │  │ Approve │           ││
│ │ └─────────┘  └─────────┘           ││
│ └─────────────────────────────────────┘│
│                                         │
└─────────────────────────────────────────┘
```

### 8.6 Child Chores Screen

```
┌─────────────────────────────────────────┐
│ My Chores                               │
├─────────────────────────────────────────┤
│                                         │
│ 💰 My Points: 35                        │
│                                         │
│ Today's Chores                          │
│ ┌─────────────────────────────────────┐│
│ │ Clean Room                          ││
│ │ Organize toys and make bed          ││
│ │ Due: Today  •  10 points            ││
│ │                                     ││
│ │         ┌───────────────┐           ││
│ │         │   Complete    │           ││ ← Blue button
│ │         └───────────────┘           ││
│ └─────────────────────────────────────┘│
│                                         │
│ Upcoming                                │
│ ┌─────────────────────────────────────┐│
│ │ Take Out Trash              ✓       ││ ← Green check
│ │ Completed  •  5 points              ││    (pending)
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ Walk the Dog                        ││
│ │ Due: Tomorrow  •  15 points         ││
│ │                                     ││
│ │         ┌───────────────┐           ││
│ │         │   Complete    │           ││
│ │         └───────────────┘           ││
│ └─────────────────────────────────────┘│
│                                         │
├─────────────────────────────────────────┤
│  📋      🎁      💰      ⚙️            │
│ Chores  Rewards Points  Settings        │
└─────────────────────────────────────────┘
```

### 8.7 Complete Chore Sheet

```
┌─────────────────────────────────────────┐
│ Cancel     Complete Chore        Submit │
├─────────────────────────────────────────┤
│                                         │
│ Clean Room                              │
│ Organize toys and make bed              │
│                                         │
│ 📷 Photo Required                       │
│                                         │
│ ┌─────────────────────────────────────┐│
│ │                                     ││
│ │                                     ││
│ │         [Photo Preview]             ││
│ │                                     ││
│ │                                     ││
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────┐  ┌─────────────┐       │
│ │  📷 Camera  │  │ 🖼 Library  │       │
│ └─────────────┘  └─────────────┘       │
│                                         │
│ Your photo will be sent to your         │
│ parent for approval.                    │
│                                         │
│ Points: 10                              │
│                                         │
└─────────────────────────────────────────┘
```

### 8.8 Child Rewards Screen

```
┌─────────────────────────────────────────┐
│ Rewards                                 │
├─────────────────────────────────────────┤
│                                         │
│ 💰 My Points: 35                        │
│                                         │
│ Available Rewards                       │
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ 🍦  Ice Cream Trip                  ││
│ │ 25 points                           ││
│ │                      ┌────────────┐ ││
│ │                      │   Redeem   │ ││ ← Blue
│ │                      └────────────┘ ││
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ 🎬  Movie Night                     ││
│ │ 50 points                           ││
│ │                      ┌────────────┐ ││
│ │                      │   Redeem   │ ││ ← Disabled
│ │                      └────────────┘ ││    (not enough)
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ 🎮  30 Min Extra Screen Time        ││
│ │ 15 points                           ││
│ │                      ┌────────────┐ ││
│ │                      │   Redeem   │ ││
│ │                      └────────────┘ ││
│ └─────────────────────────────────────┘│
│                                         │
├─────────────────────────────────────────┤
│  📋      🎁      💰      ⚙️            │
└─────────────────────────────────────────┘
```

### 8.9 Child Points Screen

```
┌─────────────────────────────────────────┐
│ My Points                               │
├─────────────────────────────────────────┤
│                                         │
│           ┌─────────────────┐           │
│           │                 │           │
│           │       35        │           │
│           │     points      │           │
│           │                 │           │
│           └─────────────────┘           │
│                                         │
│ Recent Activity                         │
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ ＋10  Clean Room                    ││
│ │       Oct 22, 2025                  ││
│ │       Chore approved                ││
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ ＋5   Take Out Trash                ││
│ │       Oct 21, 2025                  ││
│ │       Chore approved                ││
│ └─────────────────────────────────────┘│
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ −25  Ice Cream Trip                 ││ ← Red
│ │       Oct 20, 2025                  ││
│ │       Reward redeemed               ││
│ └─────────────────────────────────────┘│
│                                         │
├─────────────────────────────────────────┤
│  📋      🎁      💰      ⚙️            │
└─────────────────────────────────────────┘
```

---

## 9. NAVIGATION STRUCTURE

### 9.1 App Entry Point

**File:** `AllowanceAlleyJacApp.swift`

```swift
import SwiftUI

@main
struct AllowanceAlleyJacApp: App {
    @State private var authService = AuthService.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(authService)
        }
    }
}
```

### 9.2 Root View (Auth Router)

**File:** `Views/RootView.swift`

```swift
import SwiftUI

struct RootView: View {
    @Environment(AuthService.self) private var auth

    var body: some View {
        Group {
            if auth.isAuthenticated {
                if auth.isParent {
                    ParentTabView()
                } else {
                    ChildTabView()
                }
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: auth.isAuthenticated)
    }
}
```

### 9.3 Parent Tab View

**File:** `Views/Parent/ParentTabView.swift`

```swift
import SwiftUI

struct ParentTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ParentDashboardView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            ParentChoresView()
                .tabItem {
                    Label("Chores", systemImage: "checklist")
                }
                .tag(1)

            ParentRewardsView()
                .tabItem {
                    Label("Rewards", systemImage: "gift.fill")
                }
                .tag(2)

            ParentSettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
    }
}
```

### 9.4 Child Tab View

**File:** `Views/Child/ChildTabView.swift`

```swift
import SwiftUI

struct ChildTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ChildChoresView()
                .tabItem {
                    Label("Chores", systemImage: "checklist")
                }
                .tag(0)

            ChildRewardsView()
                .tabItem {
                    Label("Rewards", systemImage: "gift.fill")
                }
                .tag(1)

            ChildPointsView()
                .tabItem {
                    Label("Points", systemImage: "dollarsign.circle.fill")
                }
                .tag(2)

            ChildSettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
    }
}
```

---

## 10. IMPLEMENTATION DETAILS

### 10.1 Login View

**File:** `Views/Auth/LoginView.swift`

```swift
import SwiftUI

struct LoginView: View {
    @Environment(AuthService.self) private var auth

    @State private var email = ""
    @State private var password = ""
    @State private var showSignUp = false
    @State private var showChildLogin = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                // Logo
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue)

                Text("AllowanceAlley")
                    .font(.largeTitle.bold())

                // Form
                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textContentType(.password)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal, 32)

                // Error
                if let error = errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.caption)
                }

                // Sign In Button
                Button {
                    Task { await signIn() }
                } label: {
                    if auth.isLoading {
                        ProgressView()
                    } else {
                        Text("Sign In")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(email.isEmpty || password.isEmpty || auth.isLoading)
                .padding(.horizontal, 32)

                // Links
                VStack(spacing: 12) {
                    Button("Don't have an account? Create Account") {
                        showSignUp = true
                    }
                    .font(.subheadline)

                    Divider()
                        .frame(width: 200)

                    Button("Sign in as Child") {
                        showChildLogin = true
                    }
                    .font(.subheadline)
                }

                Spacer()
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
            .navigationDestination(isPresented: $showChildLogin) {
                ChildLoginView()
            }
        }
    }

    private func signIn() async {
        errorMessage = nil
        do {
            try await auth.login(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

### 10.2 Parent Dashboard View

**File:** `Views/Parent/ParentDashboardView.swift`

```swift
import SwiftUI

struct ParentDashboardView: View {
    @Environment(AuthService.self) private var auth
    @State private var familyService = FamilyService.shared
    @State private var choreService = ChoreService.shared

    @State private var showAddChild = false
    @State private var showAddChore = false
    @State private var showAddReward = false
    @State private var showApprovals = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Family Name
                    if let family = familyService.family {
                        Text(family.name)
                            .font(.title2.bold())
                            .padding(.horizontal)
                    }

                    // Stats
                    HStack(spacing: 12) {
                        StatCard(
                            title: "Active Chores",
                            value: "\(choreService.chores.count)",
                            color: .blue
                        )
                        StatCard(
                            title: "Pending",
                            value: "\(choreService.pendingApprovals.count)",
                            color: .orange
                        )
                    }
                    .padding(.horizontal)

                    // Quick Actions
                    Text("Quick Actions")
                        .font(.headline)
                        .padding(.horizontal)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        QuickActionButton(icon: "person.badge.plus", title: "Add Child", color: .green) {
                            showAddChild = true
                        }
                        QuickActionButton(icon: "plus.circle", title: "Add Chore", color: .blue) {
                            showAddChore = true
                        }
                        QuickActionButton(icon: "gift", title: "Add Reward", color: .purple) {
                            showAddReward = true
                        }
                        QuickActionButton(icon: "checkmark.circle", title: "Review", color: .orange, badge: choreService.pendingApprovals.count) {
                            showApprovals = true
                        }
                    }
                    .padding(.horizontal)

                    // Family Members
                    Text("Family Members")
                        .font(.headline)
                        .padding(.horizontal)

                    ForEach(familyService.children) { child in
                        FamilyMemberRow(member: child)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Dashboard")
            .refreshable {
                await loadData()
            }
            .task {
                await loadData()
            }
            .sheet(isPresented: $showAddChild) {
                AddChildSheet()
            }
            .sheet(isPresented: $showAddChore) {
                AddChoreSheet()
            }
            .sheet(isPresented: $showAddReward) {
                AddRewardSheet()
            }
            .sheet(isPresented: $showApprovals) {
                ApprovalsSheet()
            }
        }
    }

    private func loadData() async {
        guard let familyId = auth.currentUser?.familyId else { return }
        try? await familyService.loadFamily()
        try? await familyService.loadMembers()
        try? await choreService.loadChores(familyId: familyId)
        try? await choreService.loadPendingApprovals(familyId: familyId)
    }
}
```

### 10.3 Shared Components

**File:** `Views/Components/StatCard.swift`

```swift
import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title.bold())
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
```

**File:** `Views/Components/QuickActionButton.swift`

```swift
import SwiftUI

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    var badge: Int = 0
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundStyle(color)

                    if badge > 0 {
                        Text("\(badge)")
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(5)
                            .background(Color.red)
                            .clipShape(Circle())
                            .offset(x: 10, y: -10)
                    }
                }
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity, minHeight: 80)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
```

**File:** `Views/Components/FamilyMemberRow.swift`

```swift
import SwiftUI

struct FamilyMemberRow: View {
    let member: FamilyMember

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.blue.opacity(0.2))
                .frame(width: 44, height: 44)
                .overlay {
                    Text(member.displayName.prefix(1).uppercased())
                        .font(.headline)
                        .foregroundStyle(.blue)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(member.displayName)
                    .font(.headline)
                if let age = member.age {
                    Text("Age \(age)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text("\(member.pointsBalance ?? 0) pts")
                .font(.subheadline.bold())
                .foregroundStyle(.blue)
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
```

---

## 11. APP STORE REQUIREMENTS

### 11.1 App Store Connect

| Field | Value |
|-------|-------|
| App Name | AllowanceAlley |
| Subtitle | Family Chores & Rewards |
| Bundle ID | com.esarks.AllowanceAlleyJac |
| Category | Lifestyle / Family |
| Price | Free |
| Rating | 4+ |

### 11.2 Screenshots Needed

- iPhone 6.9" (1320 x 2868)
- iPhone 6.5" (1284 x 2778)
- iPad Pro 12.9" (2048 x 2732)

**5 Scenes:**
1. Parent Dashboard
2. Chore Management
3. Child's Chore List
4. Rewards Screen
5. Points History

### 11.3 App Description

```
AllowanceAlley makes managing family chores and allowances fun and easy!

FOR PARENTS:
• Create chores with custom point values
• Assign chores to children with due dates
• Require photo proof of completion
• Approve completions and award points
• Create rewards for children to redeem
• Track all points and transactions

FOR CHILDREN:
• View assigned chores in a simple list
• Mark chores complete with photo proof
• Track points balance in real-time
• Browse and redeem rewards
• See complete transaction history

KEY FEATURES:
• Simple PIN login for kids (no email needed)
• Photo proof keeps kids accountable
• Push notifications for new assignments
• Secure family data isolation
• Works offline for viewing data

Teach children responsibility while making household tasks fun!
```

### 11.4 Privacy Policy

Required at `https://allowancealley.com/privacy`

---

## 12. TESTING STRATEGY

### 12.1 Test Checklist

**Authentication:**
- [ ] Parent sign up creates account and family
- [ ] Parent login returns JWT token
- [ ] Child PIN login works
- [ ] Invalid credentials show error
- [ ] Sign out clears session

**Parent Features:**
- [ ] Dashboard loads family data
- [ ] Add child with name/age/PIN
- [ ] Create chore with points
- [ ] Assign chore to child
- [ ] View pending approvals
- [ ] Approve completion awards points
- [ ] Reject completion works
- [ ] Create reward
- [ ] Approve redemption deducts points

**Child Features:**
- [ ] View assigned chores
- [ ] Complete chore with photo
- [ ] View rewards list
- [ ] Request redemption
- [ ] View points balance
- [ ] View transaction history

**Edge Cases:**
- [ ] Network error handling
- [ ] Empty states display correctly
- [ ] Loading states show
- [ ] Token expiration handled

---

## 13. IMPLEMENTATION PHASES

### Phase 1: Foundation (Days 1-2)

- [ ] Set up Xcode project structure
- [ ] Create all data models
- [ ] Implement APIClient
- [ ] Implement KeychainHelper
- [ ] Implement HashHelper
- [ ] Create AuthService

**Milestone:** Can make authenticated API calls

### Phase 2: Authentication UI (Days 2-3)

- [ ] LoginView
- [ ] SignUpView
- [ ] ChildLoginView
- [ ] RootView (auth routing)

**Milestone:** Users can log in and out

### Phase 3: Parent Features (Days 3-5)

- [ ] ParentTabView
- [ ] ParentDashboardView
- [ ] ParentChoresView
- [ ] ParentRewardsView
- [ ] ParentSettingsView
- [ ] AddChildSheet
- [ ] AddChoreSheet
- [ ] AddRewardSheet
- [ ] ApprovalsSheet
- [ ] FamilyService
- [ ] ChoreService
- [ ] RewardService

**Milestone:** Parents can manage everything

### Phase 4: Child Features (Days 5-6)

- [ ] ChildTabView
- [ ] ChildChoresView
- [ ] ChildRewardsView
- [ ] ChildPointsView
- [ ] ChildSettingsView
- [ ] CompleteChoreSheet (with photo)
- [ ] PointsService

**Milestone:** Children can use the app

### Phase 5: Polish (Days 6-7)

- [ ] Loading states
- [ ] Error handling
- [ ] Empty states
- [ ] Pull-to-refresh
- [ ] App icon
- [ ] Launch screen

**Milestone:** Production ready

### Phase 6: App Store (Days 7-8)

- [ ] Screenshots
- [ ] App description
- [ ] Privacy policy
- [ ] TestFlight upload
- [ ] App Store submission

**Milestone:** Submitted for review

---

## 14. FILE STRUCTURE

```
AllowanceAlleyJac/
├── AllowanceAlleyJac.xcodeproj/
│
├── AllowanceAlleyJac/
│   │
│   ├── App/
│   │   └── AllowanceAlleyJacApp.swift
│   │
│   ├── Models/
│   │   ├── AppUser.swift
│   │   ├── Family.swift
│   │   ├── FamilyMember.swift
│   │   ├── Chore.swift
│   │   ├── ChoreAssignment.swift
│   │   ├── ChoreCompletion.swift
│   │   ├── Reward.swift
│   │   ├── Redemption.swift
│   │   └── PointsTransaction.swift
│   │
│   ├── Services/
│   │   ├── APIClient.swift
│   │   ├── APIEndpoints.swift
│   │   ├── AuthService.swift
│   │   ├── FamilyService.swift
│   │   ├── ChoreService.swift
│   │   ├── RewardService.swift
│   │   └── PointsService.swift
│   │
│   ├── Utilities/
│   │   ├── KeychainHelper.swift
│   │   └── HashHelper.swift
│   │
│   ├── Views/
│   │   ├── RootView.swift
│   │   │
│   │   ├── Auth/
│   │   │   ├── LoginView.swift
│   │   │   ├── SignUpView.swift
│   │   │   └── ChildLoginView.swift
│   │   │
│   │   ├── Parent/
│   │   │   ├── ParentTabView.swift
│   │   │   ├── ParentDashboardView.swift
│   │   │   ├── ParentChoresView.swift
│   │   │   ├── ParentRewardsView.swift
│   │   │   ├── ParentSettingsView.swift
│   │   │   └── Sheets/
│   │   │       ├── AddChildSheet.swift
│   │   │       ├── AddChoreSheet.swift
│   │   │       ├── AddRewardSheet.swift
│   │   │       ├── ApprovalsSheet.swift
│   │   │       └── AdjustPointsSheet.swift
│   │   │
│   │   ├── Child/
│   │   │   ├── ChildTabView.swift
│   │   │   ├── ChildChoresView.swift
│   │   │   ├── ChildRewardsView.swift
│   │   │   ├── ChildPointsView.swift
│   │   │   ├── ChildSettingsView.swift
│   │   │   └── Sheets/
│   │   │       └── CompleteChoreSheet.swift
│   │   │
│   │   └── Components/
│   │       ├── StatCard.swift
│   │       ├── QuickActionButton.swift
│   │       ├── FamilyMemberRow.swift
│   │       ├── ChoreRow.swift
│   │       ├── RewardRow.swift
│   │       ├── TransactionRow.swift
│   │       ├── LoadingView.swift
│   │       ├── EmptyStateView.swift
│   │       └── PhotoPicker.swift
│   │
│   ├── Resources/
│   │   ├── Assets.xcassets/
│   │   │   ├── AppIcon.appiconset/
│   │   │   ├── AccentColor.colorset/
│   │   │   └── Colors/
│   │   └── Info.plist
│   │
│   └── Preview Content/
│       └── Preview Assets.xcassets/
│
├── AllowanceAlleyJacTests/
│   └── AllowanceAlleyJacTests.swift
│
├── AllowanceAlleyJacUITests/
│   └── AllowanceAlleyJacUITests.swift
│
└── BuildPlan.md
```

---

## SUMMARY

This iOS app is a **native SwiftUI front-end** that:

1. **Provides all UI screens** (18 total views)
2. **Calls the JAC REST API** at AllowanceAlley.com
3. **Handles authentication** with JWT tokens
4. **Manages state** via Observable services
5. **Is 100% App Store compliant** (fully native)

The JAC backend handles all business logic and data storage. The iOS app is purely a presentation layer.

**Estimated Timeline:** 7-8 days to App Store submission

---

**Document Version:** 3.0
**Last Updated:** December 6, 2025
