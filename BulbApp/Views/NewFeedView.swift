//
//  NewFeedView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import SwiftUI

struct NewFeedView: View {
    
    @StateObject var viewModel: NewFeedViewModel
    @State private var selectedCard: Card?
    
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
                            MultiSingleView()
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
                        ForYouCellView()
                            .onTapGesture {
                                selectedCard = card
                            }
                    }
                }
            }
        }
        .fullScreenCover(item: $selectedCard) { _ in
            StartGameView()
        }
    }
}


#Preview {
    NewFeedView(viewModel: NewFeedViewModel())
}
