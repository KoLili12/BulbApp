//
//  GameService.swift
//  BulbApp
//

import Foundation

protocol GameService {
    func fetchPacks() async throws -> [Pack]
    func fetchMyPacks() async throws -> [Pack]
    func fetchPack(id: UUID) async throws -> Pack
}

struct LiveGameService: GameService {
    let api: APIClient

    private struct PackListResponse: Decodable {
        let items: [Pack]
    }

    func fetchPacks() async throws -> [Pack] {
        let response: PackListResponse = try await api.request(
            method: "GET",
            path: "packs/packs",
            authorized: true
        )
        return response.items
    }

    func fetchMyPacks() async throws -> [Pack] {
        let response: PackListResponse = try await api.request(
            method: "GET",
            path: "users/me/packs",
            authorized: true
        )
        return response.items
    }

    func fetchPack(id: UUID) async throws -> Pack {
        try await api.request(
            method: "GET",
            path: "packs/packs/\(id.uuidString)",
            authorized: true
        )
    }
}

struct MockGameService: GameService {
    var artificialDelay: Duration = .milliseconds(300)
    var shouldFail: Bool = false

    func fetchPacks() async throws -> [Pack] {
        try await simulate()
        return Pack.mockList
    }

    func fetchMyPacks() async throws -> [Pack] {
        try await simulate()
        return Pack.mockList
    }

    func fetchPack(id: UUID) async throws -> Pack {
        try await simulate()
        guard let pack = Pack.mockList.first(where: { $0.id == id }) else {
            throw ServiceError.notFound
        }
        return pack
    }

    private func simulate() async throws {
        try await Task.sleep(for: artificialDelay)
        if shouldFail { throw ServiceError.network }
    }
}
