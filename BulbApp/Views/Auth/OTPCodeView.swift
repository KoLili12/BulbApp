//
//  OTPCodeView.swift
//  BulbApp
//

import SwiftUI
import UIKit

struct OTPCodeView: View {
    let email: String
    let onClose: () -> Void
    let onNext: (String) -> Void
    var onResend: () -> Void = {}

    @State private var code: String = ""
    @State private var resendAvailableAt = Date().addingTimeInterval(OTPCodeView.resendCooldown)
    @FocusState private var focus: Bool?
    @Environment(\.authRequestState) private var requestState
    @Environment(\.clearAuthError) private var clearAuthError

    private let length = 6
    /// Бэкенд ограничивает отправку кодов (5 в час) — не даём жать «ещё раз» подряд.
    private static let resendCooldown: TimeInterval = 30

    var body: some View {
        AuthScreenContainer(
            title: "Check your e-mail",
            subtitle: authSubtitle("Enter the 6-digit code we sent to ", highlighting: email),
            step: (1, 3),
            onClose: onClose
        ) {
            VStack(spacing: 28) {
                otpBoxes
                resendRow
            }
        } footer: {
            AuthPrimaryButton(title: "Continue", action: submit, isEnabled: code.count == length)
        }
        .task { focus = true }
        // Ошибка сервера (неверный код) — очищаем поле, чтобы ввести заново.
        .onChange(of: requestState.errorMessage) { _, error in
            if error != nil {
                code = ""
                focus = true
            }
        }
    }

    private func submit() {
        guard code.count == length else { return }
        onNext(code)
    }

    private var otpBoxes: some View {
        ZStack {
            HStack(spacing: 8) {
                ForEach(0..<length, id: \.self) { index in
                    otpBox(at: index)
                }
            }

            // Настоящее поле невидимо и лежит поверх ячеек: так работают
            // вставка и автоподстановка кода из почты.
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($focus, equals: true)
                .foregroundStyle(.clear)
                .tint(.clear)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onChange(of: code) { _, newValue in
                    let filtered = String(newValue.filter(\.isNumber).prefix(length))
                    if filtered != newValue { code = filtered }
                    if !filtered.isEmpty { clearAuthError() }
                    // Код введён целиком — отправляем сразу, без лишнего тапа.
                    if filtered.count == length, !requestState.isLoading {
                        submit()
                    }
                }
        }
        .frame(height: 64)
        .contentShape(Rectangle())
        .onTapGesture { focus = true }
    }

    private func otpBox(at index: Int) -> some View {
        let isActive = focus == true && index == min(code.count, length - 1)
        let shape = RoundedRectangle(cornerRadius: 18)

        return Text(digit(at: index).map(String.init) ?? "")
            .font(.system(size: 28, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.text)
            .contentTransition(.numericText())
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(
                StartOptionBackground(
                    shape: shape,
                    fill: isActive ? Color(red: 239 / 255, green: 239 / 255, blue: 239 / 255) : .backgroundButCateg,
                    glow: isActive ? .soft : nil
                )
            )
            .animation(.easeInOut(duration: 0.15), value: code)
    }

    private func digit(at index: Int) -> Character? {
        guard index < code.count else { return nil }
        return code[code.index(code.startIndex, offsetBy: index)]
    }

    private var resendRow: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = Int(resendAvailableAt.timeIntervalSince(context.date).rounded(.up))

            if remaining > 0 {
                Text("Send a new code in 0:\(String(format: "%02d", remaining))")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.text.opacity(0.45))
                    .monospacedDigit()
                    .frame(maxWidth: .infinity)
            } else {
                AuthLinkRow(prompt: "Didn't get a code?", linkTitle: "Send again") {
                    code = ""
                    resendAvailableAt = Date().addingTimeInterval(Self.resendCooldown)
                    onResend()
                }
            }
        }
    }
}

#Preview {
    OTPCodeView(email: "you@example.com", onClose: {}, onNext: { _ in })
}
