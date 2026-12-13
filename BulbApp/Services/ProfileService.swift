//
//  ProfileService.swift
//  BulbApp
//

import Foundation

protocol PsychologicalProfileService {
    func psychologicalProfile(language: TestLanguage) async throws -> PsychologicalProfile
    func generateExplanation(language: TestLanguage) async throws -> PsychologicalProfile.Explanation
}

protocol ProfileService: PsychologicalProfileService {
    func fetchCurrentProfile() async throws -> UserProfile
    func logout() async throws
}

struct LiveProfileService: ProfileService {
    let api: APIClient
    let session: SessionStore
    let auth: AuthService

    func psychologicalProfile(language: TestLanguage) async throws -> PsychologicalProfile {
        try await api.request(
            method: "GET", path: "tests/me/profile", query: [language.query],
            acceptLanguage: language.acceptLanguage, authorized: true
        )
    }

    func generateExplanation(language: TestLanguage) async throws -> PsychologicalProfile.Explanation {
        try await api.request(
            method: "POST", path: "tests/me/profile/explanation", query: [language.query],
            acceptLanguage: language.acceptLanguage, authorized: true
        )
    }

    func fetchCurrentProfile() async throws -> UserProfile {
        try await api.request(method: "GET", path: "auth/me", authorized: true)
    }

    /// Отзывает refresh-токен на бэкенде и в любом случае чистит локальную сессию.
    func logout() async throws {
        let refreshToken = session.refreshToken
        defer { session.clear() }
        guard let refreshToken else { return }
        try? await auth.logout(refreshToken: refreshToken)
    }
}

struct MockProfileService: ProfileService {
    var artificialDelay: Duration = .milliseconds(300)
    var shouldFail: Bool = false

    func psychologicalProfile(language: TestLanguage) async throws -> PsychologicalProfile {
        try await simulate()
        return PsychologicalProfile(
            axes: zip(["E", "A", "C", "N", "O"], ["high", "very_high", "mid", "low", ""]).map {
                .init(axis: $0, n: $1.isEmpty ? 2 : 6, visible: !$1.isEmpty, level: $1)
            },
            explanation: nil, refreshStatus: "ready", refreshAt: nil, freeMonthly: nil
        )
    }

    func generateExplanation(language: TestLanguage) async throws -> PsychologicalProfile.Explanation {
        try await simulate()
        return .init(source: "llm", text: .init(paragraphs: [
            .init(text: "You enjoy meeting new people and often notice when someone feels left out.")
        ]))
    }

    func fetchCurrentProfile() async throws -> UserProfile {
        try await simulate()
        return UserProfile.mockCurrent
    }

    func logout() async throws {
        try await simulate()
    }

    private func simulate() async throws {
        try await Task.sleep(for: artificialDelay)
        if shouldFail { throw ServiceError.network }
    }
}
