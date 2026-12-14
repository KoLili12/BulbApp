//
//  MainView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.04.2026.
//

import SwiftUI

struct MainView: View {
    @Environment(\.appEnvironment) private var env

    @Environment(\.locale) private var locale
    @Environment(\.scenePhase) private var scenePhase
    @State private var syncedLanguage: TestLanguage?
    @State private var isProfilePresented = false
    @State private var isTruthOrDarePresented = false
    @State private var isTestGamePresented = false
    @State private var isCodeNamesPresented = false
    @State private var comingSoonActivity: String?

    /// Размеры из макета (iPhone 15 Pro, 393 × 852).
    private enum Layout {
        static let heroHeight: CGFloat = 485
        static let sheetCornerRadius: CGFloat = 52
        static let gridSpacing: CGFloat = 13
        static let horizontalPadding: CGFloat = 20
        static let profileButtonTop: CGFloat = 47
        static let profileButtonTrailing: CGFloat = 17
    }

    private let columns = [
        GridItem(.flexible(), spacing: Layout.gridSpacing),
        GridItem(.flexible(), spacing: Layout.gridSpacing)
    ]

    private func showComingSoon(_ activity: String) {
        comingSoonActivity = activity
    }

    var body: some View {
        NavigationStack {
            root
                .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var root: some View {
        ZStack(alignment: .topTrailing) {
            // Экран помещается целиком, поэтому без прокрутки.
            VStack(spacing: 0) {
                MainHeroCarousel(
                    slides: MainHeroSlide.all,
                    bottomOverlap: Layout.sheetCornerRadius
                )
                .frame(height: Layout.heroHeight + Layout.sheetCornerRadius)

                categoriesSheet
                    .padding(.top, -Layout.sheetCornerRadius)

                Spacer(minLength: 0)
            }

            ProfileAlienButton { isProfilePresented = true }
                .padding(.top, Layout.profileButtonTop)
                .padding(.trailing, Layout.profileButtonTrailing)
        }
        .ignoresSafeArea(edges: .top)
        .background(Color.backMain)
        .task(id: scenePhase == .active ? TestLanguage(locale) : nil) {
            let language = TestLanguage(locale)
            guard scenePhase == .active, syncedLanguage != language else { return }
            // При сбое повторим при следующей активации, не блокируя меню игр.
            do {
                try await env.testsService.setLanguage(language)
                syncedLanguage = language
            } catch {
                syncedLanguage = nil
            }
        }
        .fullScreenCover(isPresented: $isProfilePresented) {
            ProfileView(profileService: env.profileService)
        }
        .fullScreenCover(isPresented: $isTruthOrDarePresented) {
            StartGameView(service: env.truthOrDareService)
        }
        .navigationDestination(isPresented: $isTestGamePresented) {
            TestsCatalogView(service: env.testsService)
                .navigationBarBackButtonHidden()
                .toolbar(.hidden, for: .navigationBar)
        }
        .fullScreenCover(isPresented: $isCodeNamesPresented) {
            CodeNamesView()
        }
        .alert(
            "Coming soon",
            isPresented: Binding(
                get: { comingSoonActivity != nil },
                set: { if !$0 { comingSoonActivity = nil } }
            ),
            presenting: comingSoonActivity
        ) { _ in
            Button("Got it", role: .cancel) { comingSoonActivity = nil }
        } message: { activity in
            Text("\(activity) will be available in upcoming updates. Stay tuned!")
        }
    }

    /// Белая подложка со скруглённым верхом и сеткой категорий.
    private var categoriesSheet: some View {
        LazyVGrid(columns: columns, spacing: Layout.gridSpacing) {
            GameViewButton(
                title: "Truth or Dare",
                image: .lips,
                action: { isTruthOrDarePresented = true },
                imageOffset: .init(width: 33.25, height: 37.4),
                imageRotation: -10.32,
                imageSize: .init(width: 150.58, height: 102.48)
            )

            GameViewButton(
                title: "Tests",
                image: .mirror,
                action: { isTestGamePresented = true },
                imageOffset: .init(width: 4.65, height: 46.15),
                imageRotation: 4.3,
                imageSize: .init(width: 206.39, height: 206.39)
            )

            GameViewButton(
                title: "CodeNames",
                image: .rings,
                action: { isCodeNamesPresented = true },
                imageOffset: .init(width: 28.5, height: 25),
                imageRotation: 0,
                imageSize: .init(width: 143, height: 143)
            )

            GameViewButton(
                title: "Confess",
                image: .hat,
                action: { showComingSoon("Confess") },
                imageOffset: .init(width: 29.47, height: 32.97),
                imageRotation: 15.39,
                imageSize: .init(width: 169.29, height: 169.29),
                imageMirrored: true
            )
        }
        .padding(.horizontal, Layout.horizontalPadding)
        .padding(.top, Layout.horizontalPadding)
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: Layout.sheetCornerRadius,
                topTrailingRadius: Layout.sheetCornerRadius,
                style: .continuous
            )
            .fill(Color.backMain)
        )
    }
}

/// Кнопка профиля в правом верхнем углу — показывает выбранный аватар.
struct ProfileAlienButton: View {
    let action: () -> Void

    @ObservedObject private var avatarStore = AvatarStore.shared

    var body: some View {
        Button(action: action) {
            ProfileAvatarView(avatar: avatarStore.avatar, size: 40)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MainView()
}
