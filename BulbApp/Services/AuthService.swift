//
//  AuthService.swift
//  BulbApp
//

import Foundation

struct AuthTokens {
    let accessToken: String
    let refreshToken: String
}

protocol AuthService {
    func sendCode(email: String) async throws -> String?
    func verifyCode(email: String, code: String) async throws -> String
    func completeSignup(setupToken: String, username: String, password: String) async throws -> AuthTokens
    func login(email: String, password: String) async throws -> AuthTokens
    func logout(refreshToken: String) async throws
}

struct LiveAuthService: AuthService {
    let api: APIClient

    private struct SendCodeRequest: Encodable { let email: String }
    private struct SendCodeResponse: Decodable {
        let message: String
        let code: String?
    }

    private struct VerifyCodeRequest: Encodable { let email: String; let code: String }
    private struct VerifyCodeResponse: Decodable { let setupToken: String }

    private struct CompleteSignupRequest: Encodable {
        let setupToken: String
        let username: String
        let password: String
    }
    private struct TokenResponse: Decodable {
        let accessToken: String
        let refreshToken: String
    }

    private struct LoginRequest: Encodable { let email: String; let password: String }

    private struct LogoutRequest: Encodable { let refreshToken: String }
    private struct LogoutResponse: Decodable { let message: String }

    func sendCode(email: String) async throws -> String? {
        let response: SendCodeResponse = try await api.request(
            method: "POST",
            path: "auth/send-code",
            body: SendCodeRequest(email: email)
        )
        return response.code
    }

    func verifyCode(email: String, code: String) async throws -> String {
        let response: VerifyCodeResponse = try await api.request(
            method: "POST",
            path: "auth/verify-code",
            body: VerifyCodeRequest(email: email, code: code)
        )
        return response.setupToken
    }

    func completeSignup(setupToken: String, username: String, password: String) async throws -> AuthTokens {
        let response: TokenResponse = try await api.request(
            method: "POST",
            path: "auth/complete-signup",
            body: CompleteSignupRequest(setupToken: setupToken, username: username, password: password)
        )
        return AuthTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
    }

    func login(email: String, password: String) async throws -> AuthTokens {
        let response: TokenResponse = try await api.request(
            method: "POST",
            path: "auth/login",
            body: LoginRequest(email: email, password: password)
        )
        return AuthTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
    }

    func logout(refreshToken: String) async throws {
        let _: LogoutResponse = try await api.request(
            method: "POST",
            path: "auth/logout",
            body: LogoutRequest(refreshToken: refreshToken)
        )
    }
}
