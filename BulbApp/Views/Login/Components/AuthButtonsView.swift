//
//  AuthButtonsView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.03.2026.
//

import SwiftUI
import AuthenticationServices

// MARK: - Auth Buttons

struct AuthButtonsView: View {
    let onApple: () -> Void
    let onGoogle: () -> Void
    let onEmail: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            SignInWithAppleButton(.continue) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { _ in
                onApple()
            }
            .signInWithAppleButtonStyle(.whiteOutline)
            .frame(height: LoginConstants.Layout.buttonHeight)
            .clipShape(RoundedRectangle(cornerRadius: LoginConstants.Layout.cornerRadius))
            .disabled(true)
            .opacity(0.35)

            AuthButton(title: "Continue with Google", icon: "google.logo") {
                onGoogle()
            }
            .disabled(true)
            .opacity(0.35)

            AuthButton(title: "Continue with Email", style: .accent) {
                onEmail()
            }
        }
        .padding(LoginConstants.Layout.buttonPadding)
        .background(.black)
        .clipShape(RoundedRectangle(cornerRadius: 36))
    }
}
