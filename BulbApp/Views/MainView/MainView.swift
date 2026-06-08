//
//  MainView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.04.2026.
//

import SwiftUI

struct MainView: View {
    @Environment(\.appEnvironment) private var env

    @State private var isProfilePresented = false
    @State private var isSearchPresented = false
    @State private var isTruthOrDarePacksPresented = false
    @State private var isCreateTruthOrDarePresented = false
    @State private var comingSoonActivity: String?
    @State private var profile: UserProfile?

    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private func showComingSoon(_ activity: String) {
        comingSoonActivity = activity
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack {
                    HomeHeaderView(title: "Bulb", avatarText: profile?.avatarInitial ?? "?", onAvatarTap: {
                        isProfilePresented = true
                    })
                        .padding()
                    LazyVGrid(columns: columns, spacing: 14) {
                        GameViewButton(
                            title: "Truth or Dare",
                            image: .lips,
                            action: {
                                isTruthOrDarePacksPresented = true
                            },
                            imageOffset: .init(width: 45, height: 55),
                            imageRotation: -10.32,
                            imageSize: .init(width: 158, height: 107)
                        )
                        GameViewButton(
                            title: "Quizzes",
                            image: .thunder,
                            action: { showComingSoon("Quizzes") },
                            imageOffset: .init(width: 30, height: 15),
                            imageRotation: 17.59,
                            imageSize: .init(width: 180, height: 180),
                            isComingSoon: true
                        )

                        GameViewButton(
                            title: "Tests",
                            image: .mirror,
                            action: { showComingSoon("Tests") },
                            imageOffset: .init(width: 15, height: 30),
                            imageRotation: 4.3,
                            imageSize: .init(width: 170, height: 170),
                            isComingSoon: true
                        )

                        GameViewButton(
                            title: "Friendship book",
                            image: .rings,
                            action: { showComingSoon("Friendship book") },
                            imageOffset: .init(width: 50, height: 35),
                            imageRotation: -10.32,
                            imageSize: .init(width: 143, height: 143),
                            isComingSoon: true
                        )
                    }
                    .padding(.horizontal, 20)
                    Spacer()
                    NewFeedView(feedService: env.feedService)
                }
            }

            FloatingButtonsBar(
                onSearch: { isSearchPresented = true },
                onTruthOrDare: { isCreateTruthOrDarePresented = true },
                onTests: { showComingSoon("Tests") },
                onQuizzes: { showComingSoon("Quizzes") },
                onFriendshipBook: { showComingSoon("Friendship book") }
            )
        }
        .fullScreenCover(isPresented: $isProfilePresented) {
            ProfileView(profileService: env.profileService)
        }
        .fullScreenCover(isPresented: $isSearchPresented) {
            SearchView()
        }
        .fullScreenCover(isPresented: $isTruthOrDarePacksPresented) {
            TruthOrDarePacksView(feedService: env.feedService)
        }
        .fullScreenCover(isPresented: $isCreateTruthOrDarePresented) {
            CreateTruthOrDareView(service: env.truthOrDareCreationService)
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
        .task {
            await loadProfile()
        }
    }

    private func loadProfile() async {
        profile = try? await env.profileService.fetchCurrentProfile()
    }
}

#Preview {
    MainView()
}
