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
