//
//  NicknameView.swift
//  BulbApp
//

import SwiftUI

struct NicknameView: View {
    let onClose: () -> Void
    let onComplete: (String) -> Void

    @State private var nickname: String = ""
    @FocusState private var isFocused: Bool

    private var sanitized: String {
        nickname.trimmingCharacters(in: CharacterSet(charactersIn: "@ "))
    }

    private var isValid: Bool {
        sanitized.count >= 3 && sanitized.count <= 50
    }

    var body: some View {
        AuthScreenContainer(
            title: "Pick a nickname",
            subtitle: "This is how other players will see you.",
            onClose: onClose,
            content: {
                AuthTextField(
                    placeholder: "@nickname",
                    text: $nickname
                )
                .focused($isFocused)
                .padding(.horizontal, 19)
            },
            bottomButton: {
                AnyView(
                    AuthPrimaryButton(
                        title: "Get started",
                        action: { onComplete(sanitized) },
                        isEnabled: isValid
                    )
                )
            }
        )
        .navigationBarBackButtonHidden(true)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                isFocused = true
            }
        }
    }
}

#Preview {
    NicknameView(onClose: {}, onComplete: { _ in })
}
