//
//  LoginViewModel.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.03.2026.
//

import Foundation

@Observable
class LoginViewModel {
    var displayedText = ""
    var showCursor = true

    func startTypingLoop() async {
        while !Task.isCancelled {
            for phrase in LoginConstants.phrases {
                for char in phrase {
                    displayedText += String(char)
                    try? await Task.sleep(for: LoginConstants.Timing.typingDelay)
                }
                try? await Task.sleep(for: LoginConstants.Timing.pauseAfterPhrase)
                displayedText = ""
                try? await Task.sleep(for: LoginConstants.Timing.pauseBetweenPhrases)
            }
        }
    }

    func startCursorBlink() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: LoginConstants.Timing.cursorBlink)
            showCursor.toggle()
        }
    }
}
