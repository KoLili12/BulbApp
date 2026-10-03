//
//  AuthPrimaryButton.swift
//  BulbApp
//

import SwiftUI

/// Главная кнопка шага — та же фиолетовая капсула, что «start» на экране выбора режима.
/// Пока идёт запрос, показывает крутилку и не нажимается.
struct AuthPrimaryButton: View {
    let title: String
    let action: () -> Void
    var isEnabled: Bool = true

    @Environment(\.authRequestState) private var requestState

    private var isLoading: Bool { requestState.isLoading }

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(.system(size: 19, weight: .bold))
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(.white)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                Capsule()
                    .fill(Color.startAccent)
                    .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                    .glossyInnerShadows(Capsule(), depth: 4)
            )
            .contentShape(Capsule())
        }
        .buttonStyle(AuthPressStyle())
        .disabled(!isEnabled || isLoading)
        .opacity(isEnabled || isLoading ? 1 : 0.45)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
    }
}

/// Лёгкое «вдавливание» по нажатию.
struct AuthPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Строка «вопрос + ссылка», например «Already have an account? Log in».
struct AuthLinkRow: View {
    let prompt: String
    let linkTitle: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Text(prompt)
                .foregroundStyle(Color.text.opacity(0.55))
            Button(linkTitle, action: action)
                .fontWeight(.semibold)
                .foregroundStyle(Color.startAccent)
        }
        .font(.system(size: 15))
        .frame(maxWidth: .infinity)
    }
}
