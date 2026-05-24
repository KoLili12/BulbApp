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
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        authorID = try container.decodeIfPresent(UUID.self, forKey: .authorID)
        title = try container.decode(String.self, forKey: .title)
        coverURL = try container.decodeIfPresent(String.self, forKey: .coverURL)
        locale = try container.decodeIfPresent(String.self, forKey: .locale) ?? "en"
        isOfficial = try container.decodeIfPresent(Bool.self, forKey: .isOfficial) ?? false
        isVisible = try container.decodeIfPresent(Bool.self, forKey: .isVisible) ?? true
        status = try container.decodeIfPresent(PackStatus.self, forKey: .status) ?? .draft
        playsCount = try container.decodeIfPresent(Int.self, forKey: .playsCount) ?? 0
        savesCount = try container.decodeIfPresent(Int.self, forKey: .savesCount) ?? 0
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
        author = try container.decodeIfPresent(User.self, forKey: .author)
        cards = try container.decodeIfPresent([Card].self, forKey: .cards) ?? []
    }
}
