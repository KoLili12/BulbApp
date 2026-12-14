//
//  GameCircle.swift
//  BulbApp
//
//  Created by Николай Жирнов on 19.12.2025.
//

import SwiftUI

struct GameCircle: Identifiable {
    let id = UUID()
    let touchId: ObjectIdentifier
    var position: CGPoint
    var isPressed: Bool = false
    /// Моменты появления и победы — по ним Touch-игра анимирует размер круга.
    let createdAt = Date()
    var wonAt: Date?
}
