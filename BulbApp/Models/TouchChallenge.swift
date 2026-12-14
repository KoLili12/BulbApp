//
//  TouchChallenge.swift
//  BulbApp
//

import Foundation

/// Фото и таймер задаются независимо для каждой карточки.
struct TouchChallenge: Identifiable, Hashable {
    let id: UUID
    let type: CardType
    let text: String
    let duration: Int
    let image: ChallengeImage?

    init(id: UUID = UUID(), type: CardType, text: String, duration: Int = 0, image: ChallengeImage? = nil) {
        self.id = id
        self.type = type
        self.text = text
        self.duration = duration
        self.image = image
    }
}

extension TouchChallenge {
    init(card: Card) {
        self.init(
            id: card.id,
            type: card.type,
            text: card.text,
            duration: Int(card.duration),
            image: card.mediaURL.map(ChallengeImage.remote)
        )
    }

    /// Офлайн-набор для превью.
    static let fixed: [TouchChallenge] = [
        TouchChallenge(
            type: .dare,
            text: "Dance like trump 30 seconds",
            duration: 30
        ),
        TouchChallenge(
            type: .truth,
            text: "What's a version of yourself you quietly gave up on, and do you actually miss that person or are you relieved they're gone?",
            duration: 0
        ),
        TouchChallenge(
            type: .dare,
            text: "Recreate this photo with the person to your left",
            image: .asset("1")
        ),
        TouchChallenge(
            type: .truth,
            text: "Who in this room would you call at 3 a.m. and why?",
            duration: 45
        ),
        TouchChallenge(
            type: .dare,
            text: "Copy this pose and hold it until your next turn",
            duration: 15, image: .asset("2")
        ),
        TouchChallenge(
            type: .dare,
            text: "Talk only in questions for 30 seconds",
            duration: 30
        )
    ]
}

/// Картинка челленджа: из ассетов (превью) или по ссылке с бэкенда.
enum ChallengeImage: Hashable {
    case asset(String)
    case remote(URL)
}
