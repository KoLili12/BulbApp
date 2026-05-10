//
//  QuestionPack+Mock.swift
//  BulbApp
//

import Foundation

extension QuestionPack {
    static let mockInterviewYourself = QuestionPack(
        id: 1,
        title: "Interview yourself",
        author: "Diane Morgan",
        cardsCount: 32,
        playsCount: 43_500,
        cardId: 1,
        questions: [
            Question(id: 1, text: "Why are pyramids that shape — is it to stop homeless people sleeping on them?"),
            Question(id: 2, text: "What's the most embarrassing thing that happened to you this year?"),
            Question(id: 3, text: "If you could relive one day, which would it be and why?"),
            Question(id: 4, text: "What's a belief you held as a kid that turned out to be totally wrong?"),
            Question(id: 5, text: "Describe yourself using only three songs.")
        ]
    )

    static let mockQuizzes = QuestionPack(
        id: 2,
        title: "Pop Culture Quiz",
        author: "Trivia Team",
        cardsCount: 20,
        playsCount: 12_300,
        cardId: 2,
        questions: [
            Question(id: 10, text: "Which year did the first iPhone launch?"),
            Question(id: 11, text: "Who painted the Mona Lisa?"),
            Question(id: 12, text: "What is the capital of Australia?")
        ]
    )

    static let mockFriendshipBook = QuestionPack(
        id: 3,
        title: "Best Friends Forever",
        author: "Anonymous",
        cardsCount: 15,
        playsCount: 8_700,
        cardId: 3,
        questions: [
            Question(id: 20, text: "What's your favorite memory of us?"),
            Question(id: 21, text: "Describe me in three words."),
            Question(id: 22, text: "What's something you've always wanted to tell me?")
        ]
    )

    static let mockList: [QuestionPack] = [
        .mockInterviewYourself,
        .mockQuizzes,
        .mockFriendshipBook
    ]
}
