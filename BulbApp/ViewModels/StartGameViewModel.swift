//
//  StartGameViewModel.swift
//  BulbApp
//
//  Created by Николай Жирнов on 25.04.2026.
//

import Foundation
import Combine

@MainActor
final class StartGameViewModel: ObservableObject {
    private let gameService: GameService
    
    @Published var isLoading: Bool = false
    @Published var messageError: Error?
    
    @Published var questionPack: QuestionPack?
    
    init(gameService: GameService) {
        self.gameService = gameService
    }
    
    func load(cardId: Int) async {
        defer {
            isLoading = false
        }
        isLoading = true
        async let questionPack: QuestionPack? = gameService.fetchPack(id: cardId)
        
        do {
            self.questionPack = try await questionPack
        } catch {
            messageError = error
        }
    }
}
