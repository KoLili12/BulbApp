//
//  TestsCatalogView.swift
//  BulbApp
//

import SwiftUI

/// Каталог тестов по макету «Tests»: сетка карточек 2 × N, кнопка поиска
/// в правом нижнем углу; поиск — строка над клавиатурой.
struct TestsCatalogView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appEnvironment) private var env

    @Environment(\.locale) private var locale
    @State private var viewModel: TestsCatalogViewModel
    @State private var isSearching = false
    @State private var isProfilePresented = false
    @State private var selectedTest: TestSummary?
    @FocusState private var isSearchFocused: Bool

    /// Размеры из макета (iPhone 15 Pro, 393 × 852; безопасная зона сверху — 59).
    private enum Layout {
        static let horizontalPadding: CGFloat = 20
        static let gridSpacing: CGFloat = 14
        /// Первая карточка — на 119 от верха экрана.
        static let gridTop: CGFloat = 60
        /// Шапка (кнопка профиля) начинается на 47 — на 12 выше безопасной зоны.
        static let headerTop: CGFloat = -12
        static let headerHeight: CGFloat = 40
        static let topFadeHeight: CGFloat = 140
        static let searchButtonSize: CGFloat = 50
        /// Отступы лупы и строки поиска: кнопка стоит там же, где крестик в режиме поиска.
        static let searchTrailing: CGFloat = 19
        static let searchBottom: CGFloat = 15
    }

    init(service: TestsService) {
        _viewModel = State(initialValue: TestsCatalogViewModel(service: service))
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.backMain.ignoresSafeArea()

            grid

            // Белая дымка под шапкой, карточки уходят под неё.
            LinearGradient(
                stops: [
                    .init(color: Color.backMain, location: 0),
                    .init(color: Color.backMain.opacity(0), location: 0.96)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: Layout.topFadeHeight)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)

            header
        }
        .overlay(alignment: .bottomTrailing) {
            if !isSearching {
                searchButton
                    .padding(.trailing, Layout.searchTrailing)
                    .padding(.bottom, Layout.searchBottom)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .safeAreaInset(edge: .bottom) {
            if isSearching {
                searchBar
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .overlay {
            // Нет сети, 404 или регион — отдельный экран поверх каталога.
            if let errorKind {
                ErrorScreenView(kind: errorKind) { Task { await viewModel.load(language: TestLanguage(locale)) } }
                    .transition(.opacity)
            }
        }
        .background { InteractiveBack(enabled: !isSearching) }
        .simultaneousGesture(
            DragGesture(minimumDistance: 15).onEnded { drag in
                let dx = drag.translation.width
                let dy = drag.translation.height
                if drag.startLocation.x <= 28 && dx > 70 && dx > abs(dy) * 1.5 {
                    closeSearch()
                }
            },
            isEnabled: isSearching
        )
        .animation(.easeInOut(duration: 0.25), value: errorKind)
        .task(id: [locale.identifier, viewModel.query]) {
            await viewModel.load(language: TestLanguage(locale), debounce: !viewModel.query.isEmpty)
        }
        .fullScreenCover(isPresented: $isProfilePresented) {
            ProfileView(profileService: env.profileService)
        }
        .navigationDestination(item: $selectedTest) { test in
            TestRunView(summary: test, service: env.testsService)
                .navigationBarBackButtonHidden()
                .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func closeSearch() {
        isSearchFocused = false
        viewModel.query = ""
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { isSearching = false }
    }

    private var errorKind: ErrorScreenKind? {
        if case .failed(_, let kind) = viewModel.state { kind } else { nil }
    }

    // MARK: - Header

    private var header: some View {
        ZStack {
            Text("Tests")
                .figmaSFPro(size: 32, weight: .bold)
                .foregroundStyle(Color.text)

            HStack {
                TestExitButton { dismiss() }
                Spacer()
                ProfileAlienButton { isProfilePresented = true }
            }
        }
        .frame(height: Layout.headerHeight)
        .padding(.leading, 20)
        .padding(.trailing, 17)
        .padding(.top, Layout.headerTop)
    }

    // MARK: - Grid

    @ViewBuilder
    private var grid: some View {
        let columns = Array(
            repeating: GridItem(.fixed(TestCardView.size.width), spacing: Layout.gridSpacing),
            count: 2
        )
        ScrollView {
            LazyVStack {
                LazyVGrid(columns: columns, spacing: Layout.gridSpacing) {
                    ForEach(viewModel.tests) { test in
                        Button { selectedTest = test } label: { TestCardView(test: test) }
                            .buttonStyle(TestCardButtonStyle())
                    }
                }
                if let offset = viewModel.nextOffset {
                    if let message = viewModel.pageError {
                        Text(message)
                        Button("Try again") { Task { await viewModel.loadMore() } }
                    } else {
                        ProgressView().task(id: offset) { await viewModel.loadMore() }
                    }
                }
            }
            .padding(.top, Layout.gridTop)
            .padding(.bottom, 100)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.always, axes: .vertical)
        .refreshable {
            await viewModel.load(language: TestLanguage(locale))
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.immediately)
        .overlay { placeholder }
    }

    @ViewBuilder
    private var placeholder: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .failed(_, _?):
            // Показывается отдельным экраном ошибок.
            EmptyView()
        case .failed(let message, nil):
            VStack(spacing: 12) {
                Text(message)
                    .figmaSFPro(size: 15)
                    .foregroundStyle(Color.text.opacity(0.6))
                    .multilineTextAlignment(.center)
                Button("Try again") { Task { await viewModel.load(language: TestLanguage(locale)) } }
                    .figmaSFPro(size: 16, weight: .semibold)
                    .foregroundStyle(Color.startAccent)
            }
            .padding(.horizontal, 40)
        case .loaded where viewModel.tests.isEmpty:
            Text(viewModel.query.isEmpty ? "No tests yet" : "Nothing found")
                .allowsHitTesting(false)
                .figmaSFPro(size: 16, weight: .medium)
                .foregroundStyle(Color.text.opacity(0.5))
        case .loaded:
            EmptyView()
        }
    }

    // MARK: - Search

    /// Круглая стеклянная кнопка 50 × 50 с лупой.
    private var searchButton: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { isSearching = true }
            isSearchFocused = true
        } label: {
            glassCircle(symbol: "magnifyingglass")
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Search")
    }

    /// Строка поиска 295 × 50 и кнопка закрытия над клавиатурой, как в макете.
    private var searchBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Color(hex: "1A1A1A"))
                    .frame(width: 26)
                TextField(
                    "",
                    text: $viewModel.query,
                    prompt: Text("Tests").foregroundStyle(Color(hex: "BFBFBF"))
                )
                .figmaSFPro(size: 17, weight: .medium)
                .foregroundStyle(Color.text)
                .focused($isSearchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
            }
            .padding(.leading, 11)
            .padding(.trailing, 10)
            .frame(height: Layout.searchButtonSize)
            .glassEffect(.regular.tint(.white.opacity(0.6)), in: Capsule())

            Button(action: closeSearch) {
                glassCircle(symbol: "xmark")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close search")
        }
        .padding(.leading, 21)
        .padding(.trailing, Layout.searchTrailing)
        .padding(.bottom, Layout.searchBottom)
    }

    private func glassCircle(symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 22, weight: .medium))
            .foregroundStyle(Color(hex: "454545"))
            .frame(width: Layout.searchButtonSize, height: Layout.searchButtonSize)
            .glassEffect(.regular.tint(.white.opacity(0.5)).interactive(), in: Circle())
            .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 2)
    }
}

/// «‹ Exit» из макетов тестов: SF Pro 16, прозрачность 0.7.
struct TestExitButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 3) {
                Image(systemName: "chevron.backward")
                Text("Exit")
            }
            .figmaSFPro(size: 16)
            .foregroundStyle(Color.text.opacity(0.7))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Нажатая карточка чуть уменьшается.
private struct TestCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    TestsCatalogView(service: MockTestsService())
}
