//
//  CodeNamesGame.swift
//  BulbApp
//

import Foundation

/// Команда в игре на ассоциации. Цвета — как в макете: фиолетовая и зелёная.
enum CodeNamesTeam: CaseIterable, Hashable {
    case purple
    case green

    var opponent: CodeNamesTeam {
        self == .purple ? .green : .purple
    }
}

/// Кому принадлежит слово на поле. Видит это только капитан (ключ).
enum CodeNamesRole: Hashable {
    case team(CodeNamesTeam)
    case neutral
    case assassin
}

struct CodeNamesCard: Identifiable, Hashable {
    let id: Int
    let word: String
    let role: CodeNamesRole
    fileprivate(set) var isRevealed = false
}

/// Что произошло после того, как команда открыла слово.
enum CodeNamesRevealResult: Equatable {
    /// Своё слово — команда может угадывать дальше.
    case ownWord
    /// Нейтральное слово — ход переходит соперникам.
    case neutral
    /// Слово соперников — оно засчитывается им, ход переходит.
    case opponentWord
    /// «Убийца» — команда сразу проигрывает.
    case assassin
}

/// Итог партии.
struct CodeNamesOutcome: Equatable {
    enum Reason: Equatable {
        /// Победитель открыл все свои слова (иногда с помощью соперников).
        case allWordsFound
        /// Проигравшая команда открыла «убийцу».
        case assassinRevealed
    }

    let winner: CodeNamesTeam
    let reason: Reason
}

/// Правила партии без интерфейса: поле 6 × 4, по 8 слов у команд, 7 нейтральных и «убийца».
/// Тип не зависит от UIKit и SwiftUI, поэтому его можно проверять обычными тестами.
struct CodeNamesGame {
    static let columns = 6
    static let rows = 4
    static let wordsPerTeam = 8
    static let neutralCount = 7
    static let assassinCount = 1
    static var cardCount: Int { columns * rows }

    private(set) var cards: [CodeNamesCard]
    private(set) var currentTeam: CodeNamesTeam
    private(set) var outcome: CodeNamesOutcome?
    /// Сколько слов команда открыла за текущий ход.
    private(set) var revealedThisTurn = 0

    var isOver: Bool { outcome != nil }

    /// - Parameters:
    ///   - words: ровно `cardCount` разных слов в порядке раскладки.
    ///   - startingTeam: кто ходит первым.
    ///   - rng: источник случайности для раскладки ключа (в тестах — с фиксированным зерном).
    init<R: RandomNumberGenerator>(words: [String], startingTeam: CodeNamesTeam, using rng: inout R) {
        precondition(words.count == Self.cardCount, "CodeNames needs \(Self.cardCount) words")

        var roles: [CodeNamesRole] = []
        roles += Array(repeating: .team(.purple), count: Self.wordsPerTeam)
        roles += Array(repeating: .team(.green), count: Self.wordsPerTeam)
        roles += Array(repeating: .neutral, count: Self.neutralCount)
        roles += Array(repeating: .assassin, count: Self.assassinCount)
        roles.shuffle(using: &rng)

        cards = zip(words, roles).enumerated().map { index, pair in
            CodeNamesCard(id: index, word: pair.0, role: pair.1)
        }
        currentTeam = startingTeam
    }

    init(words: [String], startingTeam: CodeNamesTeam) {
        var rng = SystemRandomNumberGenerator()
        self.init(words: words, startingTeam: startingTeam, using: &rng)
    }

    /// Сколько своих слов команда уже нашла.
    func found(by team: CodeNamesTeam) -> Int {
        cards.filter { $0.isRevealed && $0.role == .team(team) }.count
    }

    /// Открывает слово за текущую команду. `nil` — ход невозможен
    /// (игра окончена, слово уже открыто или такого нет).
    @discardableResult
    mutating func reveal(cardID: Int) -> CodeNamesRevealResult? {
        guard !isOver,
              let index = cards.firstIndex(where: { $0.id == cardID }),
              !cards[index].isRevealed else { return nil }

        cards[index].isRevealed = true
        let team = currentTeam

        let result: CodeNamesRevealResult
        switch cards[index].role {
        case .team(let owner) where owner == team:
            result = .ownWord
            revealedThisTurn += 1
        case .team:
            result = .opponentWord
        case .neutral:
            result = .neutral
        case .assassin:
            outcome = CodeNamesOutcome(winner: team.opponent, reason: .assassinRevealed)
            return .assassin
        }

        // Слово соперников может закрыть им партию — проверяем обе команды.
        if let winner = CodeNamesTeam.allCases.first(where: { found(by: $0) == Self.wordsPerTeam }) {
            outcome = CodeNamesOutcome(winner: winner, reason: .allWordsFound)
        } else if result != .ownWord {
            passTurn()
        }
        return result
    }

    /// Команда заканчивает ход сама («skip turn»).
    mutating func endTurn() {
        guard !isOver else { return }
        passTurn()
    }

    private mutating func passTurn() {
        currentTeam = currentTeam.opponent
        revealedThisTurn = 0
    }
}
