//
//  Avatar.swift
//  BulbApp
//
//  Created by Николай Жирнов on 22.09.2026.
//

import SwiftUI
import Combine

/// Иконка аватара — набор из макета выбора аватара.
enum AvatarIcon: String, CaseIterable, Identifiable, Codable {
    case walker
    case surfboard
    case alien
    case teddy
    case daisy
    case mushroom
    case maneki

    var id: String { rawValue }

    var image: ImageResource {
        switch self {
        case .walker: .walker
        case .surfboard: .surfboard
        case .alien: .alien
        case .teddy: .teddy
        case .daisy: .daisy
        case .mushroom: .mushroom
        case .maneki: .maneki
        }
    }
}

/// Цвет подложки аватара — пастельная палитра. Цвета идут по цветовому кругу:
/// лента выбора зациклена, и последний цвет плавно переходит в первый.
/// Порядок можно менять свободно — в UserDefaults хранится `rawValue`.
enum AvatarColor: String, CaseIterable, Identifiable, Codable {
    case pink
    case coral
    case peach
    case khaki
    case lemon
    case lime
    case green
    case mint
    case aqua
    case sky
    case periwinkle
    case lilac
    case purple
    case orchid

    var id: String { rawValue }

    var hex: String {
        switch self {
        case .pink: "FFB3C7"
        case .coral: "FFA99E"
        case .peach: "FFC9A3"
        case .khaki: "C2B280"
        case .lemon: "FFE89A"
        case .lime: "CFE58A"
        case .green: "8ACE87"
        case .mint: "A2E4C9"
        case .aqua: "9ADFE6"
        case .sky: "A5CFFF"
        case .periwinkle: "8B9CFF"
        case .lilac: "CAA2FF"
        case .purple: "9E4DD4"
        case .orchid: "F0A8E8"
        }
    }

    var color: Color { Color(hex: hex) }
}

/// Выбранный аватар: иконка плюс цвет подложки.
struct Avatar: Codable, Hashable {
    var icon: AvatarIcon
    var color: AvatarColor

    static let `default` = Avatar(icon: .alien, color: .lilac)
}

/// Локальное хранилище аватара — иконка и цвет живут в UserDefaults,
/// на бэкенд не уходят.
@MainActor
final class AvatarStore: ObservableObject {
    static let shared = AvatarStore()

    @Published private(set) var avatar: Avatar

    private let defaults: UserDefaults
    private let iconKey = "avatar.icon"
    private let colorKey = "avatar.color"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let icon = defaults.string(forKey: iconKey).flatMap(AvatarIcon.init(rawValue:))
        let color = defaults.string(forKey: colorKey).flatMap(AvatarColor.init(rawValue:))
        avatar = Avatar(
            icon: icon ?? Avatar.default.icon,
            color: color ?? Avatar.default.color
        )
    }

    func save(_ avatar: Avatar) {
        self.avatar = avatar
        defaults.set(avatar.icon.rawValue, forKey: iconKey)
        defaults.set(avatar.color.rawValue, forKey: colorKey)
    }
}
