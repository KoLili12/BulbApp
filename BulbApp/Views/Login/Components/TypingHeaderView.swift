//
//  TypingHeaderView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 26.03.2026.
//

import SwiftUI

// MARK: - Typing Header

struct TypingHeaderView: View {
    let text: String
    let showCursor: Bool

    var body: some View {
        VStack(alignment: .leading) {
            Text(styledText)

            Text("touch the screen")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.black.opacity(0.75))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, LoginConstants.Layout.horizontalPadding)
    }
    
    private var styledText: AttributedString {
        var main = AttributedString(text)
        main.font = .system(size: 40, weight: .black)
        main.foregroundColor = .black

        var cursor = AttributedString(showCursor ? "|" : " ")
        cursor.font = .system(size: 45, weight: .ultraLight)
        cursor.foregroundColor = .black

        return main + cursor
    }
}
