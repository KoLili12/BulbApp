//
//  TouchGameView.swift
//  BulbApp
//

import SwiftUI

struct TouchGameView: View {
    let cards: [Card]

    @StateObject private var viewModel = TouchGameViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var currentCardIndex: Int = 0

    private var currentCardType: CardType? {
        guard cards.indices.contains(currentCardIndex) else { return nil }
        return cards[currentCardIndex].type
    }

    private var backgroundColor: Color {
        switch currentCardType {
        case .truth: return Color(red: 0.52, green: 0.77, blue: 0)
        case .dare: return Color(red: 0.4, green: 0.2, blue: 0.9)
        case nil: return Color(red: 0.4, green: 0.2, blue: 0.9)
        }
    }

    var body: some View {
        ZStack {
            backgroundColor
                .animation(.easeInOut(duration: 0.3), value: currentCardType)
                .ignoresSafeArea()

            ForEach(viewModel.circles) { circle in
                CircleView(
                    circle: circle,
                    isWinner: viewModel.winnerId == circle.id
                )
                .animation(.easeInOut, value: circle.position)
                .position(circle.position)
            }

            if viewModel.countdown > 0 {
                Text("\(viewModel.countdown)")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(.white.opacity(0.5))
            }

            GeometryReader { geo in
                MultitouchView(
                    viewModel: viewModel,
                    safeAreaTop: geo.safeAreaInsets.top
                )
                .frame(width: geo.size.width, height: geo.size.height)
            }

            VStack {
                TopChallengesCardView(
                    onExit: { dismiss() },
                    cards: cards,
                    currentIndex: $currentCardIndex
                )
                .ignoresSafeArea()
                Spacer()
            }
        }
    }
}

#Preview {
    TouchGameView(cards: Pack.mockInterviewYourself.cards)
}
