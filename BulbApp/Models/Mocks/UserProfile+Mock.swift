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
        avatarURL: nil,
        locale: "en",
        isVerified: true
    )
}
