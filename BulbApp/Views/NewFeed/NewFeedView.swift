//
//  NewFeedView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import SwiftUI

struct NewFeedView: View {
    
    @Environment(\.appEnvironment) private var env
    
    @StateObject private var viewModel: NewFeedViewModel
    @State private var selectedCard: Card?
    
    init(feedService: FeedService) {
        _viewModel = StateObject(wrappedValue: NewFeedViewModel(feedService: feedService))
    }
    
    let columns = [GridItem(.fixed(174), spacing: 14),
                   GridItem(.fixed(174), spacing: 14)]
    
    var  multiView: some View {
        Text("Multi")
            .font(
                Font.custom("SF Pro", size: 28)
                    .weight(.heavy)
            )
        
            .foregroundColor(.black)
    }
    
    var  singleView: some View {
        Text("Single")
            .font(
                Font.custom("SF Pro", size: 28)
                    .weight(.semibold)
            )
            .foregroundColor(.black)
            .opacity(0.6)
    }
    
    var forYouView: some View {
        Text("For you")
            .font(
                Font.custom("SF Pro", size: 26)
                    .weight(.bold)
            )
            .foregroundColor(.black)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                HStack {
                    multiView
                    singleView
                }
                .padding(16)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.singleCards) { card in
                            MultiSingleView(image: card.imageName, title: card.title)
                                .onTapGesture {
                                    selectedCard = card
                                }
                        }
                    }
                    .padding(.horizontal)
                }
                
                forYouView
                    .padding(16)
                
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(viewModel.forYouCards) { card in
                        ForYouCellView(
                            imageName: card.imageName,
                            title: card.title,
                            author: card.author,
                            countChallenges: card.playsCount,
                            countViews: card.views
                        )
                        .onTapGesture {
                            selectedCard = card
                        }
                    }
                }
            }
        }
        .fullScreenCover(item: $selectedCard) { card in
            StartGameView(cardId: card.id, gameService: env.gameService)
        }
        .task {
            await viewModel.load()
        }
    }
    
//    // MARK: - Helper Methods
//    private func parseViews(_ viewsString: String) -> Int {
//        let cleaned = viewsString.uppercased().replacingOccurrences(of: ",", with: "")
//        
//        if cleaned.hasSuffix("M") {
//            let number = Double(cleaned.dropLast()) ?? 0
//            return Int(number * 1_000_000)
//        } else if cleaned.hasSuffix("K") {
//            let number = Double(cleaned.dropLast()) ?? 0
//            return Int(number * 1_000)
//        } else {
//            return Int(cleaned) ?? 0
//        }
//    }
}


#Preview {
    NewFeedView(feedService: MockFeedService())
}
