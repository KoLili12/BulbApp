//
//  CreatePasswordView.swift
//  BulbApp
//

import SwiftUI

struct CreatePasswordView: View {
    let onClose: () -> Void
    let onNext: (String) -> Void

    @State private var password: String = ""
    @State private var confirm: String = ""
    @FocusState private var focusedField: Field?

    private enum Field { case password, confirm }

    private var isValid: Bool {
        password.count >= 8 && password == confirm
    }

    var body: some View {
        AuthScreenContainer(
            title: "Create a password",
            subtitle: "Use at least 8 characters. You’ll use it to log in next time.",
            onClose: onClose,
            content: {
                VStack(spacing: 14) {
                    AuthTextField(
                        placeholder: "Password",
                        text: $password,
                        isSecure: true,
                        textContentType: .newPassword
                    )
                    .focused($focusedField, equals: .password)

                    AuthTextField(
                        placeholder: "Confirm password",
                        text: $confirm,
                        isSecure: true,
                        textContentType: .newPassword
                    )
                    .focused($focusedField, equals: .confirm)
                }
                .padding(.horizontal, 19)
            },
            bottomButton: {
                AnyView(
                    AuthPrimaryButton(
                        title: "Next",
                        action: { onNext(password) },
                        isEnabled: isValid
                    )
                )
            }
        )
        .navigationBarBackButtonHidden(true)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                focusedField = .password
            }
        }
    }
}

#Preview {
    CreatePasswordView(onClose: {}, onNext: { _ in })
}
