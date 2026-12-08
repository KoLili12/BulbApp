//
//  TestRunView.swift
//  BulbApp
//

import SwiftUI

/// Прохождение одного теста: загрузка → онбординг (только в первый раз) →
/// утверждения → результат. «Exit» на любом шаге возвращает в каталог.
struct TestRunView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("tests.onboardingSeen") private var isOnboardingSeen = false

    @State private var viewModel: TestGameViewModel

    init(summary: TestSummary, service: TestsService) {
        _viewModel = State(initialValue: TestGameViewModel(summary: summary, service: service))
    }

    var body: some View {
        ZStack {
            Color.backMain.ignoresSafeArea()
            content
                .transition(.opacity)
        }
        .animation(.easeInOut(duration: 0.25), value: stepID)
        .task { await viewModel.load() }
    }

    /// Шаг для анимации переходов между экранами.
    private var stepID: String {
        switch viewModel.phase {
        case .loading: "loading"
        case .failed: "failed"
        case .answering, .submitting: isOnboardingSeen ? "questions" : "onboarding"
        case .result: "result"
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ProgressView()
        case .failed(let message):
            failure(message)
        case .answering, .submitting:
            if isOnboardingSeen {
                TestGameView(viewModel: viewModel, onExit: { dismiss() })
            } else {
                TestOnboardingView(onExit: { dismiss() }, onFinish: { isOnboardingSeen = true })
            }
        case .result(let result):
            TestResultView(result: result, onExit: { dismiss() }, onRestart: viewModel.restart)
        }
    }

    private func failure(_ message: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                TestExitButton { dismiss() }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 2)

            Spacer()
            VStack(spacing: 12) {
                Text(message)
                    .figmaSFPro(size: 16, weight: .medium)
                    .foregroundStyle(Color.text.opacity(0.6))
                    .multilineTextAlignment(.center)
                Button("Try again") { Task { await viewModel.load() } }
                    .figmaSFPro(size: 16, weight: .semibold)
                    .foregroundStyle(Color.startAccent)
            }
            .padding(.horizontal, 40)
            Spacer()
        }
    }
}
