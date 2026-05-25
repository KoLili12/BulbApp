//
//  ProfileService.swift
//  BulbApp
//

import Foundation

protocol ProfileService {
    func fetchCurrentProfile() async throws -> UserProfile
    func logout() async throws
    func resetPassword() async throws
}

struct LiveProfileService: ProfileService {
    let api: APIClient
    let session: SessionStore
    let auth: AuthService

    func fetchCurrentProfile() async throws -> UserProfile {
        try await api.request(
            method: "GET",
            path: "users/me",
            authorized: true
        )
    }

    func logout() async throws {
        defer {
            Task { @MainActor in session.clear() }
        }
        guard let refresh = await session.refreshToken else { return }
        try? await auth.logout(refreshToken: refresh)
    }

    func resetPassword() async throws {
        // Not implemented on backend yet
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

    func resetPassword() async throws {
        try await simulate()
    }

    private func simulate() async throws {
        try await Task.sleep(for: artificialDelay)
        if shouldFail { throw ServiceError.network }
    }
}
