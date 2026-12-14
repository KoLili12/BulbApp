//
//  AuthScreenContainer.swift
//  BulbApp
//

import SwiftUI

/// Состояние запроса текущего шага регистрации/входа. Выставляет `AuthFlowView`,
/// читают кнопка (крутилка) и контейнер (текст ошибки под полями).
struct AuthRequestState: Equatable {
    var isLoading = false
    var errorMessage: String?
}

private struct AuthRequestStateKey: EnvironmentKey {
    static let defaultValue = AuthRequestState()
}

private struct ClearAuthErrorKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var authRequestState: AuthRequestState {
        get { self[AuthRequestStateKey.self] }
        set { self[AuthRequestStateKey.self] = newValue }
    }

    /// Убирает текст ошибки, как только пользователь начал исправлять ввод.
    var clearAuthError: () -> Void {
        get { self[ClearAuthErrorKey.self] }
        set { self[ClearAuthErrorKey.self] = newValue }
    }
}

/// Каркас экранов входа и регистрации в стиле экрана «Choose mode»:
/// шапка с «назад» и крестиком, прогресс шагов, заголовок, поля и кнопка,
/// которая держится над клавиатурой.
struct AuthScreenContainer<Content: View, Footer: View>: View {
    let title: String
    var subtitle: Text?
    /// Шаг регистрации: (текущий, всего). `nil` — без индикатора.
    var step: (current: Int, total: Int)?
    var showsBack = true
    let onClose: () -> Void
    @ViewBuilder var content: () -> Content
    @ViewBuilder var footer: () -> Footer

    @Environment(\.dismiss) private var dismiss
    @Environment(\.authRequestState) private var requestState

    @State private var atTop = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                    .padding(.top, 13)

                if let step {
                    StepProgress(current: step.current, total: step.total)
                        .padding(.top, 20)
                }

                Text(title)
                    .figmaSFPro(size: 28, weight: .bold)
                    .foregroundStyle(Color.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, step == nil ? 28 : 24)

                if let subtitle {
                    subtitle
                        .figmaSFPro(size: 17)
                        .foregroundStyle(Color.text.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }

                content()
                    .padding(.top, 32)

                if let error = requestState.errorMessage {
                    Label(error, systemImage: "exclamationmark.circle.fill")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.authError)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                        .padding(.horizontal, 4)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 24)
            .animation(.easeInOut(duration: 0.2), value: requestState.errorMessage)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollBounceBehavior(.basedOnSize)
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y <= -geometry.contentInsets.top + 1
        } action: { _, top in
            atTop = top
        }
        .safeAreaInset(edge: .bottom) {
            footer()
                .padding(.horizontal, 30)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(Color.backMain)
        }
        .background(Color.backMain.ignoresSafeArea())
        .preference(key: AuthAtTop.self, value: atTop)
        .background {
            if showsBack { InteractiveBack(enabled: !requestState.isLoading) }
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var topBar: some View {
        HStack {
            if showsBack {
                iconButton("chevron.backward") { dismiss() }
                    .offset(x: -11.5)
            }
            Spacer()
            iconButton("xmark", action: onClose)
                .offset(x: 11.5)
        }
        .frame(height: 44)
    }

    private func iconButton(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.text.opacity(0.7))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

extension AuthScreenContainer where Footer == EmptyView {
    init(
        title: String,
        subtitle: Text? = nil,
        step: (current: Int, total: Int)? = nil,
        showsBack: Bool = true,
        onClose: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.init(
            title: title,
            subtitle: subtitle,
            step: step,
            showsBack: showsBack,
            onClose: onClose,
            content: content,
            footer: { EmptyView() }
        )
    }
}

/// Полоски прогресса регистрации.
private struct StepProgress: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...total, id: \.self) { index in
                Capsule()
                    .fill(index <= current ? Color.startAccent : Color.text.opacity(0.1))
                    .frame(height: 5)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Step \(current) of \(total)")
    }
}

extension Color {
    static let authError = Color(red: 0.86, green: 0.2, blue: 0.27)
    static let authSuccess = Color(red: 0.36, green: 0.62, blue: 0.1)
}

/// Подзаголовок с выделенным фрагментом (например, e-mail).
func authSubtitle(_ text: String, highlighting value: String) -> Text {
    Text(text) + Text(value).foregroundStyle(Color.text).fontWeight(.semibold)
}
