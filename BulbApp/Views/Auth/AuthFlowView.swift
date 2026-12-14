//
//  AuthFlowView.swift
//  BulbApp
//

import SwiftUI

struct AuthAtTop: PreferenceKey {
    static let defaultValue = true
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = nextValue() }
}

enum AuthStep: Hashable {
    case login(email: String)
    case otp(email: String)
    case password(email: String, setupToken: String)
    case nickname(email: String, setupToken: String, password: String)
    case forgotPassword(email: String)
    case newPassword(email: String, resetToken: String)
    case resetLinkSent(email: String)
}

struct AuthFlowView: View {
    enum Mode {
        /// Регистрация и вход — с экрана e-mail.
        case signIn
        /// Сброс пароля из профиля — сразу с экрана сброса.
        case resetPassword
    }

    var mode: Mode = .signIn

    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    @State private var atTop = true
    @State private var path: [AuthStep] = []
    @State private var requestState = AuthRequestState()

    var body: some View {
        NavigationStack(path: $path) {
            root
            .navigationDestination(for: AuthStep.self) { step in
                switch step {
                case .login(let email):
                    LoginPasswordView(
                        initialEmail: email,
                        onClose: { dismiss() },
                        onNext: { mail, pass in
                            perform { try await loginWithPassword(email: mail, password: pass) }
                        },
                        onForgotPassword: { mail in
                            path.append(.forgotPassword(email: mail))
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
                case .forgotPassword(let email):
                    forgotPasswordView(initialEmail: email, showsBack: true)
                case .newPassword(let email, let resetToken):
                    CreatePasswordView(
                        title: "New password",
                        subtitle: "Set a new password for \(email). You'll be logged out on your other devices.",
                        step: nil,
                        buttonTitle: "Save password",
                        onClose: { dismiss() },
                        onNext: { password in
                            perform {
                                try await resetPassword(email: email, resetToken: resetToken, newPassword: password)
                            }
                        }
                    )
                case .resetLinkSent(let email):
                    ResetLinkSentView(email: email, onClose: { dismiss() })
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
        .onPreferenceChange(AuthAtTop.self) { atTop = $0 }
        .interactiveCover(enabled: !requestState.isLoading, edgeBack: path.isEmpty, atTop: atTop)
        .environment(\.authRequestState, requestState)
        .environment(\.clearAuthError, { requestState.errorMessage = nil })
        // Ошибка относится к экрану, на котором случилась: при переходе её убираем.
        .onChange(of: path) {
            requestState.errorMessage = nil
        }
    }

    @ViewBuilder
    private var root: some View {
        switch mode {
        case .signIn:
            EmailEntryView(
                onClose: { dismiss() },
                onNext: { email in
                    perform { try await sendCode(email: email) }
                },
                onLogIn: { email in
                    path.append(.login(email: email))
                }
            )
        case .resetPassword:
            forgotPasswordView(initialEmail: "", showsBack: false)
        }
    }

    private func forgotPasswordView(initialEmail: String, showsBack: Bool) -> some View {
        ForgotPasswordView(
            initialEmail: initialEmail,
            showsBack: showsBack,
            onClose: { dismiss() },
            onNext: { email in
                perform { try await requestReset(email: email) }
            }
        )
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

    private func requestReset(email: String) async throws {
        if let token = try await env.authService.requestPasswordReset(email: email) {
            path.append(.newPassword(email: email, resetToken: token))
        } else {
            path.append(.resetLinkSent(email: email))
        }
    }

    /// После сброса сервер отзывает все сессии, поэтому сразу входим с новым паролем.
    private func resetPassword(email: String, resetToken: String, newPassword: String) async throws {
        do {
            try await env.authService.resetPassword(resetToken: resetToken, newPassword: newPassword)
        } catch let error as APIError where error.code == "invalid_reset_token" {
            // Токен одноразовый и живёт 30 минут — возвращаем на ввод e-mail.
            path.removeAll { if case .newPassword = $0 { true } else { false } }
            throw error
        }
        do {
            try await loginWithPassword(email: email, password: newPassword)
            if mode == .resetPassword { dismiss() }
        } catch {
            // Пароль уже сменён; если войти не вышло — на экран входа с этим e-mail.
            session.clear()
            path = [.login(email: email)]
            if mode == .resetPassword { dismiss() }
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
