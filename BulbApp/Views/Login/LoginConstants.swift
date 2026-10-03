//
//  LoginConstants.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.03.2026.
//

import SwiftUI

enum LoginConstants {
    static let phrases = [
        "break the ice",
        "when was last time u cried?",
        "what makes you happy?",
        "tell me a secret"
    ]

    enum Timing {
        static let typingDelay: Duration = .milliseconds(70)
        static let pauseAfterPhrase: Duration = .seconds(1.5)
        static let pauseBetweenPhrases: Duration = .milliseconds(300)
        static let cursorBlink: Duration = .milliseconds(530)
    }

    /// Фиолетовый из макета (#8A5ACA, фон Dare и кнопка «start») — общий для фона экрана и кнопки e-mail.
    static let accent = Color.startAccent

    enum Layout {
        static let horizontalPadding: CGFloat = 24
        static let buttonPadding: CGFloat = 26
        static let authBlockRadius: CGFloat = 36
    }
}
