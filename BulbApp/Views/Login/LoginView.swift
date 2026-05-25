import SwiftUI

struct LoginView: View {
    @State private var viewModel = LoginViewModel()
    @StateObject private var touchViewModel = TouchGameViewModel()
    @State private var isAuthFlowPresented = false

    var body: some View {
        ZStack {
            backgroundColor
            gameLayer
            contentLayer

        }
        .task { await viewModel.startTypingLoop() }
        .task { await viewModel.startCursorBlink() }
        .fullScreenCover(isPresented: $isAuthFlowPresented) {
            AuthFlowView()
        }
    }

    // MARK: - Layers

    private var backgroundColor: some View {
        Color(red: 0.52, green: 0.77, blue: 0)
            .ignoresSafeArea()
    }

    private var gameLayer: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(touchViewModel.circles) { circle in
                    CircleView(
                        circle: circle,
                        isWinner: touchViewModel.winnerId == circle.id
                    )
                    .animation(.easeInOut, value: circle.position)
                    .position(circle.position)
                }

                MultitouchView(
                    viewModel: touchViewModel,
                    safeAreaTop: geo.safeAreaInsets.top
                )
            }
        }
    }

    private var contentLayer: some View {
        VStack {
            TypingHeaderView(
                text: viewModel.displayedText,
                showCursor: viewModel.showCursor
            )
            .padding(.top, 80)

            Spacer()

            AuthButtonsView(
                onApple: { /* TODO */ },
                onGoogle: { /* TODO */ },
                onEmail: {
                    isAuthFlowPresented = true
                }
            )
        }
        .ignoresSafeArea()
    }
}

#Preview {
    LoginView()
        .environmentObject(SessionStore())
}
