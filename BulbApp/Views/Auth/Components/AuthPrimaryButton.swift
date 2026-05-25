//
//  AuthPrimaryButton.swift
//  BulbApp
//

import SwiftUI

struct AuthPrimaryButton: View {
    let title: String
    let action: () -> Void
    var isEnabled: Bool = true

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Font.custom("SF Pro", size: 19).weight(.semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .glossyBackground(color: Color(hex: "8A5ACA"), cornerRadius: 28.5)
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
    }
}
