//
//  TestCardView.swift
//  BulbApp
//

import SwiftUI

/// Карточка теста в каталоге, 170 × 267 по макету: обложка, затемнение снизу,
/// название и плашка с примерной длительностью.
struct TestCardView: View {
    static let size = CGSize(width: 170, height: 267)

    let test: TestSummary

    private let shape = RoundedRectangle(cornerRadius: 32)
    /// Высота затемнения снизу (`Shadow` в макете).
    private let shadeHeight: CGFloat = 116

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            cover
            shade

            VStack(alignment: .leading, spacing: 5) {
                Text(test.title)
                    .figmaSFPro(size: 17, weight: .bold)
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let minutes = test.estimatedMinutes {
                    duration(minutes: minutes)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .clipShape(shape)
        .overlay {
            // Объём из макета: светлая и тёмная внутренние тени со смещением вверх-влево.
            ZStack {
                InnerShadowLayer(shape: shape, color: .white.opacity(0.4), x: -1, y: -1.5, blur: 3)
                InnerShadowLayer(shape: shape, color: .black.opacity(0.4), x: -2, y: -2, blur: 4)
            }
        }
        .contentShape(shape)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(test.estimatedMinutes.map { "\(test.title), about \($0) minutes" } ?? test.title)
        .accessibilityAddTraits(.isButton)
    }

    private var cover: some View {
        Color(hex: "D9D9D9")
            .overlay {
                AsyncImage(url: test.imageUrl, transaction: Transaction(animation: .easeOut(duration: 0.2))) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    }
                }
            }
            .clipped()
    }

    /// Градиент 0 → 0.5 → 1 чёрного; в макете под ним ещё размытие фона,
    /// его повторяем размытой копией обложки под той же маской.
    private var shade: some View {
        let mask = LinearGradient(
            stops: [
                .init(color: .black.opacity(0), location: 0),
                .init(color: .black.opacity(0.5), location: 0.42),
                .init(color: .black, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        return ZStack {
            cover
                .blur(radius: 5)
                .frame(height: Self.size.height)
                .frame(height: shadeHeight, alignment: .bottom)
                .clipped()
                .mask(mask)
            mask
        }
        .frame(height: shadeHeight)
        .allowsHitTesting(false)
    }

    /// Плашка «~7 min»: серая полупрозрачная, с иконкой часов.
    /// Показываем, только если сервер прислал число утверждений.
    private func duration(minutes: Int) -> some View {
        HStack(spacing: 2) {
            Image(systemName: "clock")
                .font(.system(size: 13, weight: .semibold))
                .shadow(color: .black.opacity(0.1), radius: 1, x: 1, y: 1)
            Text("~\(minutes) min")
                .figmaSFPro(size: 13, weight: .semibold)
        }
        .foregroundStyle(.white)
        .padding(.vertical, 3)
        .padding(.horizontal, 4)
        .background(Color(hex: "575757").opacity(0.5), in: Capsule())
    }
}

#Preview {
    TestCardView(test: MockTestsService.tests[0])
}
