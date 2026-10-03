//
//  InnerShadow.swift
//  BulbApp
//

import SwiftUI

/// Внутренняя тень в духе Figma (`inset x y blur spread color`): берём область
/// снаружи фигуры, сдвигаем, размываем и обрезаем по фигуре — тень затекает
/// внутрь по всему контуру. `spread` сужает «дырку», делая тень гуще.
struct InnerShadowLayer<S: InsettableShape>: View {
    let shape: S
    let color: Color
    var x: CGFloat = 0
    var y: CGFloat = 0
    var blur: CGFloat
    var spread: CGFloat = 0

    /// Насколько внешняя область выходит за фигуру, чтобы размытие не упёрлось в край.
    private var outerPadding: CGFloat {
        let reach: CGFloat = blur * 2 + spread + abs(x) + abs(y)
        return reach + 8
    }

    var body: some View {
        shape
            .fill(color)
            .mask {
                ZStack {
                    Rectangle()
                        .fill(.black)
                        .padding(-outerPadding)
                    shape
                        .inset(by: spread)
                        .fill(.black)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
                .offset(x: x, y: y)
                // В CSS/Figma blur — это диаметр размытия, в SwiftUI — радиус.
                .blur(radius: blur / 2)
            }
            .clipShape(shape)
            .allowsHitTesting(false)
    }
}

extension View {
    /// Стандартный «объём» карточек из макета: inset 0 ±d 4 светлый сверху,
    /// тёмный снизу (`main_effect` — d = 3, `final` — d = 4).
    func glossyInnerShadows<S: InsettableShape>(_ shape: S, depth: CGFloat = 3) -> some View {
        overlay {
            // Порядок как в Figma: тёмная тень снизу лежит поверх светлой.
            ZStack {
                InnerShadowLayer(shape: shape, color: .white.opacity(0.4), y: depth, blur: 4)
                InnerShadowLayer(shape: shape, color: .black.opacity(0.25), y: -depth, blur: 4)
            }
        }
    }
}
