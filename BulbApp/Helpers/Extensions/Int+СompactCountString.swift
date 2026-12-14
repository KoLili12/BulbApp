//
//  Int+parseViews.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.04.2026.
//

import Foundation

extension Int {
    var compactCountString: String {
        if self >= 1_000_000 {
            return String(format: "%.1fM", Double(self) / 1_000_000)
        } else if self >= 1_000 {
            return String(format: "%.1fK", Double(self) / 1_000)
        } else {
            return "\(self)"
        }
    }
}
