//
//  MultiSingleView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 04.11.2025.
//

import SwiftUI

struct MultiSingleView: View {
    
    let image: String
    let title: String
    
    var backgroundCard: some View {
        Rectangle()
            .foregroundColor(.clear)
            .frame(width: 236, height: 160)
            .background(
                Image(image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 236, height: 160)
                    .clipped()
            )
            .cornerRadius(32)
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
            .frame(width: 239.23288, height: 45.71429)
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
            .blur(radius: 2.5)
    }
    
    var descriptionView: some View {
        Text(title)
            .font(
                Font.custom("SF Pro", size: 16)
                    .weight(.bold)
            )
            .foregroundColor(.white)
            .frame(width: 198, height: 20, alignment: .bottomLeading)
    }
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            backgroundCard
            VStack(alignment: .leading) {
                descriptionView
            }
            .padding(14)
        }
    }
}

#Preview {
    MultiSingleView(image: "MockImage1", title: "Halloween")
}
