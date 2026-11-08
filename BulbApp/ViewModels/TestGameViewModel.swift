//
//  TestGameViewModel.swift
//  BulbApp
//

import SwiftUI

/// Прохождение теста: текущий вопрос и положение стика для каждого ответа.
@Observable
final class TestGameViewModel {
    let questions: [TestQuestion]
    private(set) var index = 0

    /// Смещение стика от центра поля для каждого вопроса. `.zero` — ответа ещё нет.
    private var answers: [CGSize]

    init(questions: [TestQuestion] = TestQuestion.mocks) {
        self.questions = questions
        self.answers = Array(repeating: .zero, count: questions.count)
    }

    var current: TestQuestion { questions[index] }

    var currentAnswer: CGSize {
        get { answers[index] }
        set { answers[index] = newValue }
    }

    var canGoBack: Bool { index > 0 }
    var isLast: Bool { index == questions.count - 1 }
    var progressText: String { "\(index + 1)/\(questions.count)" }

    func goBack() {
        guard canGoBack else { return }
        index -= 1
    }

    /// Переходит к следующему вопросу. Возвращает `false`, если вопросы закончились.
    func goNext() -> Bool {
        guard !isLast else { return false }
        index += 1
        return true
    }
}
