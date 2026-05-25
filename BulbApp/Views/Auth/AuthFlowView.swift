//
//  AuthFlowView.swift
//  BulbApp
//

import SwiftUI

enum AuthStep: Hashable {
    case login(email: String)
    case otp(email: String, prefilledCode: String?)
    case password(email: String, setupToken: String)
    case nickname(email: String, setupToken: String, password: String)
}

struct AuthFlowView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    @State private var path: [AuthStep] = []
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack(path: $path) {
            EmailEntryView(
                onClose: { dismiss() },
                onNext: { email in
                    Task { await sendCode(email: email) }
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
                            Task { await loginWithPassword(email: mail, password: pass) }
                        }
                    )
                case .otp(let email, let prefilled):
                    OTPCodeView(
                        email: email,
                        prefilledCode: prefilled,
                        onClose: { dismiss() },
                        onNext: { code in
                            Task { await verifyCode(email: email, code: code) }
                        },
                        onResend: {
                            Task { await sendCode(email: email, advance: false) }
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
                            Task { await completeSignup(setupToken: setupToken, username: nickname, password: password) }
                        }
                    )
                }
            }
        }
        .alert("Error", isPresented: errorBinding, presenting: errorMessage) { _ in
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { Text($0) }
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
    }

    private func sendCode(email: String, advance: Bool = true) async {
        do {
            let devCode = try await env.authService.sendCode(email: email)
            if advance {
                path.append(.otp(email: email, prefilledCode: devCode))
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func verifyCode(email: String, code: String) async {
        do {
            let token = try await env.authService.verifyCode(email: email, code: code)
            path.append(.password(email: email, setupToken: token))
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func completeSignup(setupToken: String, username: String, password: String) async {
        do {
            let tokens = try await env.authService.completeSignup(
                setupToken: setupToken,
                username: username,
                password: password
            )
            session.setTokens(access: tokens.accessToken, refresh: tokens.refreshToken)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func loginWithPassword(email: String, password: String) async {
        do {
            let tokens = try await env.authService.login(email: email, password: password)
            session.setTokens(access: tokens.accessToken, refresh: tokens.refreshToken)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    AuthFlowView()
        .environmentObject(SessionStore())
}
