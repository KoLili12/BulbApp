//
//  TestQuestion.swift
//  BulbApp
//

import Foundation

/// Утверждение в игре Tests: игрок отвечает положением стика в поле точек.
struct TestQuestion: Identifiable, Hashable {
    let id: Int
    let text: String
}

extension TestQuestion {
    // TODO: Брать вопросы с бэкенда, когда появится API для Tests.
    static let mocks: [TestQuestion] = [
        TestQuestion(id: 1, text: "Женщины должны вступать в лесбийские отношения, чтобы противостоять патриархату"),
        TestQuestion(id: 2, text: "Деньги важнее любви"),
        TestQuestion(id: 3, text: "Ревность — признак настоящих чувств"),
        TestQuestion(id: 4, text: "Дружба между мужчиной и женщиной невозможна"),
        TestQuestion(id: 5, text: "Лучше горькая правда, чем сладкая ложь")
    ]
}
