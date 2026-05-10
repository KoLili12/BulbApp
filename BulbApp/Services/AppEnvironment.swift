//
//  AppEnvironment.swift
//  BulbApp
//

import SwiftUI

struct AppEnvironment {
    var feedService: FeedService
    var gameService: GameService

    static let mock = AppEnvironment(
        feedService: MockFeedService(),
        gameService: MockGameService()
    )
}

private struct AppEnvironmentKey: EnvironmentKey {
    static let defaultValue: AppEnvironment = .mock
}

extension EnvironmentValues {
    var appEnvironment: AppEnvironment {
        get { self[AppEnvironmentKey.self] }
        set { self[AppEnvironmentKey.self] = newValue }
    }
}
