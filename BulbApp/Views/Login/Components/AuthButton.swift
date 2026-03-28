//
//  AuthButton.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.03.2026.
//

import SwiftUI

struct AuthButton: View {
    enum Style { case dark, accent }

    let title: String
    var icon: String? = nil
    var style: Style = .dark
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(icon)
                        .resizable()
                        .frame(width: 12, height: 12)
                }
                Text(title)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(style == .dark ? .white : .black)
            }
            .frame(maxWidth: .infinity)
            .frame(height: LoginConstants.Layout.buttonHeight)
            .background(
                style == .dark
                    ? Color(red: 0.16, green: 0.16, blue: 0.16)
                    : Color(red: 0.68, green: 0.86, blue: 0.2)
            )
            .clipShape(RoundedRectangle(cornerRadius: LoginConstants.Layout.cornerRadius))
        }
    }
}
