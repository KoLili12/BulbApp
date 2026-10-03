//
//  SpinGameView.swift
//  BulbApp
//

import SwiftUI

struct SpinGameView: View {
    @ObservedObject var deck: ChallengeDeck

    @State private var isSpinning: Bool = false
    @State private var bottleController = BottleController()

    var body: some View {
        ChallengeGameScreen(deck: deck) { _ in
            BottleSceneView(controller: bottleController)
                .ignoresSafeArea()
                .gesture(
                    DragGesture(minimumDistance: 0.01)
                        .onEnded { value in
                            guard !isSpinning else { return }
                            spinBottle(translation: value.translation)
                        }
                )
        }
    }

    private func spinBottle(translation: CGSize) {
        let magnitude = max(abs(translation.width), abs(translation.height))
        let direction: Float = translation.width >= 0 ? 1 : -1
        // Минимум 4 полных оборота, резкий свайп добавляет ещё до трёх.
        let fullSpins = Float.random(in: 4...6)
        let swipeBoost = min(Float(magnitude) / 150, 3)
        let extraAngle = Float.random(in: 0..<(2 * .pi))
        let totalDelta = ((fullSpins + swipeBoost) * 2 * .pi + extraAngle) * direction
        let duration: TimeInterval = 3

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
    SpinGameView(deck: ChallengeDeck(challenges: TouchChallenge.fixed))
}
