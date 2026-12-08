//
//  TestsService.swift
//  BulbApp
//

import Foundation

// MARK: - Models

/// Тест в каталоге (`GET /tests`).
struct TestSummary: Decodable, Identifiable, Hashable {
    let id: Int
    let title: String
    let description: String?
    let imageUrl: URL?
    /// Число утверждений; сервер пока его не присылает — тогда `nil`.
    let questionCount: Int?

    /// Примерная длительность: ~15 секунд на утверждение, не меньше минуты.
    /// `nil`, если число утверждений неизвестно.
    var estimatedMinutes: Int? {
        guard let questionCount, questionCount > 0 else { return nil }
        return max(1, Int((Double(questionCount) * 15 / 60).rounded()))
    }

    private enum CodingKeys: String, CodingKey {
        case id, title, description, imageUrl, questionCount
    }

    init(id: Int, title: String, description: String? = nil, imageUrl: URL? = nil, questionCount: Int? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.imageUrl = imageUrl
        self.questionCount = questionCount
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        // Битая ссылка на обложку не должна ронять весь каталог.
        imageUrl = (try? container.decodeIfPresent(String.self, forKey: .imageUrl)).flatMap { $0 }.flatMap(URL.init(string:))
        questionCount = try container.decodeIfPresent(Int.self, forKey: .questionCount)
    }
}

struct TestsPage: Decodable {
    let tests: [TestSummary]
    let total: Int
}

/// Тест, готовый к прохождению (`GET /tests/{id}`). Веса сервер не отдаёт.
struct TestDetail: Decodable, Identifiable, Hashable {
    let id: Int
    let title: String
    let questions: [TestQuestion]
}

/// Утверждение теста; пользователь отвечает положением стика от −1 до 1.
struct TestQuestion: Decodable, Identifiable, Hashable {
    let id: Int
    let position: Int
    let text: String

    init(id: Int, position: Int = 0, text: String) {
        self.id = id
        self.position = position
        self.text = text
    }
}

/// Результат прохождения (`POST /tests/{id}/results`).
struct TestResult: Decodable, Hashable {
    let attemptId: Int
    let testId: Int
    let testTitle: String
    let completedAt: Date
    let scores: [TestScore]

    /// Шкала с наибольшим баллом — по ней показываем вывод и разбор.
    var topScore: TestScore? {
        scores.max { $0.normalizedScore < $1.normalizedScore }
    }
}

/// Балл по одной шкале: 0…100, 50 — нейтрально.
struct TestScore: Decodable, Hashable, Identifiable {
    let key: String
    let title: String
    let normalizedScore: Double
    /// Заголовок результата, если эта шкала набрала больше всех.
    let verdict: String?
    /// Подробный разбор для этой шкалы.
    let description: String?

    var id: String { key }
}

/// Ответ на одно утверждение: положение стика по горизонтали, −1…1.
struct TestAnswer: Encodable, Hashable {
    let questionId: Int
    let value: Double
}

// MARK: - Service

/// Сервис тестов (`/api/v1/tests`).
protocol TestsService {
    func search(query: String, limit: Int, offset: Int) async throws -> TestsPage
    func test(id: Int) async throws -> TestDetail
    func submit(testID: Int, answers: [TestAnswer]) async throws -> TestResult
}

struct LiveTestsService: TestsService {
    let api: APIClient

    private struct SubmitRequest: Encodable {
        let answers: [TestAnswer]
    }

    /// Язык контента — как у устройства; сервер сам откатится на язык теста.
    private var localeItem: URLQueryItem {
        URLQueryItem(name: "locale", value: Locale.current.language.languageCode?.identifier ?? "en")
    }

    func search(query: String, limit: Int, offset: Int) async throws -> TestsPage {
        var items = [
            localeItem,
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset))
        ]
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            items.append(URLQueryItem(name: "q", value: String(trimmed.prefix(100))))
        }
        return try await api.request(method: "GET", path: "tests", query: items)
    }

    func test(id: Int) async throws -> TestDetail {
        try await api.request(method: "GET", path: "tests/\(id)", query: [localeItem])
    }

    func submit(testID: Int, answers: [TestAnswer]) async throws -> TestResult {
        try await api.request(
            method: "POST",
            path: "tests/\(testID)/results",
            query: [localeItem],
            body: SubmitRequest(answers: answers),
            authorized: true
        )
    }
}

/// Данные для превью и для работы без бэкенда.
struct MockTestsService: TestsService {
    static let tests: [TestSummary] = [
        TestSummary(id: 1, title: "How supportive are you of feminist ideas?", questionCount: 28),
        TestSummary(id: 2, title: "What's your villain era rating?", questionCount: 48),
        TestSummary(id: 3, title: "What kind of serial killer would you be?", questionCount: 72),
        TestSummary(id: 4, title: "How racist and homophobic are you, really?", questionCount: 36)
    ]

    func search(query: String, limit: Int, offset: Int) async throws -> TestsPage {
        let found = query.isEmpty ? Self.tests : Self.tests.filter { $0.title.localizedCaseInsensitiveContains(query) }
        return TestsPage(tests: found, total: found.count)
    }

    func test(id: Int) async throws -> TestDetail {
        let title = Self.tests.first { $0.id == id }?.title ?? "Test"
        return TestDetail(id: id, title: title, questions: [
            TestQuestion(id: 1, text: "Женщины должны вступать в лесбийские отношения, чтобы противостоять патриархату"),
            TestQuestion(id: 2, text: "Деньги важнее любви"),
            TestQuestion(id: 3, text: "Ревность — признак настоящих чувств")
        ])
    }

    func submit(testID: Int, answers: [TestAnswer]) async throws -> TestResult {
        TestResult(
            attemptId: 1,
            testId: testID,
            testTitle: Self.tests.first { $0.id == testID }?.title ?? "Test",
            completedAt: Date(),
            scores: [
                TestScore(key: "conservatism", title: "conservatism", normalizedScore: 8, verdict: "Conservative", description: nil),
                TestScore(key: "left", title: "left", normalizedScore: 100, verdict: "Pro-feminist", description: "Conservatives, or non-feminists, generally uphold traditional gender roles. They believe men are naturally dominant and should hold positions of power, while women's role is to care for others."),
                TestScore(key: "radical", title: "radical", normalizedScore: 0, verdict: nil, description: nil),
                TestScore(key: "cultural", title: "cultural", normalizedScore: 56, verdict: nil, description: "Cultural feminism celebrates qualities seen as feminine."),
                TestScore(key: "justice", title: "justice", normalizedScore: 25, verdict: nil, description: nil)
            ]
        )
    }
}
