//
//  ChallengeGameScreen.swift
//  BulbApp
//

import SwiftUI

/// Общий каркас игр Touch и Spin: фон по типу челленджа, шапка с заданием
/// (свайп — следующий/предыдущий челлендж) и таймер или фото внизу.
/// Сама механика игры передаётся слоем `gameLayer` и лежит под шапкой.
struct ChallengeGameScreen<GameLayer: View>: View {
    @ObservedObject var deck: ChallengeDeck
    @ViewBuilder let gameLayer: (ChallengeGameContext) -> GameLayer

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var isPhotoExpanded = false
    @State private var headerFrame: CGRect = .zero
    @State private var attachmentFrame: CGRect = .zero

    private var palette: TouchGamePalette {
        TouchGamePalette(colorScheme: colorScheme)
    }

    private var currentChallenge: TouchChallenge? {
        deck.currentChallenge
    }

    var body: some View {
        ZStack {
            palette.background(for: currentChallenge?.type ?? .dare)
                .animation(.easeInOut(duration: 0.3), value: currentChallenge?.type)
                .ignoresSafeArea()

            gameLayer(
                ChallengeGameContext(
                    palette: palette,
                    headerFrame: headerFrame,
                    attachmentFrame: attachmentFrame,
                    isPhotoExpanded: isPhotoExpanded
                )
            )

            if let challenge = currentChallenge {
                VStack(spacing: 0) {
                    TouchGameHeaderView(challenge: challenge, palette: palette) {
                        dismiss()
                    }
                    .gesture(swipeBetweenChallenges)
                    .onGeometryChange(for: CGRect.self) {
                        $0.frame(in: .global)
                    } action: {
                        headerFrame = $0
                    }

                    Spacer(minLength: 0)

                    attachmentView(for: challenge)
                        .id(challenge.id)
                        .onGeometryChange(for: CGRect.self) {
                            $0.frame(in: .global)
                        } action: {
                            attachmentFrame = $0
                        }
                        .padding(.bottom, attachmentBottomInset(for: challenge))
                }
                // Отступ кнопки задан в макете от края экрана, а не от safe area.
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .onChange(of: deck.currentIndex) {
            isPhotoExpanded = false
        }
        // Игра закрыта — отправляем статистику и закрываем сессию на бэкенде.
        .onDisappear {
            Task { await deck.finish() }
        }
    }


    @ViewBuilder
    private func attachmentView(for challenge: TouchChallenge) -> some View {
        switch challenge.attachment {
        case .timer(let seconds):
            ChallengeTimerButton(duration: seconds, palette: palette)
        case .photo(let image):
            ChallengePhotoView(image: image, palette: palette, isExpanded: $isPhotoExpanded)
        }
    }

    private func attachmentBottomInset(for challenge: TouchChallenge) -> CGFloat {
        switch challenge.attachment {
        case .timer: ChallengeTimerButton.bottomInset
        case .photo: ChallengePhotoView.bottomInset
        }
    }

    private var swipeBetweenChallenges: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                let threshold: CGFloat = 50
                if value.translation.width < -threshold {
                    deck.goNext()
                } else if value.translation.width > threshold {
                    deck.goPrevious()
                }
            }
    }
}

/// То, что слою игры нужно знать о каркасе `ChallengeGameScreen`.
struct ChallengeGameContext {
    let palette: TouchGamePalette
    /// Кадры шапки и кнопки внизу в глобальных координатах.
    let headerFrame: CGRect
    let attachmentFrame: CGRect
    let isPhotoExpanded: Bool
}
