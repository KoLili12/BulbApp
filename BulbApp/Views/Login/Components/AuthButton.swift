//
//  AuthButton.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.03.2026.
//

import SwiftUI

/// Фиолетовая кнопка стартового экрана в стиле остальных кнопок приложения:
/// капсула с «объёмом» из внутренних теней.
struct AuthButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    Capsule()
                        .fill(LoginConstants.accent)
                        .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                        .glossyInnerShadows(Capsule(), depth: 4)
                )
                .contentShape(Capsule())
        }
        .buttonStyle(AuthPressStyle())
    }
}
