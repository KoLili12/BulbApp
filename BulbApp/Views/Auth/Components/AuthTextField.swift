//
//  AuthTextField.swift
//  BulbApp
//

import SwiftUI
import UIKit

struct AuthTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil
    var autocapitalization: TextInputAutocapitalization = .never

    var body: some View {
        Group {
            if isSecure {
                SecureField("", text: $text, prompt: prompt)
            } else {
                TextField("", text: $text, prompt: prompt)
                    .keyboardType(keyboardType)
                    .textContentType(textContentType)
                    .textInputAutocapitalization(autocapitalization)
                    .autocorrectionDisabled()
            }
        }
        .font(Font.custom("SF Pro", size: 18).weight(.semibold))
        .foregroundColor(.white)
        .tint(Color(hex: "8A5ACA"))
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(Color(hex: "191919"))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.7), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.25), radius: 2, x: 2, y: 2)
    }

    private var prompt: Text {
        Text(placeholder)
            .font(Font.custom("SF Pro", size: 18).weight(.semibold))
            .foregroundColor(.white.opacity(0.7))
    }
}
