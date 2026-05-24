//
//  Pack+Mock.swift
//  BulbApp
//

import Foundation

extension Pack {
    static let mockSingles: [Pack] = [
        Pack(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000101")!,
            title: "Halloween",
            coverURL: "MockImage1",
            isOfficial: true,
            status: .published,
            playsCount: 10_000,
            savesCount: 1_200
        ),
        Pack(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000102")!,
            title: "Summer Vibes",
            coverURL: "MockImage2",
            isOfficial: true,
            status: .published,
            playsCount: 1_234_454,
            savesCount: 56_300
        )
    ]

    static let mockForYou: [Pack] = [
        .mockInterviewYourself,
        .mockChillVibes,
        .mockPartyHits,
        .mockMorningCoffee
    ]

    static let mockInterviewYourself = Pack(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
        title: "Interview yourself",
        coverURL: "1",
        isOfficial: false,
        status: .published,
        playsCount: 1_000_304,
        savesCount: 43,
        author: User(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000001001")!,
            username: "Diane Morgan",
            avatarURL: nil
        ),
        cards: Card.mockInterviewCards
    )

    static let mockChillVibes = Pack(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
        title: "Chill Vibes Only",
        coverURL: "2",
        isOfficial: false,
        status: .published,
        playsCount: 2_600_000,
        savesCount: 67,
        author: User(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000001002")!,
            username: "DJ Relax",
            avatarURL: nil
        ),
        cards: Card.mockChillCards
    )

    static let mockPartyHits = Pack(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
        title: "Party Hits 2024",
        coverURL: "3",
        isOfficial: false,
        status: .published,
        playsCount: 2_600_000,
        savesCount: 120,
        author: User(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000001003")!,
            username: "Party Master",
            avatarURL: nil
        ),
        cards: Card.mockPartyCards
    )

    static let mockMorningCoffee = Pack(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
        title: "Morning Coffee",
        coverURL: "4",
        isOfficial: false,
        status: .published,
        playsCount: 2_600_000,
        savesCount: 35,
        author: User(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000001004")!,
            username: "Smooth Jazz",
            avatarURL: nil
        ),
        cards: Card.mockMorningCards
    )

    static let mockList: [Pack] = mockForYou
}

extension Card {
    static let mockInterviewCards: [Card] = [
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            type: .truth,
            text: "Why are pyramids that shape — is it to stop homeless people sleeping on them?",
            sortOrder: 0
        ),
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            type: .truth,
            text: "What's the most embarrassing thing that happened to you this year?",
            sortOrder: 1
        ),
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            type: .truth,
            text: "If you could relive one day, which would it be and why?",
            sortOrder: 2
        ),
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            type: .dare,
            text: "Speak in a British accent for the next 3 rounds.",
            sortOrder: 3
        ),
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            type: .dare,
            text: "Describe yourself using only three songs.",
            sortOrder: 4
        )
    ]

    static let mockChillCards: [Card] = [
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
            type: .truth,
            text: "What is your most relaxing memory?",
            sortOrder: 0
        ),
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
            type: .dare,
            text: "Sing the chorus of your favorite chill song.",
            sortOrder: 1
        )
    ]

    static let mockPartyCards: [Card] = [
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
            type: .dare,
            text: "Dance for 30 seconds without music.",
            sortOrder: 0
        ),
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
            type: .truth,
            text: "What is the wildest party story you have?",
            sortOrder: 1
        )
    ]

    static let mockMorningCards: [Card] = [
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
            type: .truth,
            text: "What is your morning ritual?",
            sortOrder: 0
        ),
        Card(
            id: UUID(),
            packID: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
            type: .dare,
            text: "Imitate your favorite barista.",
            sortOrder: 1
        )
    ]
}

