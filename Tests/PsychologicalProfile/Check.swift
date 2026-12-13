// From the repository root with a booted simulator: Tests/TestGame/run.sh Tests/PsychologicalProfile/Check.swift
import Foundation
@testable import BulbApp

@MainActor
private final class Fixture: PsychologicalProfileService {
    var posts = 0
    var status = "ready"
    var saved: PsychologicalProfile.Explanation?
    var insufficient = false

    func psychologicalProfile(language: TestLanguage) async throws -> PsychologicalProfile {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let json = """
        {"axes":[{"axis":"E","visible":true,"level":"high","n":6,"score":0.41},
                 {"axis":"O","visible":false,"level":"low","n":2,"score":-0.1}],
         "refresh_status":"\(status)","explanation":null}
        """
        var profile = try decoder.decode(PsychologicalProfile.self, from: Data(json.utf8))
        profile.explanation = saved
        return profile
    }

    func generateExplanation(language: TestLanguage) async throws -> PsychologicalProfile.Explanation {
        posts += 1
        if insufficient { return .init(source: "insufficient_data", text: nil) }
        let json = """
        {"source":"llm","text":{"paragraphs":[{"text":"First"},{"text":"Second"}]}}
        """
        let result = try JSONDecoder().decode(PsychologicalProfile.Explanation.self, from: Data(json.utf8))
        saved = result
        status = "idle"
        return result
    }
}

@main
struct Check {
    @MainActor static func main() async {
        let service = Fixture()
        let model = PsychologicalProfileViewModel(service: service)
        let language = TestLanguage()
        await model.load(language)
        precondition(model.profile?.axes.first?.rank == 4 && model.profile?.axes.last?.rank == nil)
        precondition(service.posts == 0)
        await model.generate(language)
        precondition(model.profile?.explanation?.body == "First\n\nSecond")
        for status in ["idle", "generating", "scheduled", "monthly_limit"] {
            service.status = status
            await model.load(language)
            await model.generate(language)
            precondition(service.posts == 1 && model.profile?.explanation?.body != nil)
        }
        service.status = "ready"
        service.insufficient = true
        await model.load(language)
        await model.generate(language)
        precondition(model.insufficientData && service.posts == 2)
        print("PASS: profile visibility, generation, saved description, quotas, insufficient data")
    }
}
