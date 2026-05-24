//
//  User.swift
//  BulbApp
//

import Foundation

struct User: Codable, Hashable, Identifiable {
    let id: UUID
    let username: String
    let avatarURL: String?

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case avatarURL = "avatar_url"
    }
}
