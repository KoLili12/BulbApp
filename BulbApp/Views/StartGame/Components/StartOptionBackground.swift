//
//  StartOptionBackground.swift
//  BulbApp
//

import SwiftUI

extension Color {
    /// Фиолетовый акцент экрана выбора режима (#8A5ACA).
    static let startAccent = Color(red: 138 / 255, green: 90 / 255, blue: 202 / 255)
}

/// Фиолетовое внутреннее свечение выбранной опции из макета.
enum StartOptionGlow {
    /// inset 0 0 4 rgba(154,106,219,.95), inset 0 0 45 rgba(138,90,202,.6) — Safe, Truth/Dare.
    case soft
    /// То же со spread 4 и 10 — плитки Touch/Spin.
    case strong

    fileprivate var rimSpread: CGFloat { self == .strong ? 4 : 0 }
    /// Сверено с рендером макета: мягкое свечение лежит поверх «объёма»,
    /// а сильное — под ним (светлый блик и тень снизу видны поверх фиолетового).
    fileprivate var isAboveGloss: Bool { self == .soft }
    fileprivate var haloSpread: CGFloat { self == .strong ? 10 : 0 }
}

/// Подложка опции на экране выбора режима: заливка, «объём» из внутренних
/// теней и, если опция выбрана, фиолетовое свечение по краю.
struct StartOptionBackground<S: InsettableShape>: View {
    let shape: S
    var fill: Color = .backgroundButCateg
    var glow: StartOptionGlow?

    var body: some View {
        shape
            .fill(fill)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            .overlay {
                if let glow, !glow.isAboveGloss {
                    StartOptionGlowLayer(shape: shape, glow: glow)
                }
            }
            .glossyInnerShadows(shape)
            .overlay {
                if let glow, glow.isAboveGloss {
                    StartOptionGlowLayer(shape: shape, glow: glow)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: glow)
    }
}

/// Фиолетовое внутреннее свечение выбранной опции.
struct StartOptionGlowLayer<S: InsettableShape>: View {
    let shape: S
    let glow: StartOptionGlow

    var body: some View {
        ZStack {
            InnerShadowLayer(
                shape: shape,
                color: Color(red: 154 / 255, green: 106 / 255, blue: 219 / 255).opacity(0.95),
                blur: 4,
                spread: glow.rimSpread
            )
            InnerShadowLayer(
                shape: shape,
                color: .startAccent.opacity(0.6),
                blur: 45,
                spread: glow.haloSpread
            )
        }
    }
}
