//
//  Card.swift
//  BulbApp
//

import Foundation

/// Карточка truth or dare (`CardResponse` / `FeedCard` в API).
/// В ленте игры даты не приходят, в списке своих карточек — приходят.
struct Card: Decodable, Hashable, Identifiable {
    let id: UUID
    let type: CardType
    let intensity: CardIntensity
    let text: String
    /// Подписанная ссылка на картинку в MinIO, живёт ограниченное время.
    let mediaURL: URL?
    let createdAt: Date?

    /// Карточка ещё на модерации: в игре её видит только автор.
    var isPendingModeration: Bool { intensity == .pending }

    private enum CodingKeys: String, CodingKey {
        case id, type, intensity, text
        // У декодера `convertFromSnakeCase`: `media_url` → `mediaUrl`.
        case mediaURL = "mediaUrl"
        case createdAt
    }

    init(
        id: UUID = UUID(),
        type: CardType,
        intensity: CardIntensity = .safe,
        text: String,
        mediaURL: URL? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.type = type
        self.intensity = intensity
        self.text = text
        self.mediaURL = mediaURL
        self.createdAt = createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        type = try container.decode(CardType.self, forKey: .type)
        // Незнакомое значение считаем «на модерации», чтобы не уронить весь список.
        intensity = (try? container.decode(CardIntensity.self, forKey: .intensity)) ?? .pending
        text = try container.decode(String.self, forKey: .text)
        mediaURL = try container.decodeIfPresent(URL.self, forKey: .mediaURL)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
    }
}
