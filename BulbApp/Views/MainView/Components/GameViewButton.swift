//
//  GameViewButton.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.04.2026.
//

import SwiftUI


struct GameViewButton: View {
    let title: String
    let image: ImageResource
    let action: () -> Void

    var imageOffset: CGSize
    var imageRotation: Double
    var imageSize: CGSize
    var isComingSoon: Bool = false

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topLeading) {
                Color(red: 0.94, green: 0.94, blue: 0.94)

                GeometryReader { _ in
                    Image(image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: imageSize.width, height: imageSize.height)
                        .rotationEffect(Angle(degrees: imageRotation))
                        .offset(x: imageOffset.width, y: imageOffset.height)

                }
                // Внутренняя тень сверху
                VStack {
                    LinearGradient(
                        colors: [
                            Color.white.opacity(1),
                            Color(red: 0.94, green: 0.94, blue: 0.94).opacity(1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(width: .infinity ,height: 20)

                    Spacer()
                }
                .clipShape(RoundedRectangle(cornerRadius: 28))
                .allowsHitTesting(false)


                RoundedRectangle(cornerRadius: 28)
                    .stroke(Color.black.opacity(0.5), lineWidth: 0.5)
                    .blur(radius: 1.4)
                    .offset(x: 0, y: -3) // сдвиг вправо-вниз
                    .mask(RoundedRectangle(cornerRadius: 28))
                    .foregroundStyle(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 28))
                    .mask(
                        LinearGradient(
                                colors: [
                                    Color.black.opacity(0),
                                    Color(red: 0.94, green: 0.94, blue: 0.94)
                                ],
                                startPoint: .top,
                                endPoint: .center
                            )
                    )

                Text(title)
                    .font(.system(size: 18, weight: .medium, design: .default))
                    .foregroundColor(.black)
                    .padding(.top, 16)
                    .padding(.horizontal, 12)

                if isComingSoon {
                    GeometryReader { proxy in
                        ComingSoonRibbon()
                            .position(x: proxy.size.width - 22, y: 22)
                    }
                    .allowsHitTesting(false)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .aspectRatio(170.0 / 145.0, contentMode: .fit)
            // .shadow(color: Color.black.opacity(0.1), radius: 2)
        }
    }
}

private struct ComingSoonRibbon: View {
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
        imageOffset: .init(width: 29, height: 35),
        imageRotation: -10.32,
        imageSize: .init(width: 158, height: 107)
    )
        .frame(width: 170, height: 145)
}
