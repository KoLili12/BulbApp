//
//  TouchGameView.swift
//  BulbApp
//

import SwiftUI

struct TouchGameView: View {
    @ObservedObject var deck: ChallengeDeck

    @StateObject private var viewModel = TouchGameViewModel()

    var body: some View {
        ChallengeGameScreen(deck: deck) { context in
            GooeyCirclesLayer(
                circles: viewModel.circles,
                anchors: gooeyAnchors(in: context),
                color: context.palette.chrome
            )
            .ignoresSafeArea()

            // Слои на весь экран: их локальные координаты совпадают с экранными,
            // в которых приходят касания и меряются кадры шапки и кнопки.
            MultitouchView(viewModel: viewModel, safeAreaTop: 0)
                .ignoresSafeArea()

            if viewModel.countdown > 0 {
                Text("\(viewModel.countdown)")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundStyle(context.palette.chrome.opacity(0.6))
                    .allowsHitTesting(false)
            }
        }
    }

    /// Фигуры, к которым прилипают круги. Раскрытое фото не участвует:
    /// его рамка меняется анимированно, а якорь прыгнул бы сразу в конечный размер.
    private func gooeyAnchors(in context: ChallengeGameContext) -> [GooeyAnchor] {
        var anchors: [GooeyAnchor] = []

        if context.headerFrame != .zero {
            // Шапка уходит под статус-бар — продлеваем якорь за верх экрана.
            var rect = context.headerFrame
            rect.size.height += rect.minY + TouchGameHeaderView.cornerRadius
            rect.origin.y = -TouchGameHeaderView.cornerRadius
            anchors.append(GooeyAnchor(rect: rect, cornerRadius: TouchGameHeaderView.cornerRadius))
        }

        let attachmentFrame = context.attachmentFrame
        if attachmentFrame != .zero, !context.isPhotoExpanded {
            anchors.append(GooeyAnchor(rect: attachmentFrame, cornerRadius: attachmentFrame.height / 2))
        }

        return anchors
    }
}

/// Цвета Touch-игры из макета: в светлой теме шапка и круги белые, в тёмной — чёрные.
struct TouchGamePalette {
    let colorScheme: ColorScheme

    private var isDark: Bool { colorScheme == .dark }

    var chrome: Color { isDark ? .black : .white }
    var content: Color { isDark ? .white : .black }
    /// Подложка круглой кнопки «+».
    var controlBackground: Color { isDark ? Color(hex: "2C2C2E") : Color(hex: "F7F7F7") }
    var accent: Color { Color(hex: "8A5ACA") }

    func background(for type: CardType) -> Color {
        switch type {
        case .truth: Color(hex: "B6DA56")
        case .dare: Color(hex: "8A5ACA")
        }
    }
}

#Preview("Light") {
    TouchGameView(deck: ChallengeDeck(challenges: TouchChallenge.fixed))
}

#Preview("Dark") {
    TouchGameView(deck: ChallengeDeck(challenges: TouchChallenge.fixed))
        .preferredColorScheme(.dark)
}
