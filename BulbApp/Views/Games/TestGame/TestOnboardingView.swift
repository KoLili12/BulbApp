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

    @State private var offset: CGSize = .zero
    @State private var fieldWidth: CGFloat = 393
    @State private var isDemoRunning = true
    @State private var finishTask: Task<Void, Never>?

    /// Отступы от верха безопасной зоны (в макете она 59 pt).
    private enum Layout {
        static let headerTop: CGFloat = 15        // «Exit» на 74
        static let titleTop: CGFloat = 193        // заголовок на 252
        static let subtitleTop: CGFloat = 235     // подзаголовок на 294
        static let labelTop: CGFloat = 447        // «Disagree» на 506
        static let fieldTop: CGFloat = 414        // центр облака на 625
        static let fieldHeight: CGFloat = 304
        static let textWidth: CGFloat = 354
    }

    private var answer: Double {
        TestGameViewModel.answerValue(offset: offset, fieldWidth: fieldWidth)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.backMain.ignoresSafeArea()

            DotJoystickField(offset: $offset)
                .frame(height: Layout.fieldHeight)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { fieldWidth = $0 }
                .padding(.top, Layout.fieldTop)

            Text(Self.label(for: answer))
                .figmaSFPro(size: 20, weight: .medium)
                .foregroundStyle(Color.startAccent)
                .contentTransition(.opacity)
                .animation(.easeOut(duration: 0.15), value: Self.label(for: answer))
                .padding(.top, Layout.labelTop)
                .allowsHitTesting(false)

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
        .task { await runDemo() }
        .onChange(of: offset) { _, _ in
            guard !isDemoRunning else { return }
            scheduleFinish()
        }
        .onDisappear { finishTask?.cancel() }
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

    /// Подпись над стиком: чем дальше в сторону, тем увереннее ответ.
    static func label(for value: Double) -> String {
        switch value {
        case ..<(-0.6): "Disagree"
        case ..<(-0.2): "Kinda disagree"
        case ...0.2: "Not sure"
        case ..<0.6: "Kinda agree"
        default: "Agree"
        }
    }

    /// Стик сам уезжает к «Disagree», как на макете.
    private func runDemo() async {
        try? await Task.sleep(for: .milliseconds(600))
        guard !Task.isCancelled else { return }
        withAnimation(.spring(response: 0.8, dampingFraction: 0.75)) {
            offset = CGSize(width: -DotFieldSimulation.maxHorizontalOffset(width: fieldWidth), height: 0)
        }
        try? await Task.sleep(for: .milliseconds(900))
        isDemoRunning = false
    }

    /// Пользователь подвигал стик и отпустил — через секунду переходим к тесту.
    private func scheduleFinish() {
        finishTask?.cancel()
        finishTask = Task {
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled else { return }
            onFinish()
        }
    }
}

#Preview {
    TestOnboardingView(onExit: {}, onFinish: {})
}
