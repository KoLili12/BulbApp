//
//  UserProfile.swift
//  BulbApp
//

import Foundation

struct UserProfile: Codable, Hashable, Identifiable {
    let id: UUID
    let username: String
    let email: String
    let avatarURL: String?
    let locale: String?
    let isVerified: Bool?

    var displayUsername: String {
        username.hasPrefix("@") ? username : "@\(username)"
    }

    var avatarEmoji: String { "🦄" }
    var avatarColorHex: String { "CAA2FF" }
}
