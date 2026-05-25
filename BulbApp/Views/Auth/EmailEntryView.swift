//
//  EmailEntryView.swift
//  BulbApp
//

import SwiftUI

struct EmailEntryView: View {
    let onClose: () -> Void
    let onNext: (String) -> Void
    var onLogIn: (String) -> Void = { _ in }

    @State private var email: String = ""
    @FocusState private var isFocused: Bool

    private var isValid: Bool {
        email.contains("@") && email.contains(".") && email.count >= 5
    }

    var body: some View {
        AuthScreenContainer(
            title: "Log in or sign up",
            onClose: onClose,
            content: {
                VStack(spacing: 16) {
                    AuthTextField(
                        placeholder: "Email",
                        text: $email,
                        keyboardType: .emailAddress,
                        textContentType: .emailAddress
                    )
                    .focused($isFocused)

                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .foregroundColor(.white.opacity(0.7))
                        Button("Log in") { onLogIn(email) }
                            .foregroundColor(Color(hex: "8A5ACA"))
                    }
                    .font(Font.custom("SF Pro", size: 15))
                }
                .padding(.horizontal, 19)
            },
            bottomButton: {
                AnyView(
                    AuthPrimaryButton(
                        title: "Next",
                        action: { onNext(email) },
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
    EmailEntryView(onClose: {}, onNext: { _ in })
}
