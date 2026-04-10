//
//  infoCardStartGame.swift
//  BulbApp
//
//  Created by Николай Жирнов on 05.11.2025.
//
import SwiftUI

struct infoCardStartGame: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
            Text(text)
        }
        .font(
            Font.custom("SF Pro", size: 15)
                .weight(.bold)
        )
        .foregroundColor(.black)
    }
}
