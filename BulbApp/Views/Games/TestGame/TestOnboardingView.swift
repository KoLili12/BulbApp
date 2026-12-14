//
//  TestOnboardingView.swift
//  BulbApp
//

import SwiftUI

/// Онбординг тестов: показываем, что отвечают положением стика. Стик сам уезжает
/// влево — «Disagree», как в макете; потом его можно подвигать самому.
/// Попробовал — идём дальше; «Skip» пропускает онбординг.
struct TestOnboardingView: View {
    let onExit: () -> Void
    let onFinish: () -> Void

    private enum Phase { case demo, interacting, waitingToFinish }

    @State private var offset: CGSize = .zero
    @State private var fieldWidth: CGFloat = 393
    @State private var phase = Phase.demo
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Отступы от верха безопасной зоны (в макете она 59 pt).
    private enum Layout {
        static let headerTop: CGFloat = 15        // «Exit» на 74
        static let titleTop: CGFloat = 193        // заголовок на 252
        static let subtitleTop: CGFloat = 235     // подзаголовок на 294
        static let fieldTop: CGFloat = 432        // центр поля на 628
        static let textWidth: CGFloat = 354
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.backMain.ignoresSafeArea()

            DotJoystickField(
                offset: $offset,
                onDragStarted: { phase = .interacting },
                onDragEnded: { moved in
                    if moved { phase = .waitingToFinish }
                }
            )
            .frame(height: DotJoystickField.fieldHeight)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { fieldWidth = $0 }
            .padding(.top, Layout.fieldTop)

            Text("Swipe the circle to answer.")
                .figmaSFPro(size: 24, weight: .semibold)
                .foregroundStyle(Color.text)
                .multilineTextAlignment(.center)
                .frame(width: Layout.textWidth)
                .padding(.top, Layout.titleTop)

            Text("Totally agree? Kinda? Honestly not sure? Put it anywhere — every spot is a real answer.")
                .figmaSFPro(size: 16, weight: .medium)
                .foregroundStyle(Color.text)
                .multilineTextAlignment(.center)
                .frame(width: Layout.textWidth)
                .padding(.top, Layout.subtitleTop)

            header
                .padding(.top, Layout.headerTop)
        }
        .task(id: phase) {
            switch phase {
            case .demo:
                await runDemo()
            case .interacting:
                break
            case .waitingToFinish:
                try? await Task.sleep(for: .milliseconds(1200))
                guard !Task.isCancelled, phase == .waitingToFinish else { return }
                onFinish()
            }
        }
    }

    private var header: some View {
        HStack {
            TestExitButton(action: onExit)
            Spacer()
            Button("Skip", action: onFinish)
                .figmaSFPro(size: 16)
                .foregroundStyle(Color.text.opacity(0.7))
                .buttonStyle(.plain)
        }
        .padding(.leading, 20)
        .padding(.trailing, 28)
    }

    /// Стик сам уезжает к «Disagree», как на макете.
    private func runDemo() async {
        try? await Task.sleep(for: .milliseconds(600))
        guard !Task.isCancelled, phase == .demo, !reduceMotion else { return }
        // Текущее смещение совпадает с видимым, даже если стик схватили посреди демонстрации.
        let start = CACurrentMediaTime()
        while !Task.isCancelled, phase == .demo {
            let t = min((CACurrentMediaTime() - start) / 0.8, 1)
            let progress = t * t * (3 - 2 * t)
            offset.width = -DotFieldSimulation.maxHorizontalOffset(width: fieldWidth) * progress
            if t == 1 { return }
            try? await Task.sleep(for: .milliseconds(16))
        }
    }
}

#Preview {
    TestOnboardingView(onExit: {}, onFinish: {})
}
