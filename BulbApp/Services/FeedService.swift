//
//  FeedService.swift
//  BulbApp
//

import Foundation

protocol FeedService {
    func fetchSinglePacks() async throws -> [Pack]
    func fetchForYouPacks() async throws -> [Pack]
}

struct MockFeedService: FeedService {
    var artificialDelay: Duration = .milliseconds(300)
    var shouldFail: Bool = false

    func fetchSinglePacks() async throws -> [Pack] {
        try await simulate()
        return Pack.mockSingles
    }

    func fetchForYouPacks() async throws -> [Pack] {
        try await simulate()
        return Pack.mockForYou
    }

    private func simulate() async throws {
        try await Task.sleep(for: artificialDelay)
        if shouldFail { throw ServiceError.network }
    }
}
