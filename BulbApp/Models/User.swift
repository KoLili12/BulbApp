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

    init(id: UUID, username: String, avatarURL: String? = nil) {
        self.id = id
        self.username = username
        self.avatarURL = avatarURL
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: FlexibleCodingKey.self)
        id = try container.decodeFlexible(UUID.self, keys: "id", "ID")
        username = try container.decodeFlexible(String.self, keys: "username", "Username")
        avatarURL = try container.decodeFlexibleIfPresent(String.self, keys: "avatar_url", "avatarURL", "AvatarURL")
    }
}
