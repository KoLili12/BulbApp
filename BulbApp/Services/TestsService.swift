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
    let estimatedMinutes: Int?

    private enum CodingKeys: String, CodingKey {
        case id, title, description, imageUrl, estimatedMinutes
    }

    init(id: Int, title: String, description: String? = nil, imageUrl: URL? = nil, estimatedMinutes: Int? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.imageUrl = imageUrl
        self.estimatedMinutes = estimatedMinutes
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        // Битая ссылка на обложку не должна ронять весь каталог.
        imageUrl = (try? container.decodeIfPresent(String.self, forKey: .imageUrl)).flatMap { $0 }.flatMap(URL.init(string:))
        estimatedMinutes = try container.decodeIfPresent(Int.self, forKey: .estimatedMinutes)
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
    let version: Int
    let questions: [TestQuestion]
    var methodology: TestMethodology?
    var education: [TestNote]?
    var showScales: Bool?
    var reviewEnabled: Bool?
}

struct TestSource: Decodable, Hashable, Identifiable {
    let id: String
    let title: String
    let url: String
}

struct TestMethodology: Decodable, Hashable {
    let type: String
    let framework: String?
    let basis: String?
    let limitations: String?
    let sources: [TestSource]?
}

struct TestNote: Decodable, Hashable, Identifiable {
    struct Condition: Decodable, Hashable {
        let question: Int
        let min: Double?
        let max: Double?
    }

    let key: String
    let placement: String
    let afterPosition: Int?
    let when: Condition?
    let title: String?
    let text: String
    let sourceIds: [String]?
    var id: String { key }
}

struct TestOutcome: Decodable, Hashable {
    let type: String
    let title: String
    let score: Double?
    let description: String?
    let imageUrl: String?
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
    let testVersion: Int
    let locale: String
    let attemptId: Int
    let testId: Int
    let testTitle: String
    let completedAt: Date
    let scores: [TestScore]

    var result: TestOutcome?
    var showScales: Bool?
    var reviewEnabled: Bool?
    var education: [TestNote]?
    var sources: [TestSource]?
}

/// Балл по одной шкале: 0…100, 50 — нейтрально.
struct TestScore: Decodable, Hashable, Identifiable {
    let key: String
    let title: String
    let normalizedScore: Double
    var id: String { key }
}

/// Ответ на одно утверждение: положение стика по горизонтали, −1…1.
struct TestAnswer: Encodable, Hashable {
    let questionId: Int
    let value: Double
}

/// Фиксируем оба параметра до загрузки вопросов. Перевод заголовка может быть запасным.
struct TestLanguage: Equatable {
    let locale: String
    let acceptLanguage: String

    nonisolated init(_ device: Locale = .current) {
        locale = device.language.languageCode?.identifier == "ru" ? "ru" : "en"
        acceptLanguage = device.identifier(.bcp47)
    }

    var query: URLQueryItem { URLQueryItem(name: "locale", value: locale) }
}

struct TestReview: Decodable {
    struct Answer: Decodable {
        let questionId: Int
        let question: String
        let agreementHundredths: Int
    }

    struct Observation: Decodable {
        let questionId: Int
        let question: String
        let agreementHundredths: Int
        let category: String?
        let contrast: Answer?
    }

    let locale: String
    let summary: String
    let observations: [Observation]
}

struct TestUsage: Decodable {
    struct Allowance: Decodable {
        let limit: Int
        let used: Int
        let reserved: Int
        let remaining: Int
    }

    struct Monthly: Decodable {
        let resetsAt: Date
        let features: [String: Allowance]
    }

    let subscribed: Bool
    let freeMonthly: Monthly?
    var reviews: Allowance? { freeMonthly?.features["reviews"] }
}

// MARK: - Service

/// Сервис тестов (`/api/v1/tests`).
protocol TestsService {
    func setLanguage(_ language: TestLanguage) async throws
    func usage() async throws -> TestUsage
    func review(attemptID: Int, language: TestLanguage) async throws -> TestReview
    func search(query: String, limit: Int, offset: Int, language: TestLanguage) async throws -> TestsPage
    func test(id: Int, language: TestLanguage) async throws -> TestDetail
    func submit(testID: Int, version: Int, language: TestLanguage, answers: [TestAnswer]) async throws -> TestResult
}

struct LiveTestsService: TestsService {
    let api: APIClient

    private struct SubmitRequest: Encodable {
        let testVersion: Int
        let answers: [TestAnswer]
    }

    func setLanguage(_ language: TestLanguage) async throws {
        let _: EmptyResponse = try await api.request(
            method: "PUT", path: "tests/me/profile/language",
            body: ["locale": language.locale], authorized: true
        )
    }

    func usage() async throws -> TestUsage {
        try await api.request(method: "GET", path: "tests/me/profile", authorized: true)
    }

    func review(attemptID: Int, language: TestLanguage) async throws -> TestReview {
        try await api.request(
            method: "POST", path: "tests/me/results/\(attemptID)/review",
            query: [language.query], acceptLanguage: language.acceptLanguage, authorized: true
        )
    }

    func search(query: String, limit: Int, offset: Int, language: TestLanguage) async throws -> TestsPage {
        var items = [
            language.query,
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset))
        ]
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            items.append(URLQueryItem(name: "q", value: String(trimmed.prefix(100))))
        }
        return try await api.request(method: "GET", path: "tests", query: items, acceptLanguage: language.acceptLanguage)
    }

    func test(id: Int, language: TestLanguage) async throws -> TestDetail {
        try await api.request(method: "GET", path: "tests/\(id)", query: [language.query], acceptLanguage: language.acceptLanguage)
    }

    func submit(testID: Int, version: Int, language: TestLanguage, answers: [TestAnswer]) async throws -> TestResult {
        try await api.request(
            method: "POST",
            path: "tests/\(testID)/results",
            query: [language.query],
            acceptLanguage: language.acceptLanguage,
            body: SubmitRequest(testVersion: version, answers: answers),
            authorized: true
        )
    }
}

/// Данные для превью и для работы без бэкенда.
struct MockTestsService: TestsService {
    func setLanguage(_ language: TestLanguage) async throws {}

    func usage() async throws -> TestUsage {
        TestUsage(subscribed: true, freeMonthly: nil)
    }

    func review(attemptID: Int, language: TestLanguage) async throws -> TestReview {
        TestReview(locale: language.locale, summary: "Example analysis", observations: [])
    }

    static let tests: [TestSummary] = [
        TestSummary(id: 1, title: "How supportive are you of feminist ideas?", estimatedMinutes: 7),
        TestSummary(id: 2, title: "What's your villain era rating?", estimatedMinutes: 12),
        TestSummary(id: 3, title: "What kind of serial killer would you be?", estimatedMinutes: 18),
        TestSummary(id: 4, title: "How racist and homophobic are you, really?", estimatedMinutes: 9)
    ]

    func search(query: String, limit: Int, offset: Int, language: TestLanguage) async throws -> TestsPage {
        let found = query.isEmpty ? Self.tests : Self.tests.filter { $0.title.localizedCaseInsensitiveContains(query) }
        return TestsPage(tests: Array(found.dropFirst(offset).prefix(limit)), total: found.count)
    }

    func test(id: Int, language: TestLanguage) async throws -> TestDetail {
        let title = Self.tests.first { $0.id == id }?.title ?? "Test"
        return TestDetail(id: id, title: title, version: 1, questions: [
            TestQuestion(id: 1, position: 1, text: "Женщины должны вступать в лесбийские отношения, чтобы противостоять патриархату"),
            TestQuestion(id: 2, position: 2, text: "Деньги важнее любви"),
            TestQuestion(id: 3, position: 3, text: "Ревность — признак настоящих чувств")
        ])
    }

    func submit(testID: Int, version: Int, language: TestLanguage, answers: [TestAnswer]) async throws -> TestResult {
        TestResult(
            testVersion: version, locale: language.locale, attemptId: 1,
            testId: testID,
            testTitle: Self.tests.first { $0.id == testID }?.title ?? "Test",
            completedAt: Date(),
            scores: [
                TestScore(key: "conservatism", title: "conservatism", normalizedScore: 8),
                TestScore(key: "left", title: "left", normalizedScore: 100),
                TestScore(key: "radical", title: "radical", normalizedScore: 0),
                TestScore(key: "cultural", title: "cultural", normalizedScore: 56),
                TestScore(key: "justice", title: "justice", normalizedScore: 25)
            ],
            result: TestOutcome(type: "verdict", title: "Pro-feminist", score: nil, description: nil, imageUrl: nil)
        )
    }
}
