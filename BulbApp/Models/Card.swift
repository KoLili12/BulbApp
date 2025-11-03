//
//  Card.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import Foundation

import Foundation

struct Card: Codable, Hashable, Identifiable {
    let id: Int
    let imageName: String
    let title: String
    let author: String
    let views: String
    let playsCount: Int
    
    enum CodingKeys: String, CodingKey {
        case id
        case imageName = "image_name"
        case title
        case author
        case views
        case playsCount = "tracks_count"
    }
}
