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
        /// `kind` — если ошибку можно показать отдельным экраном (нет сети, 404, регион).
        case failed(String, kind: ErrorScreenKind?)
        case notes([TestNote])
        case answering
        case submitting
        case result(TestResult)
    }

    enum Analysis: Equatable {
        case hidden
        case loading
        case ready(String)
        case failed(String, retry: Bool)
    }

    private(set) var analysis: Analysis = .hidden
    private(set) var detail: TestDetail?
    private var reviewTask: Task<Void, Never>?
    private var beforeQuestions = false
    // Условия карточек ссылаются на position, отправка ответов — на id вопроса.
    private var answersByPosition: [Int: Double] = [:]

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

    private var language = TestLanguage()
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

    func load(language: TestLanguage = TestLanguage()) async {
        cancelReview()
        analysis = .hidden
        phase = .loading
        do {
            let detail = try await service.test(id: summary.id, language: language)
            self.detail = detail
            self.language = language
            questions = detail.questions.sorted { $0.position < $1.position }
            guard !questions.isEmpty else {
                phase = .failed("This test has no questions yet.", kind: nil)
                return
            }
            restart()
        } catch {
            phase = .failed(error.localizedDescription, kind: ErrorScreenKind(error: error))
        }
    }

    private func restart() {
        offsets = Array(repeating: .zero, count: questions.count)
        index = 0
        submitError = nil
        answersByPosition = [:]
        beforeQuestions = true
        showNotesOrQuestion()
    }

    private func showNotesOrQuestion() {
        var seen = Set<String>()
        let notes = detail?.education?.filter { note in
            if beforeQuestions {
                guard note.placement == "before_test" else { return false }
            } else {
                guard ["after_question", "after_block"].contains(note.placement),
                      note.afterPosition == current?.position else { return false }
            }
            if let condition = note.when {
                guard let answer = answersByPosition[condition.question],
                      answer >= (condition.min ?? -1), answer <= (condition.max ?? 1) else { return false }
            }
            return seen.insert(note.key).inserted
        } ?? []
        phase = notes.isEmpty ? .answering : .notes(notes)
    }

    var canReturnFromNotes: Bool { !beforeQuestions }

    func returnFromNotes() {
        phase = .answering
    }

    func continueFromNotes() async {
        guard case .notes = phase else { return }
        if beforeQuestions { phase = .answering }
        else { await advance() }
    }

    func goBack() {
        guard canGoBack else { return }
        index -= 1
        answersByPosition = answersByPosition.filter { $0.key < questions[index].position }
    }

    /// Следующее утверждение; после последнего — отправка ответов.
    func goNext() async {
        guard phase == .answering, let current else { return }
        beforeQuestions = false
        answersByPosition[current.position] = Self.answerValue(offset: currentOffset, fieldWidth: fieldWidth)
        showNotesOrQuestion()
        if phase == .answering { await advance() }
    }

    private func advance() async {
        if !isLast {
            index += 1
            phase = .answering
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
        guard let detail, answersByPosition.count == questions.count else { return }
        phase = .submitting
        submitError = nil
        let answers = questions.compactMap { question in
            answersByPosition[question.position].map { TestAnswer(questionId: question.id, value: $0) }
        }
        do {
            let result = try await service.submit(
                testID: summary.id, version: detail.version, language: language, answers: answers
            )
            phase = .result(result)
            requestReview()
        } catch let error as APIError where error.code == "version_conflict" {
            phase = .failed(error.localizedDescription, kind: nil)
        } catch {
            submitError = error.localizedDescription
            phase = .answering
        }
    }

    func cancelReview() {
        reviewTask?.cancel()
        reviewTask = nil
    }

    func requestReview() {
        guard case let .result(result) = phase, result.reviewEnabled != false,
              reviewTask == nil else { return }
        switch analysis {
        case .hidden, .failed(_, retry: true): break
        default: return
        }
        analysis = .loading
        reviewTask = Task { [weak self, service, language] in
            let state: Analysis
            do {
                let review = try await service.review(attemptID: result.attemptId, language: language)
                state = .ready(review.summary)
            } catch {
                switch (error as? APIError)?.code {
                case "review_disabled": state = .hidden
                case "monthly_limit", "subscription_required", "generation_limit":
                    state = .failed("Analysis is unavailable right now. Your scores are saved.", retry: false)
                case "version_conflict", "missing_attempt":
                    state = .failed("Retake this test for a new analysis.", retry: false)
                default:
                    state = .failed(error.localizedDescription, retry: true)
                }
            }
            guard !Task.isCancelled, let self else { return }
            self.reviewTask = nil
            self.analysis = state
        }
    }
}
