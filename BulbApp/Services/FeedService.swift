//
//  FeedService.swift
//  BulbApp
//

import Foundation

protocol FeedService {
    func fetchSingleCards() async throws -> [Card]
    func fetchForYouCards() async throws -> [Card]
}

struct MockFeedService: FeedService {
    var artificialDelay: Duration = .milliseconds(300)
    var shouldFail: Bool = false

    func fetchSingleCards() async throws -> [Card] {
        try await simulate()
        return Card.mockSingles
    }

    func fetchForYouCards() async throws -> [Card] {
        try await simulate()
        return Card.mockForYou
    }

    private func simulate() async throws {
        try await Task.sleep(for: artificialDelay)
        if shouldFail { throw ServiceError.network }
    }
}
