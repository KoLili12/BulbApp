//
//  SpinGameView.swift
//  BulbApp
//

import SwiftUI

struct SpinGameView: View {
    let cards: [Card]

    @Environment(\.dismiss) private var dismiss
    @State private var currentCardIndex: Int = 0
    @State private var isSpinning: Bool = false
    @State private var bottleController = BottleController()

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

            BottleSceneView(controller: bottleController)
                .ignoresSafeArea()
                .gesture(
                    DragGesture(minimumDistance: 0.01)
                        .onEnded { value in
                            guard !isSpinning else { return }
                            spinBottle(translation: value.translation)
                        }
                )

            if !isSpinning {
                VStack {
                    Spacer()
                    Text("Swipe to spin")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.bottom, 40)
                }
                .allowsHitTesting(false)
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

    private func spinBottle(translation: CGSize) {
        let magnitude = max(abs(translation.width), abs(translation.height))
        let direction: Float = translation.width >= 0 ? 1 : -1
        let fullSpins = Float.random(in: 5...9)
        let extraAngle = Float.random(in: 0..<(2 * .pi))
        let baseSpin = fullSpins * 2 * .pi + extraAngle
        let velocityBoost = min(Float(magnitude) / 100, 4) * .pi
        let totalDelta = (baseSpin + velocityBoost) * direction * 10
        let duration: TimeInterval = 1.8

        isSpinning = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        bottleController.spin(deltaAngle: totalDelta, duration: duration)

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            isSpinning = false
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}

#Preview {
    SpinGameView(cards: Pack.mockInterviewYourself.cards)
}
