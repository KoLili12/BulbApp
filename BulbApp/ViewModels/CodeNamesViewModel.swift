//
//  CodeNamesViewModel.swift
//  BulbApp
//

import SwiftUI
import UIKit

/// Состояние экрана игры на ассоциации: партия, показ ключа капитану и тактильный отклик.
@Observable
final class CodeNamesViewModel {
    private(set) var game: CodeNamesGame
    /// Ключ виден, пока капитан удерживает кнопку «show».
    var isKeyVisible = false

    private let impact = UIImpactFeedbackGenerator(style: .light)
    private let notification = UINotificationFeedbackGenerator()

    init(game: CodeNamesGame = CodeNamesViewModel.makeGame()) {
        self.game = game
    }

    static func makeGame() -> CodeNamesGame {
        CodeNamesGame(words: CodeNamesWords.pick(), startingTeam: CodeNamesTeam.allCases.randomElement() ?? .green)
    }

    func reveal(_ card: CodeNamesCard) {
        guard !isKeyVisible else { return }
        var game = self.game
        guard let result = game.reveal(cardID: card.id) else { return }
        withAnimation(.easeOut(duration: 0.25)) { self.game = game }

        if game.isOver {
            notification.notificationOccurred(result == .assassin ? .error : .success)
            return
        }
        switch result {
        case .ownWord: impact.impactOccurred()
        case .neutral, .opponentWord: notification.notificationOccurred(.warning)
        case .assassin: break
        }
    }

    func skipTurn() {
        withAnimation(.easeInOut(duration: 0.2)) { game.endTurn() }
        impact.impactOccurred()
    }

    func newGame() {
        isKeyVisible = false
        withAnimation(.easeInOut(duration: 0.3)) { game = Self.makeGame() }
    }
}
