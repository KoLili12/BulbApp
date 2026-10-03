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
    @FocusState private var focus: Bool?

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespaces)
    }

    private var isValid: Bool {
        trimmedEmail.isPlausibleEmail
    }

    var body: some View {
        AuthScreenContainer(
            title: "What's your e-mail?",
            subtitle: Text("We'll send a 6-digit code to confirm it's you."),
            showsBack: false,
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
            VStack(spacing: 18) {
                AuthPrimaryButton(title: "Continue", action: submit, isEnabled: isValid)
                AuthLinkRow(prompt: "Already have an account?", linkTitle: "Log in") {
                    onLogIn(trimmedEmail)
                }
            }
        }
        .task { focus = true }
    }

    private func submit() {
        guard isValid else { return }
        onNext(trimmedEmail)
    }
}

extension String {
    /// Грубая проверка на клиенте: точная — на бэкенде.
    var isPlausibleEmail: Bool {
        let parts = split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".")
            && !parts[1].hasSuffix(".") && !contains(" ")
    }
}

#Preview {
    EmailEntryView(onClose: {}, onNext: { _ in })
}
