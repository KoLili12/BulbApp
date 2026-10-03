//
//  ChallengeDeck.swift
//  BulbApp
//

import Foundation
import Combine

/// Колода карточек одной игры. Карточки приходят с бэкенда порциями
/// (`/tod/sessions`): следующая подгружается заранее, пока игроки доигрывают
/// текущую. Колода же собирает play/skip для рейтинга карточек и закрывает
/// сессию, когда игра заканчивается.
@MainActor
final class ChallengeDeck: ObservableObject {
    @Published private(set) var challenges: [TouchChallenge]
    @Published private(set) var currentIndex = 0

    private let service: TruthOrDareService?
    private let sessionID: UUID?
    private var hasMore: Bool
    private var loadTask: Task<Void, Never>?

    /// Карточки, по которым событие уже отправлено или стоит в очереди.
    private var reportedIDs: Set<UUID> = []
    private var pendingEvents: [CardEvent] = []
    private var shownAt = Date()
    private var isFinished = false

    /// Сколько карточек должно оставаться впереди, прежде чем грузить следующую порцию.
    private let prefetchThreshold = 5
    /// Карточку, на которой провели меньше этого, считаем пропущенной.
    private let minimumPlayDuration: TimeInterval = 5
    /// Сколько событий копить перед отправкой.
    private let eventsFlushSize = 20

    var currentChallenge: TouchChallenge? {
        challenges.indices.contains(currentIndex) ? challenges[currentIndex] : nil
    }

    /// Колода игровой сессии с бэкенда.
    init(batch: TruthOrDareBatch, service: TruthOrDareService) {
        challenges = batch.cards.map(TouchChallenge.init(card:))
        sessionID = batch.sessionId
        hasMore = batch.hasMore
        self.service = service
    }

    /// Готовый набор без сети — для превью.
    init(challenges: [TouchChallenge]) {
        self.challenges = challenges
        sessionID = nil
        hasMore = false
        service = nil
    }

    func goNext() {
        guard currentIndex < challenges.count - 1 else {
            loadMoreIfNeeded()
            return
        }
        recordCurrent()
        currentIndex += 1
        shownAt = Date()
        loadMoreIfNeeded()
    }

    func goPrevious() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
        shownAt = Date()
    }

    /// Отправляет накопленные события и закрывает сессию на бэкенде.
    func finish() async {
        guard !isFinished else { return }
        isFinished = true
        loadTask?.cancel()
        recordCurrent()
        await flushEvents()
        if let service, let sessionID {
            try? await service.endSession(sessionID: sessionID)
        }
    }

    // MARK: - Подгрузка

    private func loadMoreIfNeeded() {
        guard hasMore, loadTask == nil, let service, let sessionID,
              challenges.count - currentIndex - 1 <= prefetchThreshold else { return }

        loadTask = Task {
            defer { loadTask = nil }
            do {
                let batch = try await service.nextBatch(sessionID: sessionID)
                guard !Task.isCancelled else { return }
                let known = Set(challenges.map(\.id))
                challenges += batch.cards.map(TouchChallenge.init(card:)).filter { !known.contains($0.id) }
                hasMore = batch.hasMore
            } catch {
                // Сеть подвела — попробуем снова на следующем свайпе.
            }
        }
    }

    // MARK: - События

    /// Ушли с карточки вперёд: задержались на ней — сыграли, пролистнули быстро — пропустили.
    private func recordCurrent() {
        guard let challenge = currentChallenge, sessionID != nil,
              reportedIDs.insert(challenge.id).inserted else { return }

        let action: CardEvent.Action = Date().timeIntervalSince(shownAt) >= minimumPlayDuration ? .play : .skip
        pendingEvents.append(CardEvent(cardId: challenge.id, action: action, sessionId: sessionID))

        if pendingEvents.count >= eventsFlushSize {
            Task { await flushEvents() }
        }
    }

    private func flushEvents() async {
        guard let service, !pendingEvents.isEmpty else { return }
        let events = pendingEvents
        pendingEvents.removeAll()
        do {
            try await service.reportEvents(events)
        } catch {
            // Статистика не критична для игры — не мешаем игрокам ошибками.
        }
    }
}
