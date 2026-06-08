//
//  ForYouCellView.swift
//  BulbApp
//

import SwiftUI

struct ForYouCellView: View {

    let imageName: String
    let title: String
    let author: String
    let countCards: Int
    let countPlays: Int

    private var backgroundCard: some View {
        Rectangle()
            .foregroundColor(.clear)
            .frame(width: 174, height: 260)
            .background(
                coverImage
            )
            .overlay {
                VStack {
                    Spacer()
                    blurView
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    @ViewBuilder
    private var coverImage: some View {
        if let url = URL(string: imageName), url.scheme?.hasPrefix("http") == true {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                default:
                    placeholderCover
                }
            }
            .frame(width: 174, height: 260)
            .clipped()
        } else if !imageName.isEmpty {
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 174, height: 260)
                .clipped()
        } else {
            placeholderCover
        }
    }

    private var placeholderCover: some View {
        LinearGradient(
            colors: [Color(red: 0.95, green: 0.86, blue: 1), Color(red: 0.55, green: 0.35, blue: 0.78)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(width: 174, height: 260)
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

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            backgroundCard
            VStack(alignment: .leading) {
                titleView
                authorView
                HStack {
                    infoForCardView(image: "rectangle.fill.on.rectangle.fill", text: countCards.compactCountString)
                }
            }
            .padding(14)
        }
    }
}

#Preview {
    ForYouCellView(
        imageName: "MockImage",
        title: "Best playlist for Justin Bieber and his little friends",
        author: "P. Diddy",
        countCards: 43,
        countPlays: 1_000_000
    )
}
