//
//  ProfileAvatarView.swift
//  BulbApp
//

import SwiftUI

struct ProfileAvatarView: View {
    let emoji: String
    let backgroundColor: Color
    var size: CGFloat = 77

    var body: some View {
        Text(emoji)
            .font(.system(size: size * 0.6, weight: .bold))
            .frame(width: size, height: size)
            .glossyBackground(color: backgroundColor, cornerRadius: size / 2)
    }
}

#Preview {
    ProfileAvatarView(emoji: "🦄", backgroundColor: Color(hex: "CAA2FF"))
        .padding()
        .background(Color.white)
}
