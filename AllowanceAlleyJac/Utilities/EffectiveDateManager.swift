//
//  EffectiveDateManager.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import Foundation

/// Manages the effective date for testing purposes.
/// Allows testing the app as if it were a different date.
@MainActor
@Observable
class EffectiveDateManager {
    static let shared = EffectiveDateManager()

    private var customDate: Date?

    private init() {}

    /// The current effective date - either custom or system date
    var currentDate: Date {
        customDate ?? Date()
    }

    /// Whether we're using the system date
    var isUsingSystemDate: Bool {
        customDate == nil
    }

    /// Set a custom effective date for testing
    func setDate(_ date: Date) {
        customDate = date
    }

    /// Clear custom date and use system date
    func useSystemDate() {
        customDate = nil
    }

    /// Format the effective date for API calls
    var effectiveDateString: String? {
        guard let date = customDate else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        return formatter.string(from: date)
    }
}
