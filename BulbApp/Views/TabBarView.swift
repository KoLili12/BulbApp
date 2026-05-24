//
//  TabBarView.swift
//  BulbApp
//

import SwiftUI

struct TabBarView: View {
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()

        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(red: 0.27, green: 0.27, blue: 0.27, alpha: 1)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(red: 0.27, green: 0.27, blue: 0.27, alpha: 1)
        ]

        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(red: 0.4, green: 0.6, blue: 0, alpha: 1)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(red: 0.4, green: 0.6, blue: 0, alpha: 1)
        ]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    var body: some View {
        TabView {
            Tab("Feed", systemImage: "house.fill") {
                NewFeedView(feedService: MockFeedService())
            }
            Tab("MyGames", systemImage: "gamecontroller.fill") {
                StartGameView(packID: Pack.mockForYou[0].id, gameService: MockGameService())
            }
            Tab(role: .search) {
                SearchView()
            }
        }
    }
}

#Preview {
    TabBarView()
}
