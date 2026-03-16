//
//  ForYouCellView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import SwiftUI

struct ForYouCellView: View {
    
    // MARK: - Properties
    let imageName: String
    let title: String
    let author: String
    let countChallenges: Int
    let countViews: Int
    
    // MARK: - Private Views
    private var backgroundCard: some View {
        Rectangle()
            .foregroundColor(.clear)
            .frame(width: 174, height: 260)
            .background(
                Image(imageName)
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
    
    private var blurView: some View {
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
    
    private var titleView: some View {
        Text(title)
            .font(
                Font.custom("SF Pro", size: 16)
                    .weight(.bold)
            )
            .foregroundColor(.white)
            .frame(width: 149, height: 57, alignment: .bottomLeading)
            .lineLimit(3)
    }
    
    private var authorView: some View {
        Text(author)
            .font(
                Font.custom("SF Pro", size: 14)
                    .weight(.medium)
            )
            .foregroundColor(.white)
            .frame(width: 149, height: 16, alignment: .topLeading)
            .opacity(0.8)
    }
    
    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            backgroundCard
            VStack(alignment: .leading) {
                titleView
                authorView
                HStack {
                    infoForCardView(image: "eye.fill", text: formatCount(countViews))
                    infoForCardView(image: "rectangle.fill.on.rectangle.fill", text: "\(countChallenges)")
                }
            }
            .padding(14)
        }
    }
    
    // MARK: - Helper Methods
    private func formatCount(_ count: Int) -> String {
        switch count {
        case 1_000_000...:
            return String(format: "%.1fM", Double(count) / 1_000_000)
        case 1_000...:
            return String(format: "%.1fK", Double(count) / 1_000)
        default:
            return "\(count)"
        }
    }
}

#Preview {
    ForYouCellView(
        imageName: "MockImage",
        title: "Best playlist for Justin Bieber and his little friends",
        author: "P. Diddy",
        countChallenges: 43,
        countViews: 1_000_000
    )
}
