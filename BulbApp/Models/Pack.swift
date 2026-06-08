//
//  Pack.swift
//  BulbApp
//

import Foundation

struct Pack: Codable, Hashable, Identifiable {
    let id: UUID
    let authorID: UUID?
    let title: String
    let coverURL: String?
    let locale: String
    let isOfficial: Bool
    let isVisible: Bool
    let status: PackStatus
    let playsCount: Int
    let savesCount: Int
    let createdAt: Date
    let updatedAt: Date
    let author: User?
    let cards: [Card]

    enum CodingKeys: String, CodingKey {
        case id
        case authorID = "author_id"
        case title
        case coverURL = "cover_url"
        case locale
        case isOfficial = "is_official"
        case isVisible = "is_visible"
        case status
        case playsCount = "plays_count"
        case savesCount = "saves_count"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case author
        case cards
    }

    init(
        id: UUID,
        authorID: UUID? = nil,
        title: String,
        coverURL: String? = nil,
        locale: String = "en",
        isOfficial: Bool = false,
        isVisible: Bool = true,
        status: PackStatus = .draft,
        playsCount: Int = 0,
        savesCount: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        author: User? = nil,
        cards: [Card] = []
    ) {
        self.id = id
        self.authorID = authorID
        self.title = title
        self.coverURL = coverURL
        self.locale = locale
        self.isOfficial = isOfficial
        self.isVisible = isVisible
        self.status = status
        self.playsCount = playsCount
        self.savesCount = savesCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.author = author
        self.cards = cards
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: FlexibleCodingKey.self)
        id = try container.decodeFlexible(UUID.self, keys: "id", "ID")
        authorID = try container.decodeFlexibleIfPresent(UUID.self, keys: "author_id", "authorID", "AuthorID")
        title = try container.decodeFlexible(String.self, keys: "title", "Title")
        coverURL = try container.decodeFlexibleIfPresent(String.self, keys: "cover_url", "coverURL", "CoverURL")
        locale = try container.decodeFlexibleIfPresent(String.self, keys: "locale", "Locale") ?? "en"
        isOfficial = try container.decodeFlexibleIfPresent(Bool.self, keys: "is_official", "isOfficial", "IsOfficial") ?? false
        isVisible = try container.decodeFlexibleIfPresent(Bool.self, keys: "is_visible", "isVisible", "IsVisible") ?? true
        status = try container.decodeFlexibleIfPresent(PackStatus.self, keys: "status", "Status") ?? .draft
        playsCount = try container.decodeFlexibleIfPresent(Int.self, keys: "plays_count", "playsCount", "PlaysCount") ?? 0
        savesCount = try container.decodeFlexibleIfPresent(Int.self, keys: "saves_count", "savesCount", "SavesCount") ?? 0
        createdAt = try container.decodeFlexibleIfPresent(Date.self, keys: "created_at", "createdAt", "CreatedAt") ?? Date()
        updatedAt = try container.decodeFlexibleIfPresent(Date.self, keys: "updated_at", "updatedAt", "UpdatedAt") ?? Date()
        author = try container.decodeFlexibleIfPresent(User.self, keys: "author", "Author")
        cards = try container.decodeFlexibleIfPresent([Card].self, keys: "cards", "Cards") ?? []
    }
}
