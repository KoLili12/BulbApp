import Foundation
@testable import BulbApp

@MainActor
private final class Fixture: TestsService {
    var enabled: Bool?
    var requests = 0
    var submissions = 0
    var failure: APIError?

    func setLanguage(_ language: TestLanguage) async throws {}
    func usage() async throws -> TestUsage { fatalError("No quota preflight expected") }

    func search(query: String, limit: Int, offset: Int, language: TestLanguage) async throws -> TestsPage {
        let total = query.isEmpty ? 43 : 1
        let rows = (offset..<min(offset + limit, total)).map { TestSummary(id: $0, title: "Test") }
        return TestsPage(tests: rows, total: total)
    }

    func test(id: Int, language: TestLanguage) async throws -> TestDetail {
        let data = Data("""
        {"id":1,"version":3,"title":"Test","questions":[
          {"id":12,"position":1,"text":"First"},{"id":50,"position":2,"text":"Second"}],
         "education":[
          {"key":"intro","placement":"before_test","text":"Hello"},
          {"key":"pause","placement":"after_block","after_position":1,
           "when":{"question":1,"max":0},"text":"Pause"}]}
        """.utf8)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(TestDetail.self, from: data)
    }

    func submit(testID: Int, version: Int, language: TestLanguage, answers: [TestAnswer]) async throws -> TestResult {
        precondition(version == 3 && answers.map(\.questionId) == [12, 50])
        precondition(answers[0].value > 0 && answers[1].value == 0)
        submissions += 1
        return TestResult(testVersion: version, locale: language.locale, attemptId: 99,
                          testId: testID, testTitle: "Test", completedAt: Date(), scores: [], reviewEnabled: enabled)
    }

    func review(attemptID: Int, language: TestLanguage) async throws -> TestReview {
        precondition(attemptID == 99)
        requests += 1
        if let failure { throw failure }
        return TestReview(locale: language.locale, summary: "Done", observations: [])
    }
}

@main
struct Check {
    @MainActor static func main() async throws {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        for kind in ["numeric", "verdict", "category"] {
            let json = """
            {"test_version":2,"test_title":"Test","attempt_id":3,"test_id":1,"completed_at":0,
             "scores":[],"locale":"en","show_scales":false,"review_enabled":false,
             "result":{"type":"\(kind)","title":"Title","score":0,"image_url":"https://example.org/a.jpg"},
             "education":[{"key":"end","placement":"after_result","text":"Hello","source_ids":["s"]}]}
            """
            let result = try decoder.decode(TestResult.self, from: Data(json.utf8))
            precondition(result.result?.type == kind && result.result?.score == 0 && result.result?.imageUrl != nil)
            precondition(result.showScales == false && result.reviewEnabled == false)
            precondition(result.education?.first?.sourceIds == ["s"])
        }
        let service = Fixture()
        let catalog = TestsCatalogViewModel(service: service)
        await catalog.load()
        await catalog.loadMore()
        await catalog.loadMore()
        precondition(catalog.tests.count == 43 && catalog.nextOffset == nil)
        catalog.query = "one"
        await catalog.load()
        precondition(catalog.tests.count == 1)
        let game = TestGameViewModel(summary: catalog.tests[0], service: service)
        for enabled: Bool? in [nil, false, true] {
            service.enabled = enabled
            service.failure = .http(status: 503, code: "generation_unavailable", message: nil)
            let previous = service.requests
            await game.load()
            guard case .notes(let notes) = game.phase, notes.first?.key == "intro" else { fatalError() }
            await game.continueFromNotes()
            await game.goNext()
            guard case .notes(let pause) = game.phase, pause.first?.key == "pause" else { fatalError() }
            await game.continueFromNotes()
            game.goBack()
            game.currentOffset = CGSize(width: 50, height: 0)
            await game.goNext()
            precondition(game.index == 1 && game.phase == .answering)
            await game.goNext()
            guard case .result = game.phase else { fatalError() }
            if enabled == false {
                precondition(game.analysis == .hidden && service.requests == previous)
                continue
            }
            game.requestReview()
            try await waitForReview(game)
            guard case .failed(_, retry: true) = game.analysis else { fatalError() }
            precondition(service.requests == previous + 1)
            service.failure = nil
            game.requestReview()
            try await waitForReview(game)
            precondition(game.analysis == .ready("Done") && service.requests == previous + 2)
        }
        precondition(service.submissions == 3)
        print("PASS: results, pagination, notes, navigation, automatic review, retry, disabled review")
    }

    @MainActor static func waitForReview(_ game: TestGameViewModel) async throws {
        for _ in 0..<100 where game.analysis == .loading {
            try await Task.sleep(for: .milliseconds(5))
        }
    }
}
