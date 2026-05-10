//
//  Question.swift
//  BulbApp
//

import Foundation

struct Question: Codable, Hashable, Identifiable {
    let id: Int
    let text: String
}
