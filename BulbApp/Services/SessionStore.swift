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

    // Старые ключи принадлежат локальному серверу.
    private static let keyPrefix = APIClient.usesLocalServer ? "balb." : "balb.api.balb.app."
    private static let accessKey = keyPrefix + "access_token"
    private static let refreshKey = keyPrefix + "refresh_token"

    /// Идущее обновление токенов. Refresh-токен одноразовый (ротация на бэкенде),
    /// поэтому параллельные 401 ждут одно общее обновление, а не шлют свои.
    private var refreshTask: Task<Void, Error>?

    /// Токены живут в Keychain, а не в UserDefaults: plist с настройками
    /// не шифруется отдельно и попадает в резервные копии.
    private let keychain: KeychainStore

    init(keychain: KeychainStore = KeychainStore()) {
        self.keychain = keychain
        Self.migrateFromUserDefaults(into: keychain)
        self.accessToken = keychain.string(forKey: Self.accessKey)
        self.refreshToken = keychain.string(forKey: Self.refreshKey)
    }

    /// Разовый перенос токенов, сохранённых прошлыми версиями в UserDefaults,
    /// чтобы после обновления приложения пользователя не выкинуло из аккаунта.
    private static func migrateFromUserDefaults(into keychain: KeychainStore) {
        let defaults = UserDefaults.standard
        for key in [accessKey, refreshKey] {
            guard let legacy = defaults.string(forKey: key) else { continue }
            if keychain.string(forKey: key) == nil {
                keychain.set(legacy, forKey: key)
            }
            defaults.removeObject(forKey: key)
        }
    }

    func setTokens(_ tokens: AuthTokens) {
        accessToken = tokens.accessToken
        refreshToken = tokens.refreshToken
        keychain.set(tokens.accessToken, forKey: Self.accessKey)
        keychain.set(tokens.refreshToken, forKey: Self.refreshKey)
    }

    func clear() {
        refreshTask?.cancel()
        refreshTask = nil
        accessToken = nil
        refreshToken = nil
        keychain.remove(forKey: Self.accessKey)
        keychain.remove(forKey: Self.refreshKey)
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
