//
//  NewFeedViewModel.swift
//  BulbApp
//

import SwiftUI
import Combine

@MainActor
final class NewFeedViewModel: ObservableObject {
    private let feedService: FeedService

    @Published var singlePacks: [Pack] = []
    @Published var forYouPacks: [Pack] = []

    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    init(feedService: FeedService) {
        self.feedService = feedService
    }

    func load() async {
        defer { isLoading = false }
        isLoading = true

        async let singles = feedService.fetchSinglePacks()
        async let forYou = feedService.fetchForYouPacks()

        do {
            self.singlePacks = try await singles
        } catch {
            errorMessage = error.localizedDescription
        }

        do {
            self.forYouPacks = try await forYou
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
