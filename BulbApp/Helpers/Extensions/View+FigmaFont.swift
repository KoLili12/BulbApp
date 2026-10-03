//
//  View+FigmaFont.swift
//  BulbApp
//

import SwiftUI

extension View {
    /// Системный SF Pro с метриками как в Figma. iOS по умолчанию поджимает
    /// SF Pro трекингом (−0.43…−0.45 pt на 17–20 pt), а Figma рисует его
    /// без трекинга — без компенсации строки уже макета на ~4 % и иначе переносятся.
    func figmaSFPro(size: CGFloat, weight: Font.Weight = .regular) -> some View {
        font(.system(size: size, weight: weight))
            .tracking(Self.defaultSFTracking(size: size))
    }

    /// Трекинг SF Pro, который iOS применяет на этом кегле (таблица из HIG, Typography),
    /// с обратным знаком. Пока заведены только кегли, которые есть в макетах.
    private static func defaultSFTracking(size: CGFloat) -> CGFloat {
        switch size {
        case 17: 0.43
        case 18: 0.44
        case 19, 20: 0.45
        default: 0
        }
    }
}
