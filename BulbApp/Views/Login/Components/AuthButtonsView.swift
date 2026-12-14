//
//  AuthButtonsView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.03.2026.
//

import SwiftUI

// MARK: - Auth Buttons

/// Белая плашка внизу стартового экрана с кнопкой входа по e-mail.
struct AuthButtonsView: View {
    let onEmail: () -> Void

    private let shape = UnevenRoundedRectangle(
        topLeadingRadius: LoginConstants.Layout.authBlockRadius,
        topTrailingRadius: LoginConstants.Layout.authBlockRadius
    )

    var body: some View {
        AuthButton(title: "Continue with Email", action: onEmail)
            .padding(.horizontal, LoginConstants.Layout.buttonPadding)
            .padding(.top, LoginConstants.Layout.buttonPadding)
            .padding(.bottom, 44)
            .background(
                shape
                    .fill(Color.backMain)
                    .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: -2)
                    .ignoresSafeArea(edges: .bottom)
            )
    }
}
