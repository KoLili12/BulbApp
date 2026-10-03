//
//  TouchGameHeaderView.swift
//  BulbApp
//

import SwiftUI

/// Шапка Touch-игры: Exit, тип челленджа, «+» и текст задания.
struct TouchGameHeaderView: View {
    let challenge: TouchChallenge
    let palette: TouchGamePalette
    let onExit: () -> Void

    static let cornerRadius: CGFloat = 32

    /// В макете (iPhone 393×852, safe area 59) верхний ряд начинается на y = 56 —
    /// на 3 pt выше границы safe area.
    private let topOffset: CGFloat = -3

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            ZStack {
                HStack(spacing: 0) {
                    Button(action: onExit) {
                        HStack(spacing: 3) {
                            Image(systemName: "chevron.backward")
                            Text("Exit")
                        }
                        .font(.system(size: 16))
                        .foregroundStyle(palette.content)
                        .opacity(0.7)
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 0)

                    // Добавление своих челленджей появится вместе с новым бэкендом.
                    Button {} label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16))
                            .foregroundStyle(palette.content)
                            .frame(width: 30, height: 30)
                            .background(palette.controlBackground.opacity(0.8), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)

                ChallengeTypeChip(type: challenge.type, palette: palette)
            }
            .frame(height: 30)

            Text(challenge.text)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(palette.content)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 24)
                .padding(.trailing, 23)
        }
        .padding(.top, topOffset)
        .padding(.bottom, 34.5)
        .background {
            UnevenRoundedRectangle(
                bottomLeadingRadius: Self.cornerRadius,
                bottomTrailingRadius: Self.cornerRadius
            )
            .fill(palette.chrome)
            .ignoresSafeArea(edges: .top)
        }
    }
}

private struct ChallengeTypeChip: View {
    let type: CardType
    let palette: TouchGamePalette

    var body: some View {
        let tint = palette.background(for: type)

        Text(type == .truth ? "truth" : "dare")
            .font(.system(size: 16, weight: .medium))
            .foregroundStyle(palette.content)
            .padding(.horizontal, 20)
            .frame(minWidth: 84, minHeight: 30)
            .background(
                Capsule().fill(
                    palette.chrome
                        .shadow(.inner(color: tint, radius: 2))
                        .shadow(.inner(color: tint.opacity(0.5), radius: 18.75))
                )
            )
    }
}
