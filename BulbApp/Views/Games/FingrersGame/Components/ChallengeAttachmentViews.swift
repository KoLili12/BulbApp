//
//  ChallengeAttachmentViews.swift
//  BulbApp
//

import SwiftUI

/// Таймер челленджа. Тап — старт; тап во время отсчёта или конец отсчёта —
/// сброс на исходное время.
struct ChallengeTimerButton: View {
    let duration: Int
    let palette: TouchGamePalette

    @State private var remaining: Int
    @State private var countdown: Task<Void, Never>?

    /// Отступ от нижнего края экрана по макету.
    static let bottomInset: CGFloat = 32

    init(duration: Int, palette: TouchGamePalette) {
        self.duration = duration
        self.palette = palette
        _remaining = State(initialValue: duration)
    }

    private var isRunning: Bool { countdown != nil }

    private var formattedTime: String {
        String(format: "%d:%02d", remaining / 60, remaining % 60)
    }

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 8) {
                Image(systemName: isRunning ? "stop.fill" : "play.fill")
                    .contentTransition(.symbolEffect(.replace))
                Text(formattedTime)
                    .monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
            }
            .font(.system(size: 28, weight: .bold))
            .foregroundStyle(palette.accent)
            .padding(.horizontal, 18)
            .padding(.vertical, 15)
            .touchGameSurface(Capsule(), palette: palette)
        }
        .buttonStyle(.plain)
        .onDisappear { countdown?.cancel() }
    }

    private func toggle() {
        if isRunning {
            reset()
        } else {
            start()
        }
    }

    private func start() {
        countdown = Task {
            while remaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                withAnimation { remaining -= 1 }
            }
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            reset()
        }
    }

    private func reset() {
        countdown?.cancel()
        withAnimation {
            countdown = nil
            remaining = duration
        }
    }
}

/// Картинка челленджа: свёрнута в кнопку, по тапу раскрывается, повторный тап — сворачивает.
/// В свёрнутом виде картинка спрятана под кнопкой и при раскрытии вырастает из неё.
struct ChallengePhotoView: View {
    let image: ChallengeImage
    let palette: TouchGamePalette
    @Binding var isExpanded: Bool

    /// Отступ от нижнего края экрана по макету.
    static let bottomInset: CGFloat = 25

    private let collapsedSize = CGSize(width: 76, height: 63)
    private let hiddenImageSize = CGSize(width: 43, height: 58)
    private let imageSize = CGSize(width: 302, height: 404)
    private let framePadding: CGFloat = 8
    private let imageCornerRadius: CGFloat = 20

    var body: some View {
        let size = isExpanded
            ? CGSize(width: imageSize.width + framePadding * 2, height: imageSize.height + framePadding * 2)
            : collapsedSize
        let shape = RoundedRectangle(cornerRadius: isExpanded ? 28 : 32)
        let visibleImageSize = isExpanded ? imageSize : hiddenImageSize

        ZStack {
            photo
                .frame(width: visibleImageSize.width, height: visibleImageSize.height)
                .clipShape(RoundedRectangle(cornerRadius: imageCornerRadius))
                .opacity(isExpanded ? 1 : 0)

            Image(systemName: "photo")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(palette.accent)
                .opacity(isExpanded ? 0 : 1)
        }
        .frame(width: size.width, height: size.height)
        .touchGameSurface(shape, palette: palette)
        .contentShape(shape)
        .onTapGesture {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isExpanded.toggle()
            }
        }
    }

    @ViewBuilder
    private var photo: some View {
        switch image {
        case .asset(let name):
            Image(name)
                .resizable()
                .scaledToFill()
        case .remote(let url):
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Image(systemName: "photo.badge.exclamationmark")
                        .font(.system(size: 34))
                        .foregroundStyle(palette.accent.opacity(0.6))
                default:
                    ProgressView()
                }
            }
        }
    }
}

extension View {
    /// Подложка кнопок Touch-игры — стиль `main_effect` из макета:
    /// мягкая тень снизу и объём за счёт внутренних теней сверху и снизу.
    func touchGameSurface<S: Shape>(_ shape: S, palette: TouchGamePalette) -> some View {
        background {
            shape
                .fill(
                    palette.chrome
                        .shadow(.inner(color: .white.opacity(0.4), radius: 2, y: 3))
                        .shadow(.inner(color: .black.opacity(0.25), radius: 2, y: -3))
                )
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
        }
    }
}
