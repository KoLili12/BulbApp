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
}
