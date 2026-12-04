//
//  ForgotPasswordView.swift
//  BulbApp
//

import SwiftUI

/// Сброс пароля, шаг 1: e-mail, на который зарегистрирован аккаунт.
struct ForgotPasswordView: View {
    var initialEmail: String = ""
    /// В режиме сброса из профиля это первый экран — кнопки «назад» нет.
    var showsBack = true
    let onClose: () -> Void
    let onNext: (String) -> Void

    @State private var email: String = ""
    @FocusState private var focus: Bool?

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespaces)
    }

    private var isValid: Bool { trimmedEmail.isPlausibleEmail }

    var body: some View {
        AuthScreenContainer(
            title: "Reset password",
            subtitle: Text("Enter the e-mail of your account and we'll help you set a new password."),
            showsBack: showsBack,
            onClose: onClose
        ) {
            AuthTextField(
                placeholder: "you@example.com",
                text: $email,
                focus: $focus,
                field: true,
                systemImage: "envelope",
                keyboardType: .emailAddress,
                textContentType: .emailAddress,
                submitLabel: .continue,
                onSubmit: submit
            )
        } footer: {
            AuthPrimaryButton(title: "Continue", action: submit, isEnabled: isValid)
        }
        .onAppear {
            if email.isEmpty { email = initialEmail }
        }
        .task { focus = true }
    }

    private func submit() {
        guard isValid else { return }
        onNext(trimmedEmail)
    }
}

/// Сброс пароля без токена в ответе: инструкции ушли на почту.
/// Сервер отвечает так же и для незнакомого адреса, поэтому текст нейтральный.
struct ResetLinkSentView: View {
    let email: String
    let onClose: () -> Void

    var body: some View {
        AuthScreenContainer(
            title: "Check your e-mail",
            subtitle: Text("If an account with \(email) exists, we've sent a link to reset the password."),
            onClose: onClose
        ) {
            EmptyView()
        } footer: {
            AuthPrimaryButton(title: "Done", action: onClose, isEnabled: true)
        }
    }
}

#Preview {
    ForgotPasswordView(onClose: {}, onNext: { _ in })
}
