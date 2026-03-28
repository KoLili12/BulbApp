//
//  LoginConstants.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.03.2026.
//

import Foundation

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

    enum Layout {
        static let horizontalPadding: CGFloat = 24
        static let buttonPadding: CGFloat = 26
        static let buttonHeight: CGFloat = 50
        static let cornerRadius: CGFloat = 28
        static let authBlockRadius: CGFloat = 36
        static let authBlockHeight: CGFloat = 281
    }
}
