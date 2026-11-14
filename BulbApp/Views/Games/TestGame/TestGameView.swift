//
//  TestGameView.swift
//  BulbApp
//

import SwiftUI

/// Игра Tests: утверждение и поле с точками, где игрок отвечает положением стика.
/// Пока работает на моковых вопросах, без бэкенда.
struct TestGameView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: TestGameViewModel

    init(questions: [TestQuestion] = TestQuestion.mocks) {
        _viewModel = State(initialValue: TestGameViewModel(questions: questions))
    }

    /// Размеры из макета (iPhone 15 Pro, 393 × 852).
    private enum Layout {
        static let questionTop: CGFloat = 96
        static let questionMinHeight: CGFloat = 118
        static let fieldHeight: CGFloat = 304
        static let fieldToButtons: CGFloat = 41
        static let buttonHeight: CGFloat = 52
        static let buttonSpacing: CGFloat = 30
        static let buttonsHorizontal: CGFloat = 29
        static let fadeHeight: CGFloat = 124
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Text(viewModel.current.text)
                .figmaSFPro(size: 24, weight: .semibold)
                .foregroundStyle(Color.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, minHeight: Layout.questionMinHeight, alignment: .bottom)
                .padding(.top, Layout.questionTop)
                .id(viewModel.current.id)
                .transition(.opacity)

            Spacer(minLength: 16)

            DotJoystickField(offset: $viewModel.currentAnswer)
                .frame(height: Layout.fieldHeight)

            Spacer()
                .frame(height: Layout.fieldToButtons)

            buttons
        }
        .background(alignment: .bottom) {
            // Белая дымка под кнопками из макета.
            LinearGradient(
                stops: [
                    .init(color: Color.backMain.opacity(0), location: 0),
                    .init(color: Color.backMain.opacity(0.9), location: 0.38),
                    .init(color: Color.backMain, location: 0.92)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: Layout.fadeHeight)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }
        .background(Color.backMain.ignoresSafeArea())
    }

    private var header: some View {
        HStack(alignment: .center) {
            Button {
                dismiss()
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: "chevron.backward")
                    Text("Exit")
                }
                .font(.system(size: 16))
                .foregroundStyle(Color.text.opacity(0.7))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer(minLength: 0)

            Text(viewModel.progressText)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.text)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .padding(.leading, 20)
        .padding(.trailing, 20)
        .padding(.top, 2)
    }

    private var buttons: some View {
        HStack(spacing: Layout.buttonSpacing) {
            Button {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                    viewModel.goBack()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 18, weight: .medium))
                    Text("back")
                        .font(.system(size: 19, weight: .medium))
                }
                .foregroundStyle(Color.text.opacity(0.51))
                .frame(maxWidth: .infinity)
                .frame(height: Layout.buttonHeight)
                .background(buttonBackground(Color(light: .white, dark: .surfaceSelected)))
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canGoBack)
            .opacity(viewModel.canGoBack ? 1 : 0.5)

            Button {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                    if !viewModel.goNext() { dismiss() }
                }
            } label: {
                Text(viewModel.isLast ? "finish" : "next")
                    .font(.custom("Arial", size: 19).weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: Layout.buttonHeight)
                    .background(buttonBackground(.startAccent))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Layout.buttonsHorizontal)
        .padding(.bottom, 4)
        .animation(.easeInOut(duration: 0.2), value: viewModel.canGoBack)
    }

    private func buttonBackground(_ color: Color) -> some View {
        Capsule()
            .fill(color)
            .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
            .glossyInnerShadows(Capsule(), depth: 4)
    }
}

#Preview {
    TestGameView()
}
