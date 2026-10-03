//
//  UserProfile+Mock.swift
//  BulbApp
//

import Foundation

extension UserProfile {
    static let mockCurrent = UserProfile(
        id: UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!,
        username: "Vovik",
        email: "vladimireally@gmail.com",
        avatarIndex: 1,
        isVerified: true,
        createdAt: nil
    )
}
