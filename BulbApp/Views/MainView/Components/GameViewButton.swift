//
//  GameViewButton.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.04.2026.
//

import SwiftUI

/// Карточка категории на главной: заголовок в левом верхнем углу
/// и картинка, обрезанная по скруглению карточки.
struct GameViewButton: View {
    let title: String
    let image: ImageResource
    let action: () -> Void

    /// Смещение картинки от центра карточки — как в макете.
    var imageOffset: CGSize
    var imageRotation: Double
    var imageSize: CGSize
    /// Отражение по горизонтали (в макете так развёрнута шляпа в Confess).
    var imageMirrored: Bool = false
    var isComingSoon: Bool = false

    private let cornerRadius: CGFloat = 32
    private var shape: RoundedRectangle {
        // В Figma скругление круговое, не squircle — иначе края расходятся.
        RoundedRectangle(cornerRadius: cornerRadius)
    }

    var body: some View {
        Button(action: action) {
            // Размер карточки задаёт подложка: картинка лежит в overlay,
            // чтобы её габариты не влияли на высоту ячейки в сетке.
            Color.backgroundButCateg
                .aspectRatio(170.0 / 145.0, contentMode: .fit)
                .overlay {
                    GeometryReader { proxy in
                        // Размеры сняты с карточки 170pt из макета — масштабируем
                        // их под фактическую ширину, чтобы композиция не ехала.
                        let scale = proxy.size.width / 170

                        Image(image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: imageSize.width * scale, height: imageSize.height * scale)
                            .scaleEffect(x: imageMirrored ? -1 : 1, y: 1)
                            .rotationEffect(.degrees(imageRotation))
                            .offset(x: imageOffset.width * scale, y: imageOffset.height * scale)
                            .frame(width: proxy.size.width, height: proxy.size.height)
                    }
                }
                .clipShape(shape)
                // Внешняя тень до оверлеев: иначе SwiftUI подмешивает её
                // под полупрозрачные внутренние тени и верх карточки темнеет.
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                .overlay(alignment: .topLeading) {
                    Text(title)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Color.text)
                        .multilineTextAlignment(.leading)
                        .padding(18)
                }
                .overlay(innerShadows)
                .overlay(alignment: .topTrailing) {
                    if isComingSoon {
                        ComingSoonRibbon()
                            .offset(x: -22, y: 22)
                            .allowsHitTesting(false)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    /// Внутренние тени из макета: inset 0 3 4 rgba(255,255,255,0.4)
    /// и inset 0 -3 4 rgba(0,0,0,0.25). Тень идёт по контуру фигуры,
    /// поэтому в скруглениях она заворачивает вверх, как в Figma.
    private var innerShadows: some View {
        ZStack {
            innerShadow(color: .white.opacity(0.4), offsetY: 3, blur: 2)

            // Тёмная тень чуть подтекает под верхнюю кромку, а в макете там
            // чистая светлая полоса — гасим её на первых 8pt.
            innerShadow(color: .black.opacity(0.25), offsetY: -3, blur: 2)
                .mask(
                    VStack(spacing: 0) {
                        LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                            .frame(height: 14)
                        Color.black
                    }
                )
        }
        .allowsHitTesting(false)
    }

    /// Внутренняя тень строится как в графических редакторах: берём область
    /// снаружи фигуры, сдвигаем на `offsetY`, размываем и обрезаем по фигуре.
    /// Размытие затекает внутрь по всему контуру, поэтому тень есть и по бокам.
    private func innerShadow(color: Color, offsetY: CGFloat, blur: CGFloat) -> some View {
        shape
            .fill(color)
            .mask {
                ZStack {
                    Rectangle()
                        .fill(.black)
                        .padding(-24)
                    shape
                        .fill(.black)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
                .offset(y: offsetY)
                .blur(radius: blur)
            }
            .clipShape(shape)
    }
}

struct ComingSoonRibbon: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "FF8A3D"), Color(hex: "FF3D6E")],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: 110, height: 20)
            .overlay(
                Rectangle()
                    .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                    .frame(width: 110, height: 20)
            )

            Text("SOON")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .kerning(1.5)
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.25), radius: 1, x: 0, y: 1)
        }
        .rotationEffect(.degrees(45))
        .shadow(color: .black.opacity(0.25), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    GameViewButton(
        title: "Truth or Dare",
        image: .lips,
        action: {},
        imageOffset: .init(width: 33.25, height: 37.4),
        imageRotation: -10.32,
        imageSize: .init(width: 150.58, height: 102.48)
    )
    .frame(width: 170, height: 145)
}
