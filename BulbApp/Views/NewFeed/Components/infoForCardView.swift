//
//  infoForCardView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import SwiftUI

struct infoForCardView: View {
    let image: String
    let text: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 2) {
            Image(systemName: image)
                .font(
                    Font.custom("SF Pro", size: 11)
                        .weight(.semibold)
                )
                .foregroundColor(.white)
            
            Text(text)
                .font(
                    Font.custom("SF Pro", size: 12)
                        .weight(.semibold)
                )
                .foregroundColor(.white)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 3)
        .background(Color(red: 0.34, green: 0.34, blue: 0.34).opacity(0.5))
        .cornerRadius(20)
    }
}

#Preview {
    infoForCardView(image: "eye.fill", text: "1M")
}
