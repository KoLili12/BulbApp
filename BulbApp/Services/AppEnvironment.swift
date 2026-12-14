//
//  AppEnvironment.swift
//  BulbApp
//

import SwiftUI

struct AppEnvironment {
    var authService: AuthService
    var profileService: ProfileService
    var truthOrDareService: TruthOrDareService
    var testsService: TestsService

    static let mock = AppEnvironment(
        authService: LiveAuthService(api: APIClient()),
        profileService: MockProfileService(),
        truthOrDareService: MockTruthOrDareService(),
        testsService: MockTestsService()
    )

    @MainActor
    static func live(session: SessionStore) -> AppEnvironment {
        let api = APIClient(sessionStore: session)
        let auth = LiveAuthService(api: api)
        return AppEnvironment(
            authService: auth,
            profileService: LiveProfileService(api: api, session: session, auth: auth),
            truthOrDareService: LiveTruthOrDareService(api: api),
            testsService: LiveTestsService(api: api)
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
