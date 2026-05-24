//
//  UserProfile+Mock.swift
//  BulbApp
//

import Foundation

extension UserProfile {
    static let mockCurrent = UserProfile(
        id: UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!,
        username: "@temvio",
        email: "vladimireally@gmail.com",
        avatarEmoji: "🦄",
        avatarColorHex: "CAA2FF",
        favoritesCount: 12,
        packsCount: 4
    )
}
