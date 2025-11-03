//
//  NewFeedViewModel.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import SwiftUI
import Combine

// MARK: - ViewModel
final class NewFeedViewModel: ObservableObject {
    @Published var singleCards: [Card] = []
    @Published var forYouCards: [Card] = []
    
    init() {
        loadMockData()
    }
    
    func loadMockData() {
        // Mock данные для Single секции
        singleCards = [
            Card(
                id: 1,
                imageName: "halloween_image",
                title: "Halloween",
                author: "",
                views: "",
                playsCount: 0
            ),
            Card(
                id: 2,
                imageName: "summer_image",
                title: "Summer Vibes",
                author: "",
                views: "",
                playsCount: 0
            ),
            Card(
                id: 3,
                imageName: "workout_image",
                title: "Workout",
                author: "",
                views: "",
                playsCount: 0
            )
        ]
        
        // Mock данные для For You секции
        forYouCards = [
            Card(
                id: 4,
                imageName: "MockImage",
                title: "Best playlist for Justin Bieber and his little friends",
                author: "P. Diddy",
                views: "1M",
                playsCount: 43
            ),
            Card(
                id: 5,
                imageName: "MockImage",
                title: "Chill Vibes Only",
                author: "DJ Relax",
                views: "2.5M",
                playsCount: 67
            ),
            Card(
                id: 6,
                imageName: "MockImage",
                title: "Party Hits 2024",
                author: "Party Master",
                views: "5M",
                playsCount: 120
            ),
            Card(
                id: 7,
                imageName: "MockImage",
                title: "Morning Coffee",
                author: "Smooth Jazz",
                views: "800K",
                playsCount: 35
            ),
            Card(
                id: 8,
                imageName: "MockImage",
                title: "Workout Energy",
                author: "Fitness Pro",
                views: "3.2M",
                playsCount: 89
            ),
            Card(
                id: 9,
                imageName: "MockImage",
                title: "Late Night Drive",
                author: "Night Rider",
                views: "1.8M",
                playsCount: 52
            )
        ]
    }
}
