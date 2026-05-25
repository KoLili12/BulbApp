//
//  LoginPasswordView.swift
//  BulbApp
//

import SwiftUI

struct LoginPasswordView: View {
    var initialEmail: String = ""
    let onClose: () -> Void
    let onNext: (String, String) -> Void
    var onForgotPassword: () -> Void = {}

    @State private var email: String = ""
    @State private var password: String = ""
    @FocusState private var focusedField: Field?

    private enum Field { case email, password }

    private var isValid: Bool {
        email.contains("@") && email.contains(".") && password.count >= 1
    }

    var body: some View {
        AuthScreenContainer(
            title: "Log in",
            onClose: onClose,
            content: {
                VStack(spacing: 14) {
                    AuthTextField(
                        placeholder: "Email",
                        text: $email,
                        keyboardType: .emailAddress,
                        textContentType: .emailAddress
                    )
                    .focused($focusedField, equals: .email)

                    AuthTextField(
                        placeholder: "Password",
                        text: $password,
                        isSecure: true,
                        textContentType: .password
                    )
                    .focused($focusedField, equals: .password)

                    Button(action: onForgotPassword) {
                        Text("Forgot password")
                            .font(Font.custom("SF Pro", size: 16).weight(.medium))
                            .foregroundColor(Color(hex: "8A5ACA"))
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 19)
            },
            bottomButton: {
                AnyView(
                    AuthPrimaryButton(
                        title: "Next",
                        action: { onNext(email, password) },
                        isEnabled: isValid
                    )
                )
            }
        )
        .navigationBarBackButtonHidden(true)
        .onAppear {
            email = initialEmail
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                focusedField = initialEmail.isEmpty ? .email : .password
            }
        }
    }
}

#Preview {
    LoginPasswordView(onClose: {}, onNext: { _, _ in })
}
