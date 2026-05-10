//
//  QuestionPack.swift
//  BulbApp
//

import Foundation

struct QuestionPack: Codable, Hashable, Identifiable {
    let id: Int
    let title: String
    let author: String
    let cardsCount: Int
    let playsCount: Int
    let cardId: Int
    let questions: [Question]

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case author
        case cardsCount = "cards_count"
        case playsCount = "plays_count"
        case cardId = "card_id"
        case questions
    }
}
