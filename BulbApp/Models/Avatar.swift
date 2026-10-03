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

/// Цвет подложки аватара — палитра из макета.
enum AvatarColor: String, CaseIterable, Identifiable, Codable {
    case khaki
    case lilac
    case periwinkle
    case green
    case purple

    var id: String { rawValue }

    var hex: String {
        switch self {
        case .khaki: "C2B280"
        case .lilac: "CAA2FF"
        case .periwinkle: "8B9CFF"
        case .green: "8ACE87"
        case .purple: "9E4DD4"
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
