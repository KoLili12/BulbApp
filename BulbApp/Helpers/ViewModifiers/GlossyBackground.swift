//
//  GlossyBackground.swift
//  BulbApp
//

import SwiftUI

struct GlossyBackgroundModifier: ViewModifier {
    let color: Color
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    color
                    RoundedRectangle(cornerRadius: cornerRadius - 3)
                        .stroke(Color.black.opacity(0.4), lineWidth: 1)
                        .blur(radius: 2)
                        .offset(x: -2, y: -1)
                        .mask(RoundedRectangle(cornerRadius: cornerRadius))
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: .black.opacity(0.4), radius: 3, x: 2, y: 4)
    }
}

extension View {
    func glossyBackground(color: Color, cornerRadius: CGFloat = 28) -> some View {
        modifier(GlossyBackgroundModifier(color: color, cornerRadius: cornerRadius))
    }
}
