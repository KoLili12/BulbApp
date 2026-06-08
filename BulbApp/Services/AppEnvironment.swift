//
//  AppEnvironment.swift
//  BulbApp
//

import SwiftUI

struct AppEnvironment {
    var feedService: FeedService
    var gameService: GameService
    var profileService: ProfileService
    var authService: AuthService
    var truthOrDareCreationService: TruthOrDareCreationService

    static let mock = AppEnvironment(
        feedService: MockFeedService(),
        gameService: MockGameService(),
        profileService: MockProfileService(),
        authService: LiveAuthService(api: APIClient()),
        truthOrDareCreationService: MockTruthOrDareCreationService()
    )

    @MainActor
    static func live(session: SessionStore) -> AppEnvironment {
        let api = APIClient(sessionStore: session)
        let auth = LiveAuthService(api: api)
        return AppEnvironment(
            feedService: LiveFeedService(api: api),
            gameService: LiveGameService(api: api),
            profileService: LiveProfileService(api: api, session: session, auth: auth),
            authService: auth,
            truthOrDareCreationService: LiveTruthOrDareCreationService(api: api)
        )
    }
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
