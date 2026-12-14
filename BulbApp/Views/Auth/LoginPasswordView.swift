//
//  LoginPasswordView.swift
//  BulbApp
//

import SwiftUI

struct LoginPasswordView: View {
    var initialEmail: String = ""
    let onClose: () -> Void
    let onNext: (String, String) -> Void
    var onForgotPassword: (String) -> Void = { _ in }

    @State private var email: String = ""
    @State private var password: String = ""
    @FocusState private var focus: Field?

    private enum Field { case email, password }

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespaces)
    }

    private var isValid: Bool {
        trimmedEmail.isPlausibleEmail && !password.isEmpty
    }

    var body: some View {
        AuthScreenContainer(
            title: "Welcome back",
            subtitle: Text("Log in to keep playing."),
            onClose: onClose
        ) {
            VStack(spacing: 14) {
                AuthTextField(
                    placeholder: "E-mail",
                    text: $email,
                    focus: $focus,
                    field: .email,
                    systemImage: "envelope",
                    keyboardType: .emailAddress,
                    textContentType: .emailAddress,
                    onSubmit: { focus = .password }
                )

                AuthTextField(
                    placeholder: "Password",
                    text: $password,
                    focus: $focus,
                    field: .password,
                    systemImage: "lock",
                    isSecure: true,
                    textContentType: .password,
                    submitLabel: .go,
                    onSubmit: submit
                )
            }
        } footer: {
            VStack(spacing: 18) {
                AuthPrimaryButton(title: "Log in", action: submit, isEnabled: isValid)
                AuthLinkRow(prompt: "Forgot your password?", linkTitle: "Reset it") {
                    onForgotPassword(trimmedEmail)
                }
            }
        }
        .onAppear {
            if email.isEmpty { email = initialEmail }
        }
        .task { focus = initialEmail.isEmpty ? .email : .password }
    }

    private func submit() {
        guard isValid else { return }
        onNext(trimmedEmail, password)
    }
}

#Preview {
    LoginPasswordView(initialEmail: "you@example.com", onClose: {}, onNext: { _, _ in })
}
