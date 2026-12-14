//
//  TestGameView.swift
//  BulbApp
//

import SwiftUI

/// Экран утверждения: текст, поле с точками и стиком, кнопки «back» / «next».
/// Ответ — положение стика по горизонтали, от «не согласен» слева до «согласен» справа.
struct TestGameView: View {
    @Bindable var viewModel: TestGameViewModel
    @State private var showsMethodology = false
    let onExit: () -> Void

    /// Размеры из макета (iPhone 15 Pro, 393 × 852).
    private enum Layout {
        static let questionTop: CGFloat = 96
        static let questionMinHeight: CGFloat = 118
        static let fieldHeight: CGFloat = 304
        static let fieldToButtons: CGFloat = 41
        static let buttonHeight: CGFloat = 52
        static let buttonSpacing: CGFloat = 30
        static let buttonsLeading: CGFloat = 28
        static let buttonsTrailing: CGFloat = 30
        static let fadeHeight: CGFloat = 124
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Text(viewModel.current?.text ?? "")
                .figmaSFPro(size: 24, weight: .semibold)
                .foregroundStyle(Color.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: Layout.questionMinHeight, alignment: .top)
                .padding(.horizontal, 20)
                .padding(.top, Layout.questionTop)
                .id(viewModel.current?.id)
                .transition(.opacity)

            Spacer(minLength: 16)

            DotJoystickField(offset: $viewModel.currentOffset)
                .frame(height: Layout.fieldHeight)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { viewModel.fieldWidth = $0 }
                .id(viewModel.index)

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
                    .init(color: Color.backMain, location: 0.93)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: Layout.fadeHeight)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }
        .background(Color.backMain.ignoresSafeArea())
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: viewModel.index)
        .sheet(isPresented: $showsMethodology) {
            if let method = viewModel.detail?.methodology {
                NavigationStack {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            if let framework = method.framework { Text(framework).font(.headline) }
                            if let basis = method.basis { Text(basis) }
                            if let limitations = method.limitations { Text(limitations) }
                            TestSourceLinks(sources: method.sources ?? [])
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(24)
                    }
                    .navigationTitle("About this test")
                    .toolbar { Button("Done") { showsMethodology = false } }
                }
            }
        }
        .alert(
            "Couldn't send your answers",
            isPresented: Binding(
                get: { viewModel.submitError != nil },
                set: { if !$0 { viewModel.submitError = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.submitError ?? "")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            TestExitButton(action: onExit)

            Spacer(minLength: 0)

            if viewModel.detail?.methodology != nil {
                Button { showsMethodology = true } label: {
                    Image(systemName: "info.circle")
                }.tint(.startAccent).accessibilityLabel("About this test")
            }
            Text(viewModel.progressText)
                .figmaSFPro(size: 16, weight: .medium)
                .foregroundStyle(Color.text)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 20)
        .padding(.top, 2)
    }

    private var isSubmitting: Bool { viewModel.phase == .submitting }

    private var buttons: some View {
        HStack(spacing: Layout.buttonSpacing) {
            Button {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                    viewModel.goBack()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.backward")
                    Text("back")
                }
                .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(Color.text.opacity(0.51))
                    .frame(maxWidth: .infinity)
                    .frame(height: Layout.buttonHeight)
                    .background(buttonBackground(Color(light: .white, dark: .surfaceSelected)))
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canGoBack || isSubmitting)
            .opacity(viewModel.canGoBack ? 1 : 0.5)

            Button {
                Task { await viewModel.goNext() }
            } label: {
                ZStack {
                    if isSubmitting {
                        ProgressView().tint(.white)
                    } else {
                        Text(viewModel.isLast ? "finish" : "next")
                            .font(.custom("Arial", size: 19).weight(.bold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: Layout.buttonHeight)
                .background(buttonBackground(.startAccent))
            }
            .buttonStyle(.plain)
            .disabled(isSubmitting)
        }
        .padding(.leading, Layout.buttonsLeading)
        .padding(.trailing, Layout.buttonsTrailing)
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
