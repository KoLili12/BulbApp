//
//  Card.swift
//  BulbApp
//

import Foundation

struct Card: Codable, Hashable, Identifiable {
    let id: UUID
    let packID: UUID
    let type: CardType
    let text: String
    let mediaURL: String?
    let mediaType: MediaType?
    let sortOrder: Int

    enum CodingKeys: String, CodingKey {
        case id
        case packID = "pack_id"
        case type
        case text
        case mediaURL = "media_url"
        case mediaType = "media_type"
        case sortOrder = "sort_order"
    }

    init(
        id: UUID,
        packID: UUID,
        type: CardType,
        text: String,
        mediaURL: String? = nil,
        mediaType: MediaType? = nil,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.packID = packID
        self.type = type
        self.text = text
        self.mediaURL = mediaURL
        self.mediaType = mediaType
        self.sortOrder = sortOrder
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: FlexibleCodingKey.self)
        id = try container.decodeFlexible(UUID.self, keys: "id", "ID")
        packID = try container.decodeFlexible(UUID.self, keys: "pack_id", "packID", "PackID")
        type = try container.decodeFlexible(CardType.self, keys: "type", "Type")
        text = try container.decodeFlexible(String.self, keys: "text", "Text")
        mediaURL = try container.decodeFlexibleIfPresent(String.self, keys: "media_url", "mediaURL", "MediaURL")
        mediaType = try container.decodeFlexibleIfPresent(MediaType.self, keys: "media_type", "mediaType", "MediaType")
        sortOrder = try container.decodeFlexibleIfPresent(Int.self, keys: "sort_order", "sortOrder", "SortOrder") ?? 0
    }
}
