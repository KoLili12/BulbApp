//
//  AuthFlowView.swift
//  BulbApp
//

import SwiftUI

enum AuthStep: Hashable {
    case login(email: String)
    case otp(email: String)
    case password(email: String, setupToken: String)
    case nickname(email: String, setupToken: String, password: String)
}

struct AuthFlowView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    @State private var path: [AuthStep] = []
    @State private var requestState = AuthRequestState()

    var body: some View {
        NavigationStack(path: $path) {
            EmailEntryView(
                onClose: { dismiss() },
                onNext: { email in
                    perform { try await sendCode(email: email) }
                },
                onLogIn: { email in
                    path.append(.login(email: email))
                }
            )
            .navigationDestination(for: AuthStep.self) { step in
                switch step {
                case .login(let email):
                    LoginPasswordView(
                        initialEmail: email,
                        onClose: { dismiss() },
                        onNext: { mail, pass in
                            perform { try await loginWithPassword(email: mail, password: pass) }
                        }
                    )
                case .otp(let email):
                    OTPCodeView(
                        email: email,
                        onClose: { dismiss() },
                        onNext: { code in
                            perform { try await verifyCode(email: email, code: code) }
                        },
                        onResend: {
                            perform { try await sendCode(email: email, advance: false) }
                        }
                    )
                case .password(let email, let setupToken):
                    CreatePasswordView(
                        onClose: { dismiss() },
                        onNext: { password in
                            path.append(.nickname(email: email, setupToken: setupToken, password: password))
                        }
                    )
                case .nickname(_, let setupToken, let password):
                    NicknameView(
                        onClose: { dismiss() },
                        onComplete: { nickname in
                            perform {
                                try await completeSignup(setupToken: setupToken, username: nickname, password: password)
                            }
                        }
                    )
                }
            }
        }
        .environment(\.authRequestState, requestState)
        .environment(\.clearAuthError, { requestState.errorMessage = nil })
        // Ошибка относится к экрану, на котором случилась: при переходе её убираем.
        .onChange(of: path) {
            requestState.errorMessage = nil
        }
    }

    /// Запускает запрос шага: крутилка на кнопке, ошибка — текстом под полями.
    private func perform(_ operation: @escaping () async throws -> Void) {
        guard !requestState.isLoading else { return }
        requestState = AuthRequestState(isLoading: true)
        Task {
            do {
                try await operation()
                requestState.isLoading = false
            } catch {
                requestState = AuthRequestState(errorMessage: error.localizedDescription)
            }
        }
    }

    private func sendCode(email: String, advance: Bool = true) async throws {
        do {
            try await env.authService.startRegistration(email: email)
            if advance {
                path.append(.otp(email: email))
            }
        } catch APIError.http(_, "email_taken", _) where advance {
            // Аккаунт уже есть — сразу на вход с этим e-mail.
            path.append(.login(email: email))
        }
    }

    private func verifyCode(email: String, code: String) async throws {
        let token = try await env.authService.confirmRegistration(email: email, code: code)
        path.append(.password(email: email, setupToken: token))
    }

    private func completeSignup(setupToken: String, username: String, password: String) async throws {
        do {
            let tokens = try await env.authService.completeRegistration(
                setupToken: setupToken,
                username: username,
                password: password
            )
            session.setTokens(tokens)
        } catch let error as APIError where error.code == "invalid_setup_token" {
            // Одноразовый токен регистрации истёк — начинаем с e-mail заново.
            path.removeAll()
            throw error
        }
    }

    private func loginWithPassword(email: String, password: String) async throws {
        let tokens = try await env.authService.login(email: email, password: password)
        session.setTokens(tokens)
    }
}

#Preview {
    AuthFlowView()
        .environmentObject(SessionStore())
}
