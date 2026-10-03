//
//  AuthTextField.swift
//  BulbApp
//

import SwiftUI
import UIKit

/// Поле ввода на «объёмной» подложке, как опции экрана выбора режима.
/// В фокусе подсвечивается мягким фиолетовым свечением; у пароля есть
/// кнопка «показать/скрыть». Фокусом управляет экран через `focus`/`field`.
struct AuthTextField<Field: Hashable>: View {
    let placeholder: String
    @Binding var text: String
    let focus: FocusState<Field?>.Binding
    let field: Field
    var systemImage: String?
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType?
    var submitLabel: SubmitLabel = .next
    var onSubmit: () -> Void = {}

    @State private var isRevealed = false
    @Environment(\.clearAuthError) private var clearAuthError

    private var isFocused: Bool { focus.wrappedValue == field }

    private let shape = RoundedRectangle(cornerRadius: 22)

    var body: some View {
        HStack(spacing: 12) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(isFocused ? Color.startAccent : Color.text.opacity(0.4))
                    .frame(width: 22)
            }

            input
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.text)
                .tint(.startAccent)
                .focused(focus, equals: field)
                .submitLabel(submitLabel)
                .onSubmit(onSubmit)

            if isSecure, !text.isEmpty {
                Button {
                    isRevealed.toggle()
                } label: {
                    Image(systemName: isRevealed ? "eye.slash" : "eye")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.text.opacity(0.4))
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 60)
        .background(
            StartOptionBackground(
                shape: shape,
                fill: isFocused ? Color(red: 239 / 255, green: 239 / 255, blue: 239 / 255) : .backgroundButCateg,
                glow: isFocused ? .soft : nil
            )
        )
        .contentShape(shape)
        .onTapGesture { focus.wrappedValue = field }
        .onChange(of: text) { clearAuthError() }
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }

    @ViewBuilder
    private var input: some View {
        if isSecure && !isRevealed {
            SecureField("", text: $text, prompt: prompt)
                .textContentType(textContentType)
        } else {
            TextField("", text: $text, prompt: prompt)
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
    }

    private var prompt: Text {
        Text(placeholder).foregroundStyle(Color.text.opacity(0.35))
    }
}

/// Строка требования к вводу: серая, пока не выполнено, зелёная с галочкой — когда выполнено.
struct AuthRequirementRow: View {
    let title: String
    let isMet: Bool

    var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: isMet ? "checkmark.circle.fill" : "circle")
                .contentTransition(.symbolEffect(.replace))
        }
        .font(.system(size: 14, weight: .medium))
        .foregroundStyle(isMet ? Color.authSuccess : Color.text.opacity(0.4))
        .animation(.easeInOut(duration: 0.2), value: isMet)
    }
}
