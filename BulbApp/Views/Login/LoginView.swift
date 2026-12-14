import SwiftUI

struct LoginView: View {
    @State private var viewModel = LoginViewModel()
    @StateObject private var touchViewModel = TouchGameViewModel()
    @State private var isAuthFlowPresented = false
    @State private var panelFrame: CGRect = .zero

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
        LoginConstants.accent
            .ignoresSafeArea()
    }

    /// Та же механика кругов, что в Touch-игре: круги сливаются друг с другом
    /// и с белой панелью внизу. Слои на весь экран, чтобы их координаты
    /// совпадали с координатами касаний и кадром панели.
    private var gameLayer: some View {
        ZStack {
            GooeyCirclesLayer(
                circles: touchViewModel.circles,
                anchors: panelAnchors,
                color: Color.backMain
            )

            MultitouchView(viewModel: touchViewModel, safeAreaTop: 0)
        }
        .ignoresSafeArea()
    }

    /// Панель скруглена только сверху, а якорь — скруглённый прямоугольник:
    /// продлеваем его за нижний край экрана, чтобы нижние углы были не видны.
    private var panelAnchors: [GooeyAnchor] {
        guard panelFrame != .zero else { return [] }
        let radius = LoginConstants.Layout.authBlockRadius
        var rect = panelFrame
        rect.size.height += radius
        return [GooeyAnchor(rect: rect, cornerRadius: radius)]
    }

    private var contentLayer: some View {
        VStack {
            TypingHeaderView(
                text: viewModel.displayedText,
                showCursor: viewModel.showCursor
            )
            .padding(.top, 80)

            Spacer()

            AuthButtonsView {
                isAuthFlowPresented = true
            }
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                panelFrame = $0
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    LoginView()
        .environmentObject(SessionStore())
}
