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

    init() {
        self.accessToken = UserDefaults.standard.string(forKey: Self.accessKey)
        self.refreshToken = UserDefaults.standard.string(forKey: Self.refreshKey)
    }

    func setTokens(access: String, refresh: String) {
        accessToken = access
        refreshToken = refresh
        UserDefaults.standard.set(access, forKey: Self.accessKey)
        UserDefaults.standard.set(refresh, forKey: Self.refreshKey)
    }

    func clear() {
        accessToken = nil
        refreshToken = nil
        UserDefaults.standard.removeObject(forKey: Self.accessKey)
        UserDefaults.standard.removeObject(forKey: Self.refreshKey)
    }
}
