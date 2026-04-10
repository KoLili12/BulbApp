//
//  HomeHeaderView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.04.2026.
//

import SwiftUI

struct HomeHeaderView: View {
    let title: String
    let avatarImage: ImageResource
    var onAvatarTap: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 32, weight: .bold))

            Spacer()

            Button(action: onAvatarTap) {
                Image(avatarImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.ultraThinMaterial, lineWidth: 1))
            }
        }
    }
}
