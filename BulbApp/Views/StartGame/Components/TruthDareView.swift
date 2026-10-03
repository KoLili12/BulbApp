//
//  TruthDareView.swift
//  BulbApp
//

import SwiftUI

/// Блок Truth / Dare: строки выбираются независимо, можно обе сразу.
struct TruthDareView: View {
    @Binding var selectedTypes: Set<CardType>

    private let cornerRadius: CGFloat = 32
    private let rowHeight: CGFloat = 80

    private var blockShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Отступы иконок и подписей сняты с макета (у строк они разные).
            row(
                type: .truth,
                title: "Truth",
                shape: UnevenRoundedRectangle(
                    topLeadingRadius: cornerRadius,
                    topTrailingRadius: cornerRadius
                ),
                iconTop: 15,
                textOrigin: CGPoint(x: 117, y: 30)
            ) {
                CroppedImage(
                    image: .startLips,
                    frame: CGSize(width: 76, height: 52),
                    imageRect: CGRect(x: -65.44, y: -71.17, width: 206.89, height: 195.40)
                )
            }
            .overlay(alignment: .bottom) {
                // В макете линия сразу под строкой Truth, а не внутри неё.
                Rectangle()
                    .fill(.black.opacity(0.5))
                    .frame(height: 0.5)
                    .offset(y: 0.5)
            }

            row(
                type: .dare,
                title: "Dare",
                shape: UnevenRoundedRectangle(
                    bottomLeadingRadius: cornerRadius,
                    bottomTrailingRadius: cornerRadius
                ),
                iconTop: 12,
                textOrigin: CGPoint(x: 120, y: 28)
            ) {
                CroppedImage(
                    image: .startEye,
                    frame: CGSize(width: 76, height: 56),
                    imageRect: CGRect(x: -58.07, y: -61.28, width: 192.14, height: 180.68)
                )
            }
        }
        // «Объём» у всего блока: в макете на стыке строк только линия, без теней.
        // Свечение выбранной строки рисуется в самой строке — поверх него.
        .background(
            blockShape
                .fill(Color.backgroundButCateg)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                .glossyInnerShadows(blockShape)
        )
    }

    private func row<S: InsettableShape, Icon: View>(
        type: CardType,
        title: String,
        shape: S,
        iconTop: CGFloat,
        textOrigin: CGPoint,
        @ViewBuilder icon: () -> Icon
    ) -> some View {
        Button {
            if selectedTypes.contains(type) {
                selectedTypes.remove(type)
            } else {
                selectedTypes.insert(type)
            }
        } label: {
            ZStack(alignment: .topLeading) {
                Color.clear

                icon()
                    .offset(x: 19, y: iconTop)

                Text(title)
                    .figmaSFPro(size: 18, weight: .medium)
                    .foregroundStyle(Color.text)
                    .offset(x: textOrigin.x, y: textOrigin.y)
            }
            .frame(maxWidth: .infinity)
            .frame(height: rowHeight)
            .background {
                if selectedTypes.contains(type) {
                    StartOptionGlowLayer(shape: shape, glow: .soft)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: selectedTypes)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}

/// Картинка, обрезанная рамкой как в Figma: `imageRect` — положение
/// и размер исходника относительно рамки размером `frame`.
struct CroppedImage: View {
    let image: ImageResource
    let frame: CGSize
    let imageRect: CGRect

    var body: some View {
        Image(image)
            .resizable()
            .frame(width: imageRect.width, height: imageRect.height)
            .offset(x: imageRect.minX, y: imageRect.minY)
            .frame(width: frame.width, height: frame.height, alignment: .topLeading)
            .clipped()
    }
}

#Preview {
    @Previewable @State var selected: Set<CardType> = [.truth]
    TruthDareView(selectedTypes: $selected)
        .padding(30)
}
