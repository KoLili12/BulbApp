//
//  ForYouCellView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import SwiftUI

struct ForYouCellView: View {
    var backgroundCard: some View {
        Rectangle()
            .foregroundColor(.clear)
            .frame(width: 174, height: 260)
            .background(
                Image("MockImage")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 174, height: 260)
                    .clipped()
            )
            .overlay {
                VStack {
                    Spacer()
                    blurView
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))
    }
    
    var blurView: some View {
        Rectangle()
            .foregroundColor(.clear)
            .frame(width: 174, height: 113)
            .background(
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: .black.opacity(0), location: 0.00),
                        Gradient.Stop(color: .black.opacity(0.5), location: 0.42),
                        Gradient.Stop(color: .black, location: 1.00),
                    ],
                    startPoint: UnitPoint(x: 0.5, y: 0),
                    endPoint: UnitPoint(x: 0.5, y: 1)
                )
            )
            .blur(radius: 5)
    }
    
    var descriptionView: some View {
        Text("Best playlist for Justin Bieber and his little friends")
            .font(
                Font.custom("SF Pro", size: 16)
                    .weight(.bold)
            )
            .foregroundColor(.white)
            .frame(width: 149, height: 57, alignment: .bottomLeading)
    }
    
    var authorView: some View {
        Text("P. Diddy")
            .font(
                Font.custom("SF Pro", size: 14)
                    .weight(.medium)
            )
            .foregroundColor(.white)
            .frame(width: 149, height: 16, alignment: .topLeading)
            .opacity(0.8)
    }
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            backgroundCard
            VStack(alignment: .leading) {
                descriptionView
                authorView
                HStack {
                    infoForCardView(image: "eye.fill", text: "1M")
                    infoForCardView(image: "rectangle.fill.on.rectangle.fill", text: "43")
                }
            }
            .padding(14)
        }
    }
}

#Preview {
    ForYouCellView()
}
