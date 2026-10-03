//
//  ProfileAvatarView.swift
//  BulbApp
//

import SwiftUI

/// Аватар: цветной круг с иконкой, внутренние тени и мягкая тень как в макете.
struct ProfileAvatarView: View {
    let avatar: Avatar
    var size: CGFloat = 82

    /// В макете иконка занимает 56 из 82 пунктов круга.
    private var iconSize: CGFloat { size * 56 / 82 }
    private var shadowOffset: CGFloat { size * 4 / 82 }

    var body: some View {
        Circle()
            .fill(avatar.color.color)
            .frame(width: size, height: size)
            .overlay {
                Image(avatar.icon.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
            }
            .overlay {
                // Внутренние тени: светлая сверху, тёмная снизу.
                Circle()
                    .stroke(Color.white.opacity(0.4), lineWidth: shadowOffset * 2)
                    .blur(radius: shadowOffset)
                    .offset(y: shadowOffset)
                    .mask(Circle())

                Circle()
                    .stroke(Color.black.opacity(0.25), lineWidth: shadowOffset * 2)
                    .blur(radius: shadowOffset)
                    .offset(y: -shadowOffset)
                    .mask(Circle())
            }
            .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
    }
}

#Preview {
    HStack(spacing: 16) {
        ProfileAvatarView(avatar: Avatar(icon: .alien, color: .lilac))
        ProfileAvatarView(avatar: Avatar(icon: .daisy, color: .green), size: 40)
    }
    .padding()
    .background(Color.white)
}
