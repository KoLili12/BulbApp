//
//  NicknameView.swift
//  BulbApp
//

import SwiftUI

struct NicknameView: View {
    let onClose: () -> Void
    let onComplete: (String) -> Void

    @State private var nickname: String = ""
    @FocusState private var focus: Bool?

    private var sanitized: String {
        nickname.trimmingCharacters(in: CharacterSet(charactersIn: "@ "))
    }

    /// Как проверяет бэкенд: 3–32 латинские буквы или цифры.
    private var hasValidLength: Bool {
        AuthLimits.usernameLength.contains(sanitized.count)
    }

    private var hasValidCharacters: Bool {
        !sanitized.isEmpty && sanitized.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber) }
    }

    private var isValid: Bool { hasValidLength && hasValidCharacters }

    var body: some View {
        AuthScreenContainer(
            title: "Pick a nickname",
            subtitle: Text("This is how other players will see you."),
            step: (3, 3),
            onClose: onClose
        ) {
            VStack(alignment: .leading, spacing: 14) {
                AuthTextField(
                    placeholder: "nickname",
                    text: $nickname,
                    focus: $focus,
                    field: true,
                    systemImage: "at",
                    textContentType: .username,
                    submitLabel: .done,
                    onSubmit: submit
                )

                VStack(alignment: .leading, spacing: 8) {
                    AuthRequirementRow(title: "3–32 characters", isMet: hasValidLength)
                    AuthRequirementRow(title: "Only latin letters and digits", isMet: hasValidCharacters)
                }
                .padding(.top, 6)
                .padding(.leading, 6)
            }
        } footer: {
            AuthPrimaryButton(title: "Let's play", action: submit, isEnabled: isValid)
        }
        .task { focus = true }
    }

    private func submit() {
        guard isValid else { return }
        onComplete(sanitized)
    }
}

#Preview {
    NicknameView(onClose: {}, onComplete: { _ in })
}
