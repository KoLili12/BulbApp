//
//  CreatePasswordView.swift
//  BulbApp
//

import SwiftUI

struct CreatePasswordView: View {
    var title = "Create a password"
    var subtitle = "You'll use it to log in next time."
    var step: (current: Int, total: Int)? = (2, 3)
    var buttonTitle = "Continue"
    let onClose: () -> Void
    let onNext: (String) -> Void

    @State private var password: String = ""
    @State private var confirm: String = ""
    @FocusState private var focus: Field?

    private enum Field { case password, confirm }

    /// Бэкенд принимает 8–72 символа (72 байта — предел bcrypt).
    private var hasValidLength: Bool {
        AuthLimits.passwordLength.contains(password.count)
            && password.utf8.count <= AuthLimits.passwordLength.upperBound
    }

    private var passwordsMatch: Bool {
        !confirm.isEmpty && password == confirm
    }

    private var isValid: Bool { hasValidLength && passwordsMatch }

    var body: some View {
        AuthScreenContainer(
            title: title,
            subtitle: Text(subtitle),
            step: step,
            onClose: onClose
        ) {
            VStack(alignment: .leading, spacing: 14) {
                AuthTextField(
                    placeholder: "Password",
                    text: $password,
                    focus: $focus,
                    field: .password,
                    systemImage: "lock",
                    isSecure: true,
                    textContentType: .newPassword,
                    onSubmit: { focus = .confirm }
                )

                AuthTextField(
                    placeholder: "Repeat password",
                    text: $confirm,
                    focus: $focus,
                    field: .confirm,
                    systemImage: "lock.rotation",
                    isSecure: true,
                    textContentType: .newPassword,
                    submitLabel: .continue,
                    onSubmit: submit
                )

                VStack(alignment: .leading, spacing: 8) {
                    AuthRequirementRow(title: "At least 8 characters", isMet: hasValidLength)
                    AuthRequirementRow(title: "Passwords match", isMet: passwordsMatch)
                }
                .padding(.top, 6)
                .padding(.leading, 6)
            }
        } footer: {
            AuthPrimaryButton(title: buttonTitle, action: submit, isEnabled: isValid)
        }
        .task { focus = .password }
    }

    private func submit() {
        guard isValid else { return }
        onNext(password)
    }
}

#Preview {
    CreatePasswordView(onClose: {}, onNext: { _ in })
}
