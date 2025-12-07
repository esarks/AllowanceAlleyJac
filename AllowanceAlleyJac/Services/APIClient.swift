//
//  APIClient.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int, String?)
    case decodingError(Error, String?)
    case networkError(Error)
    case unauthorized
    case serverError(message: String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let code, let message):
            return message ?? "HTTP Error \(code)"
        case .decodingError(let error, let rawResponse):
            if let raw = rawResponse {
                print("DEBUG - Raw response: \(raw)")
            }
            return "Failed to decode response: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .unauthorized:
            return "Session expired. Please log in again."
        case .serverError(let message):
            return message
        }
    }
}

actor APIClient {
    static let shared = APIClient()

    private let baseURL = "https://allowancealley.com/api"
    private var token: String?

    // API uses camelCase, so no key conversion needed
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private init() {
        // Load token from Keychain on init
        if let savedToken = KeychainHelper.shared.getToken() {
            self.token = savedToken
        }
    }

    func setToken(_ token: String?) {
        self.token = token
        if let token = token {
            KeychainHelper.shared.saveToken(token)
        } else {
            KeychainHelper.shared.deleteToken()
        }
    }

    func getToken() -> String? {
        return token
    }

    // MARK: - HTTP Methods

    func get<T: Decodable>(_ endpoint: String) async throws -> T {
        return try await request("GET", endpoint)
    }

    /// GET request that returns the raw JSON response (not wrapped in APIResponse)
    func getRaw<T: Decodable>(_ endpoint: String) async throws -> T {
        return try await request("GET", endpoint)
    }

    func post<T: Decodable, B: Encodable>(_ endpoint: String, body: B) async throws -> T {
        return try await request("POST", endpoint, body: body)
    }

    func put<T: Decodable, B: Encodable>(_ endpoint: String, body: B) async throws -> T {
        return try await request("PUT", endpoint, body: body)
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
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            print("DEBUG - Sending Authorization header with token: \(token.prefix(20))...")
        } else {
            print("DEBUG - No token available for \(endpoint)")
        }

        if let body = body {
            let jsonData = try encoder.encode(body)
            request.httpBody = jsonData
            // Debug: print request body
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("DEBUG - Request to \(endpoint): \(jsonString)")
            }
        }

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        // Debug: print raw response
        let rawResponse = String(data: data, encoding: .utf8)
        print("DEBUG - Response from \(endpoint) [\(httpResponse.statusCode)]: \(rawResponse ?? "nil")")

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.decodingError(error, rawResponse)
            }
        case 401:
            throw APIError.unauthorized
        default:
            let message = try? decoder.decode(ErrorResponse.self, from: data).message
            throw APIError.httpError(httpResponse.statusCode, message)
        }
    }
}

// MARK: - Helper Types

private struct EmptyResponse: Decodable {}

/// Server error response format: {"success": false, "error": {"code": "...", "message": "..."}}
private struct ErrorResponse: Decodable {
    let success: Bool?
    let error: ErrorDetail?

    struct ErrorDetail: Decodable {
        let code: String?
        let message: String?
    }

    var message: String? {
        error?.message
    }
}
