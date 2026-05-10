//
//  Card+Mock.swift
//  BulbApp
//

import Foundation

extension Card {
    static let mockSingles: [Card] = [
        Card(
            id: 1,
            imageName: "MockImage1",
            title: "Halloween",
            author: "",
            views: 10000,
            playsCount: 0
        ),
        Card(
            id: 2,
            imageName: "MockImage2",
            title: "Summer Vibes",
            author: "",
            views: 1234454,
            playsCount: 0
        )
    ]

    static let mockForYou: [Card] = [
        Card(
            id: 1,
            imageName: "1",
            title: "Best playlist for Justin Bieber and his little friends",
            author: "P. Diddy",
            views: 1000304,
            playsCount: 43
        ),
        Card(
            id: 2,
            imageName: "2",
            title: "Chill Vibes Only",
            author: "DJ Relax",
            views: 2600000,
            playsCount: 67
        ),
        Card(
            id: 3,
            imageName: "3",
            title: "Party Hits 2024",
            author: "Party Master",
            views: 2600000,
            playsCount: 120
        ),
        Card(
            id: 4,
            imageName: "4",
            title: "Morning Coffee",
            author: "Smooth Jazz",
            views: 2600000,
            playsCount: 35
        )
    ]
}
