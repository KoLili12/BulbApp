//
//  ChallengeGameScreen.swift
//  BulbApp
//

import SwiftUI

/// Общий каркас игр Touch и Spin: фон по типу челленджа, шапка с заданием
/// (свайп — следующий/предыдущий челлендж) и таймер и фото внизу.
/// Сама механика игры передаётся слоем `gameLayer` и лежит под шапкой.
struct ChallengeGameScreen<GameLayer: View>: View {
    @ObservedObject var deck: ChallengeDeck
    @ViewBuilder let gameLayer: (ChallengeGameContext) -> GameLayer

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var isPhotoExpanded = false
    @State private var headerFrame: CGRect = .zero
    @State private var timerFrame: CGRect = .zero
    @State private var photoFrame: CGRect = .zero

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
                    timerFrame: !isPhotoExpanded && (currentChallenge?.duration ?? 0) > 0 ? timerFrame : .zero,
                    photoFrame: !isPhotoExpanded && currentChallenge?.image != nil ? photoFrame : .zero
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
                        .padding(.bottom, challenge.image == nil
                                 ? ChallengeTimerButton.bottomInset : ChallengePhotoView.bottomInset)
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


    private func attachmentView(for challenge: TouchChallenge) -> some View {
        HStack(spacing: isPhotoExpanded ? 0 : 16) {
            if challenge.duration > 0 {
                // Не удаляем таймер при раскрытии фото, чтобы отсчёт продолжался.
                ChallengeTimerButton(duration: challenge.duration, palette: palette)
                    .fixedSize()
                    .frame(width: isPhotoExpanded ? 0 : nil)
                    .opacity(isPhotoExpanded ? 0 : 1)
                    .allowsHitTesting(!isPhotoExpanded)
                    .accessibilityHidden(isPhotoExpanded)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { timerFrame = $0 }
            }
            if let image = challenge.image {
                ChallengePhotoView(image: image, palette: palette, isExpanded: $isPhotoExpanded)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { photoFrame = $0 }
            }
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
    let timerFrame: CGRect
    let photoFrame: CGRect
}
