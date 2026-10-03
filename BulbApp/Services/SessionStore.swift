//
//  SessionStore.swift
//  BulbApp
//

import Foundation
import Combine

@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var accessToken: String?
    @Published private(set) var refreshToken: String?

    var isAuthenticated: Bool { accessToken != nil }

    private static let accessKey = "balb.access_token"
    private static let refreshKey = "balb.refresh_token"

    /// Идущее обновление токенов. Refresh-токен одноразовый (ротация на бэкенде),
    /// поэтому параллельные 401 ждут одно общее обновление, а не шлют свои.
    private var refreshTask: Task<Void, Error>?

    init() {
        self.accessToken = UserDefaults.standard.string(forKey: Self.accessKey)
        self.refreshToken = UserDefaults.standard.string(forKey: Self.refreshKey)
    }

    func setTokens(_ tokens: AuthTokens) {
        accessToken = tokens.accessToken
        refreshToken = tokens.refreshToken
        UserDefaults.standard.set(tokens.accessToken, forKey: Self.accessKey)
        UserDefaults.standard.set(tokens.refreshToken, forKey: Self.refreshKey)
    }

    func clear() {
        refreshTask?.cancel()
        refreshTask = nil
        accessToken = nil
        refreshToken = nil
        UserDefaults.standard.removeObject(forKey: Self.accessKey)
        UserDefaults.standard.removeObject(forKey: Self.refreshKey)
    }

    /// Меняет refresh-токен на новую пару. Если бэкенд токен не принял,
    /// сессия сбрасывается (пользователь попадает на экран входа) и летит
    /// `APIError.unauthorized`; сетевые ошибки пробрасываются как есть —
    /// из-за пропавшей сети из аккаунта не выкидывает.
    func refreshTokens(using api: APIClient) async throws {
        if let refreshTask {
            return try await refreshTask.value
        }
        guard let refreshToken else {
            clear()
            throw APIError.unauthorized
        }

        let task = Task {
            do {
                setTokens(try await LiveAuthService(api: api).refresh(refreshToken: refreshToken))
            } catch APIError.http {
                clear()
                throw APIError.unauthorized
            }
        }
        refreshTask = task
        defer { refreshTask = nil }
        try await task.value
    }
}
