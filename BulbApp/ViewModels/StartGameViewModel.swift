//
//  StartGameViewModel.swift
//  BulbApp
//

import Foundation
import Combine

@MainActor
final class StartGameViewModel: ObservableObject {
    private let gameService: GameService

    @Published var isLoading: Bool = false
    @Published var messageError: Error?

    @Published var pack: Pack?

    var truthCount: Int {
        pack?.cards.filter { $0.type == .truth }.count ?? 0
    }

    var dareCount: Int {
        pack?.cards.filter { $0.type == .dare }.count ?? 0
    }

    init(gameService: GameService) {
        self.gameService = gameService
    }

    func load(packID: UUID) async {
        defer { isLoading = false }
        isLoading = true

        do {
            self.pack = try await gameService.fetchPack(id: packID)
        } catch {
            messageError = error
        }
    }
}
