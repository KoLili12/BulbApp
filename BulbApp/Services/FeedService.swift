//
//  FeedService.swift
//  BulbApp
//

import Foundation

protocol FeedService {
    func fetchSinglePacks() async throws -> [Pack]
    func fetchForYouPacks() async throws -> [Pack]
}

struct LiveFeedService: FeedService {
    let api: APIClient

    private struct PackListResponse: Decodable {
        let items: [Pack]
    }

    func fetchSinglePacks() async throws -> [Pack] {
        try await fetchPublicPacks()
    }

    func fetchForYouPacks() async throws -> [Pack] {
        async let publicPacks = fetchPublicPacks()
        async let myPacks = fetchMyPacks()

        let ownedPacks = try await myPacks
        let listedPacks = try await publicPacks
        let combinedPacks = ownedPacks + listedPacks
        var uniquePacks: [Pack] = []
        var seenIDs = Set<UUID>()
        for pack in combinedPacks {
            if seenIDs.insert(pack.id).inserted {
                uniquePacks.append(pack)
            }
        }
        return await fetchDetails(for: uniquePacks)
    }

    private func fetchPublicPacks() async throws -> [Pack] {
        let response: PackListResponse = try await api.request(
            method: "GET",
            path: "packs/packs",
            authorized: true
        )
        return response.items
    }

    private func fetchMyPacks() async throws -> [Pack] {
        let response: PackListResponse = try await api.request(
            method: "GET",
            path: "users/me/packs",
            authorized: true
        )
        return response.items
    }

    private func fetchDetails(for packs: [Pack]) async -> [Pack] {
        await withTaskGroup(of: (Int, Pack).self) { group in
            for (index, pack) in packs.enumerated() {
                group.addTask {
                    let detailed: Pack? = try? await api.request(
                        method: "GET",
                        path: "packs/packs/\(pack.id.uuidString)",
                        authorized: true
                    )
                    return (index, detailed ?? pack)
                }
            }

            var results = Array(repeating: Pack?.none, count: packs.count)
            for await (index, pack) in group {
                results[index] = pack
            }
            return results.compactMap { $0 }
        }
    }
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
