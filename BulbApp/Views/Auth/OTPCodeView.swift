//
//  OTPCodeView.swift
//  BulbApp
//

import SwiftUI
import UIKit

struct OTPCodeView: View {
    let email: String
    var prefilledCode: String? = nil
    let onClose: () -> Void
    let onNext: (String) -> Void
    var onResend: () -> Void = {}

    @State private var code: String = ""
    @FocusState private var isFocused: Bool

    private let length: Int = 6

    var body: some View {
        AuthScreenContainer(
            title: "Confirm your e-mail",
            subtitle: "Enter the code we sent over e-mail to \(email):",
            onClose: onClose,
            content: {
                VStack(spacing: 32) {
                    otpBoxes
                    resendRow
                }
                .padding(.horizontal, 24)
            },
            bottomButton: {
                AnyView(
                    AuthPrimaryButton(
                        title: "Next",
                        action: { onNext(code) },
                        isEnabled: code.count == length
                    )
                )
            }
        )
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if let prefilled = prefilledCode, code.isEmpty {
                code = String(prefilled.prefix(length))
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                isFocused = true
            }
        }
    }

    private var otpBoxes: some View {
        ZStack {
            HStack(spacing: 8) {
                ForEach(0..<length, id: \.self) { index in
                    otpBox(at: index)
                }
            }
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isFocused)
                .opacity(0.01)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onChange(of: code) { _, newValue in
                    let filtered = newValue.filter { $0.isNumber }
                    code = String(filtered.prefix(length))
                }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 55)
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
    }

    private func otpBox(at index: Int) -> some View {
        let char = digit(at: index)
        return Text(char.map(String.init) ?? "")
            .font(Font.custom("SF Pro", size: 26).weight(.semibold))
            .foregroundColor(.white)
            .frame(width: 45, height: 55)
            .background(Color(hex: "191919"))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(
                        index == code.count
                            ? Color(hex: "8A5ACA")
                            : Color.white.opacity(0.7),
                        lineWidth: 0.5
                    )
            )
    }

    private func digit(at index: Int) -> Character? {
        guard index < code.count else { return nil }
        return code[code.index(code.startIndex, offsetBy: index)]
    }

    private var resendRow: some View {
        HStack(spacing: 4) {
            Text("Didn’t get a code?")
                .foregroundColor(.white)
            Button("Send again") { onResend() }
                .foregroundColor(Color(hex: "8A5ACA"))
        }
        .font(Font.custom("SF Pro", size: 16))
    }
}

#Preview {
    OTPCodeView(email: "vladimireally@gmail.com", onClose: {}, onNext: { _ in })
}
