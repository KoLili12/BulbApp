//
//  TruthOrDareService.swift
//  BulbApp
//

import Foundation

/// Порция карточек игровой сессии. `hasMore == false` — колода закончилась.
struct TruthOrDareBatch: Decodable {
    /// Пустая колода приходит с `session_id: ""` — сессии тогда нет.
    let sessionId: UUID?
    let cards: [Card]
    let hasMore: Bool

    init(sessionId: UUID?, cards: [Card], hasMore: Bool) {
        self.sessionId = sessionId
        self.cards = cards
        self.hasMore = hasMore
    }

    private enum CodingKeys: String, CodingKey {
        case sessionId, cards, hasMore
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        sessionId = (try container.decodeIfPresent(String.self, forKey: .sessionId)).flatMap(UUID.init(uuidString:))
        cards = try container.decodeIfPresent([Card].self, forKey: .cards) ?? []
        hasMore = try container.decode(Bool.self, forKey: .hasMore)
    }
}

struct CardsPage: Decodable {
    let cards: [Card]
    let total: Int
}

/// Что игрок сделал с карточкой — по этим событиям бэкенд считает рейтинг карточек.
struct CardEvent: Encodable, Hashable {
    enum Action: String, Encodable {
        case play
        case skip
    }

    let cardId: UUID
    let action: Action
    let sessionId: UUID?

    private enum CodingKeys: String, CodingKey {
        case cardId, action, sessionId
    }

    /// UUID уходят строчными: Swift по умолчанию пишет их заглавными.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(cardId.uuidString.lowercased(), forKey: .cardId)
        try container.encode(action, forKey: .action)
        try container.encodeIfPresent(sessionId?.uuidString.lowercased(), forKey: .sessionId)
    }
}

/// Картинка для карточки: бэкенд принимает JPEG, PNG и WebP до 2 МБ
/// (`MaxImageSize = 2 << 20` в сервисе truth-or-dare).
struct CardImage {
    let data: Data
    let mimeType: String

    static let maxSize = 2 * 1024 * 1024
}

/// Сервис truth-or-dare (`/api/v1/tod`).
protocol TruthOrDareService {
    // Свои карточки
    func createCard(text: String, type: CardType, duration: UInt16, image: CardImage?) async throws -> Card
    func myCards(limit: Int, offset: Int) async throws -> CardsPage
    func deleteCard(id: UUID) async throws
    /// Отправляет неотправленную карточку на модерацию.
    func submitCard(id: UUID) async throws -> Card
    /// Меняет текст, тип и длительность; карточка возвращается в «не отправлена».
    func updateCard(id: UUID, text: String, type: CardType, duration: UInt16) async throws -> Card
    /// Загружает или заменяет картинку; карточка возвращается в «не отправлена».
    func setCardImage(id: UUID, image: CardImage) async throws -> Card
    /// Убирает картинку; карточка возвращается в «не отправлена».
    func removeCardImage(id: UUID) async throws -> Card

    // Игра: сервер собирает колоду и отдаёт её порциями
    func startSession(type: CardType?, intensities: [CardIntensity]) async throws -> TruthOrDareBatch
    func nextBatch(sessionID: UUID) async throws -> TruthOrDareBatch
    func endSession(sessionID: UUID) async throws
    func reportEvents(_ events: [CardEvent]) async throws
}

/// Ограничения бэкенда для карточек.
enum CardLimits {
    static let textLength = 3...500
    /// Сколько событий принимает один `POST /events`.
    static let eventsPerRequest = 100
}

struct LiveTruthOrDareService: TruthOrDareService {
    let api: APIClient

    private struct StartSessionRequest: Encodable {
        let type: CardType?
        let intensities: [CardIntensity]
        /// Подмешивать в колоду свои карточки, в том числе ещё не прошедшие модерацию.
        let shuffleYourCards = true
    }

    private struct EventsRequest: Encodable {
        let events: [CardEvent]
    }

    private struct UpdateCardRequest: Encodable {
        let text: String
        let type: CardType
        let duration: UInt16
    }

    private func cardPath(_ id: UUID, _ suffix: String = "") -> String {
        "tod/cards/\(id.uuidString.lowercased())" + suffix
    }

    func createCard(text: String, type: CardType, duration: UInt16, image: CardImage?) async throws -> Card {
        try await api.uploadMultipart(
            path: "tod/cards",
            fields: [
                "text": text,
                "type": String(type.rawValue),
                // Пишут обычно на языке устройства — иначе бэкенд сохранит карточку как `en`.
                "locale": CardLocale.current.rawValue,
                // Бэкенд требует длительность таймера (секунды) для каждой карточки.
                "duration": String(duration)
            ],
            file: image.map {
                MultipartFile(fieldName: "image", fileName: "card", mimeType: $0.mimeType, data: $0.data)
            },
            authorized: true
        )
    }

    func myCards(limit: Int, offset: Int) async throws -> CardsPage {
        try await api.request(
            method: "GET",
            path: "tod/cards",
            query: [
                URLQueryItem(name: "limit", value: String(limit)),
                URLQueryItem(name: "offset", value: String(offset))
            ],
            authorized: true
        )
    }

    func deleteCard(id: UUID) async throws {
        let _: EmptyResponse = try await api.request(
            method: "DELETE",
            path: "tod/cards/\(id.uuidString.lowercased())",
            authorized: true
        )
    }

    func submitCard(id: UUID) async throws -> Card {
        try await api.request(method: "POST", path: cardPath(id, "/submit"), authorized: true)
    }

    func updateCard(id: UUID, text: String, type: CardType, duration: UInt16) async throws -> Card {
        try await api.request(
            method: "PATCH",
            path: cardPath(id),
            body: UpdateCardRequest(text: text, type: type, duration: duration),
            authorized: true
        )
    }

    func setCardImage(id: UUID, image: CardImage) async throws -> Card {
        try await api.uploadMultipart(
            path: cardPath(id, "/media"),
            file: MultipartFile(fieldName: "image", fileName: "card", mimeType: image.mimeType, data: image.data),
            authorized: true
        )
    }

    func removeCardImage(id: UUID) async throws -> Card {
        try await api.request(method: "DELETE", path: cardPath(id, "/media"), authorized: true)
    }

    func startSession(type: CardType?, intensities: [CardIntensity]) async throws -> TruthOrDareBatch {
        try await api.request(
            method: "POST",
            path: "tod/sessions",
            body: StartSessionRequest(type: type, intensities: intensities),
            authorized: true
        )
    }

    func nextBatch(sessionID: UUID) async throws -> TruthOrDareBatch {
        try await api.request(
            method: "GET",
            path: "tod/sessions/\(sessionID.uuidString.lowercased())/next",
            authorized: true
        )
    }

    func endSession(sessionID: UUID) async throws {
        let _: EmptyResponse = try await api.request(
            method: "DELETE",
            path: "tod/sessions/\(sessionID.uuidString.lowercased())",
            authorized: true
        )
    }

    func reportEvents(_ events: [CardEvent]) async throws {
        for chunk in stride(from: 0, to: events.count, by: CardLimits.eventsPerRequest) {
            let slice = Array(events[chunk..<min(chunk + CardLimits.eventsPerRequest, events.count)])
            let _: EmptyResponse = try await api.request(
                method: "POST",
                path: "tod/events",
                body: EventsRequest(events: slice),
                authorized: true
            )
        }
    }
}

/// Для превью: фиксированные карточки, без сети.
struct MockTruthOrDareService: TruthOrDareService {
    var artificialDelay: Duration = .milliseconds(300)

    func createCard(text: String, type: CardType, duration: UInt16, image: CardImage?) async throws -> Card {
        try await Task.sleep(for: artificialDelay)
        return Card(type: type, intensity: .pending, text: text, duration: duration, createdAt: .now, moderationStatus: .notRequested)
    }

    func submitCard(id: UUID) async throws -> Card {
        try await Task.sleep(for: artificialDelay)
        let card = Card.mocks.first { $0.id == id } ?? Card.mocks[0]
        return Card(id: id, type: card.type, intensity: .pending, text: card.text, duration: card.duration, moderationStatus: .pending)
    }

    func updateCard(id: UUID, text: String, type: CardType, duration: UInt16) async throws -> Card {
        try await Task.sleep(for: artificialDelay)
        return Card(id: id, type: type, intensity: .pending, text: text, duration: duration, moderationStatus: .notRequested)
    }

    func setCardImage(id: UUID, image: CardImage) async throws -> Card {
        try await Task.sleep(for: artificialDelay)
        return Card(id: id, type: .truth, intensity: .pending, text: "", moderationStatus: .notRequested)
    }

    func removeCardImage(id: UUID) async throws -> Card {
        try await Task.sleep(for: artificialDelay)
        return Card(id: id, type: .truth, intensity: .pending, text: "", moderationStatus: .notRequested)
    }

    func myCards(limit: Int, offset: Int) async throws -> CardsPage {
        try await Task.sleep(for: artificialDelay)
        return CardsPage(cards: Card.mocks, total: Card.mocks.count)
    }

    func deleteCard(id: UUID) async throws {
        try await Task.sleep(for: artificialDelay)
    }

    func startSession(type: CardType?, intensities: [CardIntensity]) async throws -> TruthOrDareBatch {
        try await Task.sleep(for: artificialDelay)
        let cards = Card.mocks.filter { type == nil || $0.type == type }
        return TruthOrDareBatch(sessionId: UUID(), cards: cards, hasMore: false)
    }

    func nextBatch(sessionID: UUID) async throws -> TruthOrDareBatch {
        TruthOrDareBatch(sessionId: sessionID, cards: [], hasMore: false)
    }

    func endSession(sessionID: UUID) async throws {}

    func reportEvents(_ events: [CardEvent]) async throws {}
}

extension Card {
    static let mocks: [Card] = [
        Card(type: .dare, text: "Dance like trump 30 seconds", duration: 30, moderationStatus: .approved),
        Card(type: .truth, text: "What's a version of yourself you quietly gave up on, and do you actually miss that person or are you relieved they're gone?", moderationStatus: .approved),
        Card(type: .truth, intensity: .pending, text: "Who in this room would you call at 3 a.m. and why?", moderationStatus: .pending),
        Card(type: .dare, intensity: .wild, text: "Talk only in questions for 30 seconds", duration: 30, moderationStatus: .approved),
        Card(type: .truth, intensity: .pending, text: "What did you google last night?", moderationStatus: .notRequested),
        Card(type: .dare, intensity: .pending, text: "Send a voice message to your ex", moderationStatus: .rejected)
    ]
}
