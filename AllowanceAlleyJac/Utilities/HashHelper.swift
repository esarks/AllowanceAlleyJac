//
//  HashHelper.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import Foundation
import CryptoKit

struct HashHelper {
    /// Hash a PIN using SHA256 to match the JAC backend's expected format
    static func hashPIN(_ pin: String) -> String {
        let data = Data(pin.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
