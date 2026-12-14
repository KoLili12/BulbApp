//
//  TouchSpinView.swift
//  BulbApp
//

import SwiftUI

/// Плитки выбора игры: Touch (палец) и Spin (бутылочка).
struct TouchSpinView: View {
    @Binding var selectedOption: SelectedSpinTouch

    var body: some View {
        HStack(spacing: 13) {
            tile(.touch) { scale in
                // Тень под пальцем и сам палец — обрезки исходников из макета
                // на плитке 160pt.
                ZStack(alignment: .topLeading) {
                    CroppedImage(
                        image: .startHandShadow,
                        frame: CGSize(width: 29, height: 8),
                        imageRect: CGRect(x: -22, y: -50.23, width: 75, height: 70.45)
                    )
                    .offset(x: 48, y: 105)

                    CroppedImage(
                        image: .startHand,
                        frame: CGSize(width: 101, height: 76),
                        imageRect: CGRect(x: -41, y: -14, width: 141.58, height: 133)
                    )
                    .offset(x: 59, y: 24)
                }
                .frame(width: 160, height: 160, alignment: .topLeading)
                .scaleEffect(scale, anchor: .topLeading)
            }

            tile(.spin) { scale in
                Image(.startBottle)
                    .resizable()
                    .frame(width: 146.977 * scale, height: 138.069 * scale)
                    .rotationEffect(.degrees(-7.43))
                    .position(x: 75.45 * scale, y: 79.95 * scale)
            }
        }
    }

    private func tile<Art: View>(
        _ option: SelectedSpinTouch,
        @ViewBuilder art: @escaping (_ scale: CGFloat) -> Art
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: 32)

        return Button {
            selectedOption = option
        } label: {
            StartOptionBackground(
                shape: shape,
                glow: selectedOption == option ? .strong : nil
            )
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                // Позиции картинок и подписи сняты с плитки 160pt —
                // масштабируем под фактическую ширину.
                GeometryReader { proxy in
                    let scale = proxy.size.width / 160

                    art(scale)

                    Text(option.rawValue)
                        .figmaSFPro(size: 18, weight: .medium)
                        .foregroundStyle(Color.text)
                        .frame(width: proxy.size.width)
                        // Центры подписей в макете: Touch — 79.5pt, Spin — 80.5pt.
                        .offset(x: (option == .touch ? -0.5 : 0.5) * scale, y: 125 * scale)
                }
                .allowsHitTesting(false)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}

enum SelectedSpinTouch: String, Identifiable {
    case spin = "Spin"
    case touch = "Touch"

    var id: String { rawValue }
}

#Preview {
    @Previewable @State var option: SelectedSpinTouch = .touch
    TouchSpinView(selectedOption: $option)
        .padding(30)
}
