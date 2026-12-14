//
//  AuthService.swift
//  BulbApp
//

import Foundation

struct AuthTokens {
    let accessToken: String
    let refreshToken: String
}

/// Сервис `auth` (`/api/v1/auth`): регистрация в три шага, вход, ротация токенов.
protocol AuthService {
    /// Шаг 1 регистрации: на e-mail уходит 6-значный код. Повторный вызов — переотправка.
    func startRegistration(email: String) async throws
    /// Шаг 2: код меняется на одноразовый `setup_token`.
    func confirmRegistration(email: String, code: String) async throws -> String
    /// Шаг 3: создаёт аккаунт и сразу возвращает токены.
    func completeRegistration(setupToken: String, username: String, password: String) async throws -> AuthTokens
    func login(email: String, password: String) async throws -> AuthTokens
    func refresh(refreshToken: String) async throws -> AuthTokens
    func logout(refreshToken: String) async throws
    /// Запрашивает сброс пароля. Сервер отвечает одинаково для любого адреса.
    /// Пока письмо со ссылкой не сделано, одноразовый токен сброса приходит прямо
    /// в ответе — тогда он возвращается; когда письма появятся, вернётся `nil`.
    func requestPasswordReset(email: String) async throws -> String?
    /// Задаёт новый пароль по токену сброса; все сессии пользователя на сервере отзываются.
    func resetPassword(resetToken: String, newPassword: String) async throws
}

/// Ограничения полей, которые проверяет бэкенд (`binding` в dto.go).
enum AuthLimits {
    static let usernameLength = 3...32
    static let passwordLength = 8...72
}

struct LiveAuthService: AuthService {
    let api: APIClient

    private struct EmailRequest: Encodable { let email: String }
    private struct ConfirmRequest: Encodable { let email: String; let code: String }
    private struct SetupTokenResponse: Decodable { let setupToken: String }
    private struct CompleteRequest: Encodable {
        let setupToken: String
        let username: String
        let password: String
    }
    private struct LoginRequest: Encodable { let email: String; let password: String }
    private struct RefreshRequest: Encodable { let refreshToken: String }
    private struct ForgotPasswordResponse: Decodable { let resetToken: String? }
    private struct ResetPasswordRequest: Encodable { let resetToken: String; let newPassword: String }
    private struct TokenResponse: Decodable {
        let accessToken: String
        let refreshToken: String

        var tokens: AuthTokens { AuthTokens(accessToken: accessToken, refreshToken: refreshToken) }
    }

    func startRegistration(email: String) async throws {
        let _: EmptyResponse = try await api.request(
            method: "POST",
            path: "auth/register",
            body: EmailRequest(email: email)
        )
    }

    func confirmRegistration(email: String, code: String) async throws -> String {
        let response: SetupTokenResponse = try await api.request(
            method: "POST",
            path: "auth/register/confirm",
            body: ConfirmRequest(email: email, code: code)
        )
        return response.setupToken
    }

    func completeRegistration(setupToken: String, username: String, password: String) async throws -> AuthTokens {
        let response: TokenResponse = try await api.request(
            method: "POST",
            path: "auth/register/complete",
            body: CompleteRequest(setupToken: setupToken, username: username, password: password)
        )
        return response.tokens
    }

    func login(email: String, password: String) async throws -> AuthTokens {
        let response: TokenResponse = try await api.request(
            method: "POST",
            path: "auth/login",
            body: LoginRequest(email: email, password: password)
        )
        return response.tokens
    }

    func refresh(refreshToken: String) async throws -> AuthTokens {
        let response: TokenResponse = try await api.request(
            method: "POST",
            path: "auth/refresh",
            body: RefreshRequest(refreshToken: refreshToken)
        )
        return response.tokens
    }

    func logout(refreshToken: String) async throws {
        let _: EmptyResponse = try await api.request(
            method: "POST",
            path: "auth/logout",
            body: RefreshRequest(refreshToken: refreshToken)
        )
    }

    func requestPasswordReset(email: String) async throws -> String? {
        let response: ForgotPasswordResponse = try await api.request(
            method: "POST",
            path: "auth/forgot-password",
            body: EmailRequest(email: email)
        )
        return response.resetToken.flatMap { $0.isEmpty ? nil : $0 }
    }

    func resetPassword(resetToken: String, newPassword: String) async throws {
        let _: EmptyResponse = try await api.request(
            method: "POST",
            path: "auth/reset-password",
            body: ResetPasswordRequest(resetToken: resetToken, newPassword: newPassword)
        )
    }
}
