import SwiftUI

struct LoginView: View {
    @State private var viewModel = LoginViewModel()
    @StateObject private var gameState = GameState()
    @Binding var isLoggedIn: Bool

    var body: some View {
        ZStack {
            backgroundColor
            gameLayer
            contentLayer

        }
        .task { await viewModel.startTypingLoop() }
        .task { await viewModel.startCursorBlink() }
    }

    // MARK: - Layers

    private var backgroundColor: some View {
        Color(red: 0.52, green: 0.77, blue: 0)
            .ignoresSafeArea()
    }

    private var gameLayer: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(gameState.circles) { circle in
                    CircleView(
                        circle: circle,
                        isWinner: gameState.winnerId == circle.id
                    )
                    .animation(.easeInOut, value: circle.position)
                    .position(circle.position)
                }

                MultitouchView(
                    gameState: gameState,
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
                onEmail: { /* TODO */
                    isLoggedIn = true
                }
            )
        }
        .ignoresSafeArea()
    }
}

#Preview {
    LoginView(isLoggedIn: .constant(true))
}
