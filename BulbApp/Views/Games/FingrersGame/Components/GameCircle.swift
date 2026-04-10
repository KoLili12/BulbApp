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
}
