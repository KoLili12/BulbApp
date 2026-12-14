//
//  AppTheme.swift
//  BulbApp
//

import SwiftUI
import Combine
import UIKit

/// Тема оформления: как в системе, либо принудительно светлая или тёмная.
enum AppTheme: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var systemImage: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max"
        case .dark: "moon"
        }
    }

    /// Следующая тема по кругу — строка настроек переключает их тапом.
    var next: AppTheme {
        let all = Self.allCases
        let index = all.firstIndex(of: self) ?? 0
        return all[(index + 1) % all.count]
    }

    fileprivate var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Хранит выбранную тему в UserDefaults и применяет её к окнам приложения.
///
/// Тема ставится через `overrideUserInterfaceStyle` окна, а не через
/// `preferredColorScheme`: так она сразу доходит и до уже открытых
/// `fullScreenCover` (профиль, где её и переключают), и возврат к системной
/// не требует пересоздавать экран.
@MainActor
final class ThemeStore: ObservableObject {
    static let shared = ThemeStore()

    @Published private(set) var theme: AppTheme

    private let defaults: UserDefaults
    private let themeKey = "app.theme"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        theme = defaults.string(forKey: themeKey).flatMap(AppTheme.init(rawValue:)) ?? .system
    }

    func select(_ theme: AppTheme) {
        self.theme = theme
        defaults.set(theme.rawValue, forKey: themeKey)
        apply(animated: true)
    }

    /// Применяет тему ко всем окнам. Вызывается при старте и при смене темы.
    func apply(animated: Bool = false) {
        let style = theme.interfaceStyle
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)

        for window in windows where window.overrideUserInterfaceStyle != style {
            guard animated else {
                window.overrideUserInterfaceStyle = style
                continue
            }
            UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve) {
                window.overrideUserInterfaceStyle = style
            }
        }
    }
}

extension Color {
    /// Цвет, который сам переключается между светлой и тёмной темой.
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traits in
            UIColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    /// То же по hex-значениям.
    init(lightHex: String, darkHex: String) {
        self.init(light: Color(hex: lightHex), dark: Color(hex: darkHex))
    }

    /// Заливка выбранной опции и активного поля (#EFEFEF в светлой теме).
    static let surfaceSelected = Color(lightHex: "EFEFEF", darkHex: "2A2A2F")

    /// Светлый блик сверху у «объёмных» элементов. На тёмной подложке блик
    /// из светлого макета (40% белого) выглядит как полоса, поэтому он мягче.
    static let glossHighlight = Color(light: .white.opacity(0.4), dark: .white.opacity(0.14))

    /// Тёмная тень снизу у «объёмных» элементов.
    static let glossShade = Color(light: .black.opacity(0.25), dark: .black.opacity(0.4))

    /// Тонкая линия-разделитель.
    static let hairline = Color(light: .black.opacity(0.5), dark: .white.opacity(0.22))
}
