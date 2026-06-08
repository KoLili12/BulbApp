//
//  HomeHeaderView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.04.2026.
//

import SwiftUI

struct HomeHeaderView: View {
    let title: String
    let avatarText: String
    var onAvatarTap: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 32, weight: .bold))

            Spacer()

            Button(action: onAvatarTap) {
                Text(avatarText)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .glossyBackground(color: Color(hex: "CAA2FF"), cornerRadius: 22)
                    .overlay(Circle().stroke(.ultraThinMaterial, lineWidth: 1))
            }
        }
    }
}
