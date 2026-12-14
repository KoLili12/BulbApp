//
//  CodeNamesSidePanel.swift
//  BulbApp
//

import SwiftUI

/// Правая колонка экрана: счёт команд, чья команда ведёт ход и кнопка внизу.
/// Рисуется поверх всего холста 852 × 393 и расставляет элементы по координатам макета.
///
/// Нижняя кнопка зависит от момента хода, как в макетах:
/// пока команда ещё ничего не открыла — «show» (капитан смотрит ключ),
/// после первого слова — «skip turn», после конца партии — «exit».
struct CodeNamesSidePanel: View {
    let game: CodeNamesGame
    @Binding var isKeyVisible: Bool
    let onSkipTurn: () -> Void
    let onExit: () -> Void

    /// Центр колонки по горизонтали (плашка команды: x 759, ширина 51).
    private let columnCenterX: CGFloat = 784.5

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            score
            status
            bottomControl
        }
        .frame(width: CodeNamesLayout.canvas.width, height: CodeNamesLayout.canvas.height, alignment: .topLeading)
    }

    // MARK: - Счёт

    private var score: some View {
        ForEach(Array(CodeNamesTeam.allCases.enumerated()), id: \.element) { index, team in
            let rowY = CGFloat(index) * 20
            RoundedRectangle(cornerRadius: 5)
                .fill(CodeNamesPalette.color(for: team))
                .frame(width: 12, height: 12)
                .offset(x: 766, y: 50 + rowY)
            Text("\(game.found(by: team))/\(CodeNamesGame.wordsPerTeam)")
                .figmaSFPro(size: 13)
                .monospacedDigit()
                .foregroundStyle(Color.text)
                .fixedSize()
                .frame(height: 16)
                .offset(x: 783, y: 47 + rowY)
        }
    }

    // MARK: - Чей ход / победитель

    @ViewBuilder
    private var status: some View {
        let team = game.outcome?.winner ?? game.currentTeam
        centered(y: 172, height: 16) {
            Text(game.isOver ? "winner" : "leading")
                .figmaSFPro(size: 13, weight: .medium)
                .foregroundStyle(Color.text)
        }
        centered(y: 192, height: 18) {
            CodeNamesTeamChip(team: team)
        }
        if !game.isOver && game.revealedThisTurn > 0 {
            centered(y: 212, height: 16) {
                Text("+\(game.revealedThisTurn)")
                    .figmaSFPro(size: 13, weight: .semibold)
                    .monospacedDigit()
                    .foregroundStyle(Color.text)
            }
            .transition(.opacity)
        }
    }

    // MARK: - Кнопка внизу

    @ViewBuilder
    private var bottomControl: some View {
        if game.isOver {
            textButton("exit", action: onExit)
        } else if game.revealedThisTurn > 0 {
            textButton("skip turn", action: onSkipTurn)
        } else {
            CodeNamesShowKeyButton(isPressed: $isKeyVisible)
                .offset(x: 751, y: 319)
        }
    }

    /// «skip turn ›» / «exit ›»: SF Pro 13, шеврон 8, оба с прозрачностью 0.6.
    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 3) {
                Text(title)
                    .figmaSFPro(size: 13)
                Image(systemName: "chevron.right")
                    .font(.system(size: 8, weight: .medium))
                    .offset(y: 1)
            }
            .foregroundStyle(Color.text.opacity(0.6))
            .fixedSize()
            .frame(width: 90, height: 42)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Центр строки — x ≈ 790; сама строка — y 321…337, кнопка шире для удобного касания.
        .offset(x: 790.5 - 45, y: 308)
    }

    private func centered<Content: View>(
        y: CGFloat,
        height: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .fixedSize()
            .frame(width: 90, height: height)
            .offset(x: columnCenterX - 45, y: y)
    }
}

/// Плашка с названием команды: 51 × 18, скругление 7, SF Pro Semibold 13 белым.
struct CodeNamesTeamChip: View {
    let team: CodeNamesTeam

    var body: some View {
        Text(team == .purple ? "PURPLE" : "GREEN")
            .figmaSFPro(size: 13, weight: .semibold)
            .foregroundStyle(.white)
            .fixedSize()
            .padding(.horizontal, 3)
            .frame(minWidth: 51, minHeight: 18, maxHeight: 18)
            .background(CodeNamesPalette.color(for: team), in: RoundedRectangle(cornerRadius: 7))
    }
}

/// «show» 72 × 42: ключ виден, только пока капитан держит палец на кнопке —
/// так угадывающие не увидят его случайно.
struct CodeNamesShowKeyButton: View {
    @Binding var isPressed: Bool

    private let shape = RoundedRectangle(cornerRadius: 28.5)

    var body: some View {
        Text("show")
            .figmaSFPro(size: 14, weight: .medium)
            .foregroundStyle(Color.text)
            .frame(width: 72, height: 42)
            .background {
                shape
                    .fill(CodeNamesPalette.showButton)
                    .shadow(color: .black.opacity(0.15), radius: 7.5, y: 4)
                    .overlay { InnerShadowLayer(shape: shape, color: .black.opacity(0.25), y: -4, blur: 4) }
                    .overlay { InnerShadowLayer(shape: shape, color: .white.opacity(0.4), y: 4, blur: 4) }
            }
            .contentShape(shape)
            .scaleEffect(isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.12), value: isPressed)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in if !isPressed { isPressed = true } }
                    .onEnded { _ in isPressed = false }
            )
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Hold to show the key to the captain")
    }
}
