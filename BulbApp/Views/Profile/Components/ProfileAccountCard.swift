//
//  ProfileAccountCard.swift
//  BulbApp
//

import SwiftUI

struct ProfileAccountCard: View {
    let email: String
    let onResetPassword: () -> Void
    let onLogout: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "envelope")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                Text("Email")
                    .font(Font.custom("SF Pro", size: 15).weight(.medium))
                    .foregroundColor(.black)
                Spacer()
                Text(email)
                    .font(Font.custom("SF Pro", size: 15).weight(.medium))
                    .foregroundColor(.black)
            }
            .padding(.horizontal, 20)
            .frame(height: 55)

            Divider()
                .background(Color(red: 172/255, green: 172/255, blue: 172/255).opacity(0.5))

            Button(action: onResetPassword) {
                HStack(spacing: 8) {
                    Image(systemName: "key")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                    Text("Reset password")
                        .font(Font.custom("SF Pro", size: 15).weight(.medium))
                        .foregroundColor(.black)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .frame(height: 55)
                .contentShape(Rectangle())
            }

            Divider()
                .background(Color(red: 172/255, green: 172/255, blue: 172/255).opacity(0.5))

            Button(action: onLogout) {
                HStack(spacing: 8) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                    Text("Log out")
                        .font(Font.custom("SF Pro", size: 15).weight(.medium))
                        .foregroundColor(.black)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .frame(height: 55)
                .contentShape(Rectangle())
            }
        }
        .glossyBackground(color: Color(hex: "EFEFEF"), cornerRadius: 18)
    }
}

#Preview {
    ProfileAccountCard(
        email: "vladimireally@gmail.com",
        onResetPassword: {},
        onLogout: {}
    )
    .padding()
    .background(Color.white)
}
