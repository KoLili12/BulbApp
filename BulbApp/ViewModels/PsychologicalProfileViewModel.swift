import Foundation
import Observation

@MainActor
@Observable
final class PsychologicalProfileViewModel {
    private(set) var profile: PsychologicalProfile?
    private(set) var generating = false
    private(set) var loading = false
    private(set) var error: String?
    private(set) var insufficientData = false
    private let service: PsychologicalProfileService

    init(service: PsychologicalProfileService) {
        self.service = service
    }

    func load(_ language: TestLanguage) async {
        guard !loading, !generating else { return }
        loading = true
        defer { loading = false }
        do {
            profile = try await service.psychologicalProfile(language: language)
            error = nil
            insufficientData = false
        } catch {
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }

    func generate(_ language: TestLanguage) async {
        guard profile?.refreshStatus == "ready", !loading, !generating, !insufficientData else { return }
        generating = true
        error = nil
        defer { generating = false }
        do {
            let result = try await service.generateExplanation(language: language)
            if result.source == "insufficient_data" {
                insufficientData = true
                return
            }
            // Резервный текст может не сохраняться на сервере.
            profile?.explanation = result
            if var updated = try? await service.psychologicalProfile(language: language) {
                if updated.explanation?.body == nil { updated.explanation = result }
                profile = updated
            }
        } catch {
            guard !Task.isCancelled else { return }
            if let code = (error as? APIError)?.code,
               ["generation_in_progress", "monthly_limit"].contains(code),
               let updated = try? await service.psychologicalProfile(language: language) {
                profile = updated
                if updated.refreshStatus != "ready" { return }
            }
            self.error = error.localizedDescription
        }
    }
}
