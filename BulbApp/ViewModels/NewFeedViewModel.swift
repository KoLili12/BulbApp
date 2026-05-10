//
//  NewFeedViewModel.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import SwiftUI
import Combine

// MARK: - ViewModel
@MainActor
final class NewFeedViewModel: ObservableObject {
    private let feedService: FeedService
    
    @Published var singleCards: [Card] = []
    @Published var forYouCards: [Card] = []
    
    // State properties
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    init(feedService: FeedService) {
        self.feedService = feedService
    }
    
    func load() async {
        defer {
            isLoading = false
        }
        isLoading = true
        async let singleCards = feedService.fetchSingleCards()
        async let multipleCards = feedService.fetchForYouCards()
        
        do {
            self.singleCards = try await singleCards
        } catch {
            errorMessage = error.localizedDescription
        }

        do {
            forYouCards = try await multipleCards
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
