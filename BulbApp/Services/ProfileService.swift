//
//  ProfileService.swift
//  BulbApp
//

import Foundation

protocol ProfileService {
    func fetchCurrentProfile() async throws -> UserProfile
    func logout() async throws
}

struct LiveProfileService: ProfileService {
    let api: APIClient
    let session: SessionStore
    let auth: AuthService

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
