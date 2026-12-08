//
//  CodeNamesTileView.swift
//  BulbApp
//

import SwiftUI

/// Цвета игры на ассоциации — значения из макета «CodeNames».
enum CodeNamesPalette {
    static let purple = Color(hex: "8A5ACA")
    /// Зелёный плиток (рамка и свечение).
    static let green = Color(hex: "ABD73C")
    /// Зелёный в колонке счёта (точка и плашка команды).
    static let panelGreen = Color(hex: "ADDC32")
    static let neutralStroke = Color(hex: "7D7D7D")
    static let neutralGlow = Color(hex: "777777")
    static let assassin = Color(hex: "FF0202")
    /// Кнопка «show».
    static let showButton = Color(lightHex: "F2D9FF", darkHex: "3A2D52")

    /// Цвет команды в колонке справа.
    static func color(for team: CodeNamesTeam) -> Color {
        team == .purple ? purple : panelGreen
    }

    /// Рамка плитки (в макете — с прозрачностью 0.8).
    static func stroke(for role: CodeNamesRole) -> Color {
        switch role {
        case .team(.purple): purple
        case .team(.green): green
        case .neutral: neutralStroke
        case .assassin: assassin
        }
    }

    /// Внутреннее свечение плитки (в макете — с прозрачностью 0.4).
    static func glow(for role: CodeNamesRole) -> Color {
        role == .neutral ? neutralGlow : stroke(for: role)
    }
}

/// Плитка со словом, 100 × 68 по макету.
/// Закрытая — белая с объёмом; видимая капитану по ключу или открытая — ещё и с рамкой
/// и внутренним свечением цвета владельца. Открытая отличается «нажатой» тенью (`final`).
struct CodeNamesTileView: View {
    static let size = CGSize(width: 100, height: 68)

    let card: CodeNamesCard
    let showsKey: Bool
    let isEnabled: Bool
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 22)

    private var showsRole: Bool { card.isRevealed || showsKey }

    var body: some View {
        Button(action: action) {
            Text(card.word)
                .figmaSFPro(size: 14, weight: .medium)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(Color.text.opacity(0.9))
                .padding(.horizontal, 8)
                .frame(width: Self.size.width, height: Self.size.height)
                .background(background)
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        // Не `.disabled`: он приглушает текст, а открытые слова по макету остаются чёрными.
        .allowsHitTesting(isEnabled && !card.isRevealed)
        .accessibilityLabel(accessibilityText)
    }

    private var background: some View {
        // Открытая плитка — тени `final`, остальные — `main_effect`.
        let pressed = card.isRevealed
        return shape
            .fill(Color.backMain)
            .shadow(
                color: .black.opacity(pressed ? 0.15 : 0.16),
                radius: pressed ? 7.5 : 5,
                y: pressed ? 4 : 2
            )
            .overlay {
                if showsRole {
                    InnerShadowLayer(
                        shape: shape,
                        color: CodeNamesPalette.glow(for: card.role).opacity(0.4),
                        blur: 37.5,
                        spread: 11
                    )
                }
            }
            .overlay {
                InnerShadowLayer(
                    shape: shape,
                    color: .black.opacity(pressed ? 0.15 : 0.1),
                    y: -4,
                    blur: pressed ? 4 : 2
                )
            }
            .overlay { InnerShadowLayer(shape: shape, color: .white.opacity(0.4), y: 4, blur: 4) }
            .overlay {
                if showsRole {
                    shape.strokeBorder(CodeNamesPalette.stroke(for: card.role).opacity(0.8), lineWidth: 2)
                }
            }
    }

    private var accessibilityText: String {
        guard showsRole else { return card.word }
        let owner: String
        switch card.role {
        case .team(.purple): owner = "purple"
        case .team(.green): owner = "green"
        case .neutral: owner = "neutral"
        case .assassin: owner = "assassin"
        }
        return "\(card.word), \(owner)"
    }
}
