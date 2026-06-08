//
//  ProfileContentCard.swift
//  BulbApp
//

import SwiftUI

struct ProfileContentCard: View {
    let title: String
    let imageName: String
    var imageSize: CGSize = .init(width: 155, height: 155)
    var imageOffset: CGSize = .zero
    var imageRotation: Double = 0
    var showsComingSoon: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topLeading) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: imageSize.width, height: imageSize.height)
                    .rotationEffect(.degrees(imageRotation))
                    .offset(imageOffset)

                Text(title)
                    .font(Font.custom("SF Pro", size: 16).weight(.medium))
                    .foregroundColor(.black)
                    .padding(.leading, 18)
                    .padding(.top, 18)
                if showsComingSoon {
                    GeometryReader { proxy in
                        ComingSoonRibbon()
                            .position(x: proxy.size.width - 22, y: 22)
                    }
                    .allowsHitTesting(false)
                }
            }
            .frame(width: 157, height: 157)
            .glossyBackground(color: Color(hex: "EFEFEF"), cornerRadius: 32)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack(spacing: 16) {
        ProfileContentCard(
            title: "Favorites",
            imageName: "heart",
            imageOffset: .init(width: 10, height: 30),
            imageRotation: 13.56,
            action: {}
        )
        ProfileContentCard(
            title: "My packs",
            imageName: "cards",
            imageOffset: .init(width: 20, height: 40),
            showsComingSoon: false,
            action: {}
        )
    }
    .padding()
    .background(Color.white)
}
