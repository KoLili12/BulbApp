//
//  TestGameViewModel.swift
//  BulbApp
//

import SwiftUI

/// Прохождение теста: загрузка утверждений, положение стика для каждого ответа,
/// отправка ответов и результат.
@MainActor
@Observable
final class TestGameViewModel {
    enum Phase: Equatable {
        case loading
        case failed(String)
        case answering
        case submitting
        case result(TestResult)
    }

    let summary: TestSummary
    private(set) var phase: Phase = .loading
    private(set) var questions: [TestQuestion] = []
    private(set) var index = 0
    /// Ошибка отправки ответов: экран вопросов остаётся, можно нажать ещё раз.
    var submitError: String?

    /// Смещение стика от центра поля для каждого вопроса. `.zero` — «не уверен».
    private var offsets: [CGSize] = []
    /// Ширина поля с точками: от неё зависит, какое смещение считается крайним ответом.
    var fieldWidth: CGFloat = 393

    private let service: TestsService

    init(summary: TestSummary, service: TestsService) {
        self.summary = summary
        self.service = service
    }

    var current: TestQuestion? { questions.indices.contains(index) ? questions[index] : nil }

    var currentOffset: CGSize {
        get { offsets.indices.contains(index) ? offsets[index] : .zero }
        set { if offsets.indices.contains(index) { offsets[index] = newValue } }
    }

    var canGoBack: Bool { index > 0 }
    var isLast: Bool { index == questions.count - 1 }
    var progressText: String { "\(index + 1)/\(questions.count)" }

    func load() async {
        phase = .loading
        do {
            let detail = try await service.test(id: summary.id)
            questions = detail.questions.sorted { $0.position < $1.position }
            guard !questions.isEmpty else {
                phase = .failed("This test has no questions yet.")
                return
            }
            restart()
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }

    /// Начать заново с первого утверждения («start again» на экране результата).
    func restart() {
        offsets = Array(repeating: .zero, count: questions.count)
        index = 0
        submitError = nil
        phase = .answering
    }

    func goBack() {
        guard canGoBack else { return }
        index -= 1
    }

    /// Следующее утверждение; после последнего — отправка ответов.
    func goNext() async {
        if !isLast {
            index += 1
            return
        }
        await submit()
    }

    /// Ответ — положение стика по горизонтали: влево «не согласен» (−1), вправо «согласен» (1).
    /// Вертикаль на балл не влияет.
    static func answerValue(offset: CGSize, fieldWidth: CGFloat) -> Double {
        let maxOffset = DotFieldSimulation.maxHorizontalOffset(width: fieldWidth)
        guard maxOffset > 0 else { return 0 }
        let value = Double(offset.width / maxOffset)
        // Сервер хранит сотые доли.
        return (min(max(value, -1), 1) * 100).rounded() / 100
    }

    private func submit() async {
        phase = .submitting
        submitError = nil
        let answers = zip(questions, offsets).map { question, offset in
            TestAnswer(questionId: question.id, value: Self.answerValue(offset: offset, fieldWidth: fieldWidth))
        }
        do {
            let result = try await service.submit(testID: summary.id, answers: answers)
            phase = .result(result)
        } catch {
            submitError = error.localizedDescription
            phase = .answering
        }
    }
}
