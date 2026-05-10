//
//  GameService.swift
//  BulbApp
//

import Foundation

protocol GameService {
    func fetchPacks() async throws -> [QuestionPack]
    func fetchPack(id: Int) async throws -> QuestionPack
}

struct MockGameService: GameService {
    var artificialDelay: Duration = .milliseconds(300)
    var shouldFail: Bool = false

    func fetchPacks() async throws -> [QuestionPack] {
        try await simulate()
        return QuestionPack.mockList
    }

    func fetchPack(id: Int) async throws -> QuestionPack {
        try await simulate()
        guard let pack = QuestionPack.mockList.first(where: { $0.id == id }) else {
            throw ServiceError.notFound
        }
        return pack
    }

    private func simulate() async throws {
        try await Task.sleep(for: artificialDelay)
        if shouldFail { throw ServiceError.network }
    }
}
