//
//  AuthScreenContainer.swift
//  BulbApp
//

import SwiftUI

struct AuthScreenContainer<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    let onClose: () -> Void
    @ViewBuilder var content: () -> Content
    var bottomButton: () -> AnyView

    var body: some View {
        ZStack {
            Color(hex: "ADDC32").ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white.opacity(0.7))
                            .frame(width: 30, height: 30)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 28)

                VStack(spacing: 16) {
                    Text(title)
                        .font(Font.custom("SF Pro", size: 26).weight(.semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    if let subtitle {
                        Text(subtitle)
                            .font(Font.custom("SF Pro", size: 18))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                }
                .padding(.top, 38)

                content()
                    .padding(.top, 28)

                Spacer()

                bottomButton()
                    .padding(.horizontal, 19)
                    .padding(.bottom, 28)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                Color(hex: "121212")
                    .clipShape(RoundedRectangle(cornerRadius: 36))
                    .ignoresSafeArea(edges: .bottom)
            )
            .padding(.top, 18)
        }
    }
}
