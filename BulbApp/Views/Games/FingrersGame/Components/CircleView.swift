//
//  CircleView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 21.12.2025.
//


import SwiftUI
import Combine


// MARK: - Кружок для игры
struct CircleView: View {
    let circle: GameCircle
    let isWinner: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(.white)
                .frame(width: circleSize, height: circleSize)
                .scaleEffect(isWinner ? 1.8 : 1.0)
                .opacity(circle.isPressed ? 1.0 : 0.7)
                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: isWinner)
                .animation(.easeInOut(duration: 0.15), value: circle.isPressed)
            
            // Индикатор нажатия
            if circle.isPressed && !isWinner {
                Circle()
                    .stroke(.white.opacity(0.5), lineWidth: 3)
                    .frame(width: circleSize + 20, height: circleSize + 20)
                    .scaleEffect(circle.isPressed ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true), value: circle.isPressed)
            }
        }
    }
    
    private var circleSize: CGFloat {
        isWinner ? 100 : 80
    }
}
