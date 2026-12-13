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
    /// Длительность в секундах. Ноль отключает таймер.
    let duration: UInt16
    /// Подписанная ссылка на картинку в объектном хранилище, живёт ограниченное время.
    let mediaURL: URL?
    let createdAt: Date?
    /// Статус модерации. Приходит только в списке своих карточек, в ленте игры — `nil`.
    let moderationStatus: ModerationStatus?

    /// Карточка ещё на модерации: в игре её видит только автор.
    var isPendingModeration: Bool { intensity == .pending }

    private enum CodingKeys: String, CodingKey {
        case id, type, intensity, text, duration
        // У декодера `convertFromSnakeCase`: `media_url` → `mediaUrl`.
        case mediaURL = "mediaUrl"
        case createdAt, moderationStatus
    }

    init(
        id: UUID = UUID(),
        type: CardType,
        intensity: CardIntensity = .safe,
        text: String,
        duration: UInt16 = 0,
        mediaURL: URL? = nil,
        createdAt: Date? = nil,
        moderationStatus: ModerationStatus? = nil
    ) {
        self.id = id
        self.type = type
        self.intensity = intensity
        self.text = text
        self.duration = duration
        self.mediaURL = mediaURL
        self.createdAt = createdAt
        self.moderationStatus = moderationStatus
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        type = try container.decode(CardType.self, forKey: .type)
        // Незнакомое значение считаем «на модерации», чтобы не уронить весь список.
        intensity = (try? container.decode(CardIntensity.self, forKey: .intensity)) ?? .pending
        text = try container.decode(String.self, forKey: .text)
        duration = try container.decodeIfPresent(UInt16.self, forKey: .duration) ?? 0
        mediaURL = try container.decodeIfPresent(URL.self, forKey: .mediaURL)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
        // Незнакомый статус не должен ронять список — считаем его неизвестным.
        moderationStatus = try? container.decodeIfPresent(ModerationStatus.self, forKey: .moderationStatus)
    }
}

/// Статус модерации своей карточки (`moderation_status`).
/// Карточка создаётся неотправленной: на проверку её отправляет отдельный
/// запрос `POST /cards/{id}/submit`. Любая правка возвращает карточку в `notRequested`.
enum ModerationStatus: Int, Decodable, Hashable {
    case notRequested = 1
    case pending = 2
    case approved = 3
    case rejected = 4

    /// Только неотправленную карточку можно отправить на проверку (иначе 409 `not_submittable`).
    var canSubmit: Bool { self == .notRequested }
}
