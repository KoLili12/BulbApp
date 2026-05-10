//
//  MainView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.04.2026.
//

import SwiftUI

struct MainView: View {
    @Environment(\.appEnvironment) private var env
    
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        ScrollView {

            VStack {
                HomeHeaderView(title: "Bulb", avatarImage: ._1, onAvatarTap: {})
                    .padding()
                LazyVGrid(columns: columns, spacing: 14) {
                    GameViewButton(
                        title: "Truth or Dare",
                        image: .lips,
                        action: {
                            // TODO: add action
                        },
                        imageOffset: .init(width: 45, height: 55),
                        imageRotation: -10.32,
                        imageSize: .init(width: 158, height: 107)
                    )
                    GameViewButton(
                        title: "Quizzes",
                        image: .thunder,
                        action: {
                            // TODO: add action
                        },
                        imageOffset: .init(width: 30, height: 15),
                        imageRotation: 17.59,
                        imageSize: .init(width: 180, height: 180)
                    )
                    
                    GameViewButton(
                        title: "Tests",
                        image: .mirror,
                        action: {
                            // TODO: add action
                        },
                        imageOffset: .init(width: 15, height: 30),
                        imageRotation: 4.3,
                        imageSize: .init(width: 170, height: 170)
                    )
                    
                    GameViewButton(
                        title: "Friendship book",
                        image: .rings,
                        action: {
                            // TODO: add action
                        },
                        imageOffset: .init(width: 50, height: 35),
                        imageRotation: -10.32,
                        imageSize: .init(width: 143, height: 143)
                    )
                }
                .padding(.horizontal, 20)
                Spacer()
                NewFeedView(feedService: env.feedService)
            }
        }
    }
}

#Preview {
    MainView()
}
