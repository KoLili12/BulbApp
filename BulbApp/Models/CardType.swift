//
//  CardType.swift
//  BulbApp
//

import Foundation

/// Тип карточки — как в API truth-or-dare: `1` truth, `2` dare.
enum CardType: Int, Codable, Hashable, CaseIterable {
    case truth = 1
    case dare = 2

    var title: String {
        switch self {
        case .truth: "Truth"
        case .dare: "Dare"
        }
    }
}

/// Интенсивность карточки: `1` safe, `2` wild. Её выставляет модерация —
/// пока карточку не проверили, бэкенд отдаёт `3` (`pending`).
enum CardIntensity: Int, Codable, Hashable {
    case safe = 1
    case wild = 2
    case pending = 3
}

/// Язык карточки. Бэкенд поддерживает только эти; по умолчанию — английский.
enum CardLocale: String, Codable, Hashable, CaseIterable {
    case ru, en, de, fr

    /// Язык устройства, если бэкенд его поддерживает, иначе английский.
    static var current: CardLocale {
        Locale.current.language.languageCode.flatMap { CardLocale(rawValue: $0.identifier) } ?? .en
    }
}
