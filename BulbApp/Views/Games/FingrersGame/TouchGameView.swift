//
//  TouchGameView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 19.12.2025.
//

import SwiftUI

struct TouchGameView: View {
    @StateObject private var viewModel = TouchGameViewModel()
    @Environment(\.dismiss) private var dismiss

    private let challenges: [String] = [
        "Dance the Trump dance without music for 30 seconds and then imitate his manner of speaking in the next round.",
        "Do 10 push-ups right now!",
        "Speak in a British accent for the next 3 rounds.",
        "Let the group pick a song and you must dance to it.",
        "Call a friend and sing Happy Birthday to them.",
        "Dance the Trump dance without music for 30 seconds and then imitate his manner of speaking in the next round.",
        "Do 10 push-ups right now!",
        "Speak in a British accent for the next 3 rounds.",
        "Let the group pick a song and you must dance to it.",
        "Call a friend and sing Happy Birthday to them."
    ]

    var body: some View {
        ZStack {
            Color(red: 0.4, green: 0.2, blue: 0.9)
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
                    challengeType: .dare,
                    challenges: challenges
                )
                .ignoresSafeArea()
                Spacer()
            }
        }
    }
}

#Preview {
    TouchGameView()
}
