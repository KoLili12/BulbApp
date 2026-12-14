//
//  TestRunView.swift
//  BulbApp
//

import SwiftUI

/// Прохождение одного теста: загрузка → онбординг (только в первый раз) →
/// утверждения → результат. «Exit» на любом шаге возвращает в каталог.
struct TestRunView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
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
        .task { await viewModel.load(language: TestLanguage(locale)) }
        .onDisappear { viewModel.cancelReview() }
    }

    /// Шаг для анимации переходов между экранами.
    private var stepID: String {
        switch viewModel.phase {
        case .notes: "notes"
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
        case .failed(_, let kind?):
            ErrorScreenView(kind: kind) { Task { await viewModel.load(language: TestLanguage(locale)) } }
        case .failed(let message, nil):
            failure(message)
        case .notes(let notes):
            VStack {
                HStack {
                    TestExitButton { dismiss() }
                    Spacer()
                }.padding(.horizontal, 20)
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(notes) { note in
                            TestNoteCard(note: note, sources: viewModel.detail?.methodology?.sources ?? [])
                        }
                    }.padding(30)
                }
                if viewModel.canReturnFromNotes {
                    Button("back") { viewModel.returnFromNotes() }.tint(.startAccent)
                }
                TestActionButton(title: "continue") { Task { await viewModel.continueFromNotes() } }
                    .padding(.horizontal, 30)
            }
        case .answering, .submitting:
            if isOnboardingSeen {
                TestGameView(viewModel: viewModel, onExit: { dismiss() })
            } else {
                TestOnboardingView(onExit: { dismiss() }, onFinish: { isOnboardingSeen = true })
            }
        case .result(let result):
            TestResultView(
                result: result, analysis: viewModel.analysis, onRetry: viewModel.requestReview,
                onExit: { dismiss() }, onRestart: { Task { await viewModel.load(language: TestLanguage(locale)) } }
            )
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
                Button("Try again") { Task { await viewModel.load(language: TestLanguage(locale)) } }
                    .figmaSFPro(size: 16, weight: .semibold)
                    .foregroundStyle(Color.startAccent)
            }
            .padding(.horizontal, 40)
            Spacer()
        }
    }
}
