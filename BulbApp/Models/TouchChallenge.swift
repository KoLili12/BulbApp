//
//  TouchChallenge.swift
//  BulbApp
//

import Foundation

/// Челлендж в игре: текст задания и то, что показывается под ним —
/// таймер или картинка.
struct TouchChallenge: Identifiable, Hashable {
    enum Attachment: Hashable {
        case timer(seconds: Int)
        case photo(ChallengeImage)
    }

    let id: UUID
    let type: CardType
    let text: String
    let attachment: Attachment

    init(id: UUID = UUID(), type: CardType, text: String, attachment: Attachment) {
        self.id = id
        self.type = type
        self.text = text
        self.attachment = attachment
    }
}

extension TouchChallenge {
    static let defaultTimerSeconds = 30

    /// Карточка с картинкой показывает фото, без картинки — таймер.
    init(card: Card) {
        self.init(
            id: card.id,
            type: card.type,
            text: card.text,
            attachment: card.mediaURL.map { .photo(.remote($0)) }
                ?? .timer(seconds: Self.defaultTimerSeconds)
        )
    }

    /// Офлайн-набор для превью.
    static let fixed: [TouchChallenge] = [
        TouchChallenge(
            type: .dare,
            text: "Dance like trump 30 seconds",
            attachment: .timer(seconds: defaultTimerSeconds)
        ),
        TouchChallenge(
            type: .truth,
            text: "What's a version of yourself you quietly gave up on, and do you actually miss that person or are you relieved they're gone?",
            attachment: .timer(seconds: defaultTimerSeconds)
        ),
        TouchChallenge(
            type: .dare,
            text: "Recreate this photo with the person to your left",
            attachment: .photo(.asset("1"))
        ),
        TouchChallenge(
            type: .truth,
            text: "Who in this room would you call at 3 a.m. and why?",
            attachment: .timer(seconds: defaultTimerSeconds)
        ),
        TouchChallenge(
            type: .dare,
            text: "Copy this pose and hold it until your next turn",
            attachment: .photo(.asset("2"))
        ),
        TouchChallenge(
            type: .dare,
            text: "Talk only in questions for 30 seconds",
            attachment: .timer(seconds: defaultTimerSeconds)
        )
    ]
}

/// Картинка челленджа: из ассетов (превью) или по ссылке с бэкенда.
enum ChallengeImage: Hashable {
    case asset(String)
    case remote(URL)
}
