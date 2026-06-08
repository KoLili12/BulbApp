//
//  ProfileAvatarView.swift
//  BulbApp
//

import SwiftUI

struct ProfileAvatarView: View {
    let text: String
    let backgroundColor: Color
    var size: CGFloat = 77

    var body: some View {
        Text(text)
            .font(.system(size: size * 0.6, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .glossyBackground(color: backgroundColor, cornerRadius: size / 2)
    }
}

#Preview {
    ProfileAvatarView(text: "B", backgroundColor: Color(hex: "CAA2FF"))
        .padding()
        .background(Color.white)
}
