//
//  CodeNamesView.swift
//  BulbApp
//

import SwiftUI

/// Игра на ассоциации для двух команд на одном телефоне, по макету «CodeNames»:
/// горизонтальный экран, поле 6 × 4 и колонка со счётом и кнопками.
/// Капитан удерживает «show», чтобы увидеть ключ, и называет подсказку вслух;
/// команда открывает слова касанием.
struct CodeNamesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CodeNamesViewModel
    /// Окно уже повернулось горизонтально. Пока нет — поле не рисуем,
    /// иначе на долю секунды видна книжная раскладка.
    @State private var isLandscape = false
    /// Экран закрывается: сначала поворачиваем окно обратно в книжную ориентацию,
    /// и только потом убираем экран — так главный экран не мелькает горизонтально.
    @State private var isClosing = false

    init(viewModel: CodeNamesViewModel = CodeNamesViewModel()) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ZStack {
            Color.backMain.ignoresSafeArea()

            if isLandscape && !isClosing {
                content
                    .transition(.opacity)
            }
        }
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.width > proxy.size.height
        } action: { landscape in
            withAnimation(.easeOut(duration: 0.15)) { isLandscape = landscape }
            // Размер меняется в начале анимации поворота — ждём её конца,
            // чтобы под уезжающим экраном главный экран был уже неподвижным и книжным.
            if isClosing && !landscape {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { dismiss() }
            }
        }
        // Как в макете: «верх» телефона слева, Dynamic Island — у левого края.
        .orientationLock(.landscapeRight)
        .statusBarHidden()
    }

    /// Макет нарисован для iPhone 15 Pro (852 × 393) без учёта безопасных зон:
    /// холст рисуем в этих координатах и целиком масштабируем под экран.
    private var content: some View {
        GeometryReader { proxy in
            let scale = min(
                proxy.size.width / CodeNamesLayout.canvas.width,
                proxy.size.height / CodeNamesLayout.canvas.height
            )
            canvas
                .scaleEffect(scale)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }

    private var canvas: some View {
        ZStack(alignment: .topLeading) {
            board
            CodeNamesSidePanel(
                game: viewModel.game,
                isKeyVisible: $viewModel.isKeyVisible,
                onSkipTurn: viewModel.skipTurn,
                onExit: close
            )
            if !viewModel.game.isOver {
                closeButton
            }
        }
        .frame(width: CodeNamesLayout.canvas.width, height: CodeNamesLayout.canvas.height, alignment: .topLeading)
    }

    private func close() {
        guard !isClosing else { return }
        viewModel.isKeyVisible = false
        isClosing = true
        OrientationLock.shared.set(.portrait)
        // Если система не повернула окно (например, уже книжная ориентация) — закрываемся сами.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { dismiss() }
    }

    /// Поле 6 × 4: плитки 100 × 68, между столбцами 10, между строками 19, начало — (80, 32).
    private var board: some View {
        ForEach(Array(viewModel.game.cards.enumerated()), id: \.element.id) { index, card in
            let column = CGFloat(index % CodeNamesGame.columns)
            let row = CGFloat(index / CodeNamesGame.columns)
            CodeNamesTileView(
                card: card,
                showsKey: viewModel.isKeyVisible,
                isEnabled: !viewModel.game.isOver,
                action: { viewModel.reveal(card) }
            )
            .offset(
                x: CodeNamesLayout.boardOrigin.x + column * (CodeNamesTileView.size.width + CodeNamesLayout.columnSpacing),
                y: CodeNamesLayout.boardOrigin.y + row * (CodeNamesTileView.size.height + CodeNamesLayout.rowSpacing)
            )
        }
    }

    /// Выйти посреди партии. В макете кнопки нет, поэтому она неприметная —
    /// в пустом левом поле напротив первой строки; в конце игры есть «exit» в колонке.
    private var closeButton: some View {
        Button(action: close) {
            Image(systemName: "xmark")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.text.opacity(0.35))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .offset(x: 26, y: 44)
        .accessibilityLabel("Close game")
    }
}

/// Координаты экрана из макета «CodeNames» (iPhone 15 Pro в горизонтальной ориентации).
enum CodeNamesLayout {
    static let canvas = CGSize(width: 852, height: 393)
    static let boardOrigin = CGPoint(x: 80, y: 32)
    static let columnSpacing: CGFloat = 10
    static let rowSpacing: CGFloat = 19
}

#Preview(traits: .landscapeRight) {
    CodeNamesView()
}
