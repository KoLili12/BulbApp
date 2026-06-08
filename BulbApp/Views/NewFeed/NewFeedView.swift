//
//  NewFeedView.swift
//  BulbApp
//

import SwiftUI

struct NewFeedView: View {

    @Environment(\.appEnvironment) private var env

    @StateObject private var viewModel: NewFeedViewModel
    @State private var selectedPack: Pack?

    init(feedService: FeedService) {
        _viewModel = StateObject(wrappedValue: NewFeedViewModel(feedService: feedService))
    }

    let columns = [GridItem(.fixed(174), spacing: 14),
                   GridItem(.fixed(174), spacing: 14)]

    var multiView: some View {
        Text("Multi")
            .font(
                Font.custom("SF Pro", size: 28)
                    .weight(.heavy)
            )
            .foregroundColor(.black)
    }

    var singleView: some View {
        Text("Single")
            .font(
                Font.custom("SF Pro", size: 28)
                    .weight(.semibold)
            )
            .foregroundColor(.black)
            .opacity(0.6)
    }

    var forYouView: some View {
        Text("Feed")
            .font(
                Font.custom("SF Pro", size: 26)
                    .weight(.bold)
            )
            .foregroundColor(.black)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
//                HStack {
//                    multiView
//                    singleView
//                }
//                .padding(16)

//                ScrollView(.horizontal, showsIndicators: false) {
//                    HStack(spacing: 16) {
//                        ForEach(viewModel.singlePacks) { pack in
//                            MultiSingleView(image: pack.coverURL ?? "", title: pack.title)
//                                .onTapGesture {
//                                    selectedPack = pack
//                                }
//                        }
//                    }
//                    .padding(.horizontal)
//                }
//
                forYouView
                    .padding(16)

                if viewModel.isLoading && viewModel.forYouPacks.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                } else if let errorMessage = viewModel.errorMessage, viewModel.forYouPacks.isEmpty {
                    Text(errorMessage)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.red)
                        .padding(.horizontal, 16)
                } else if viewModel.forYouPacks.isEmpty {
                    Text("No packs yet")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.black.opacity(0.55))
                        .padding(.horizontal, 16)
                } else {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(viewModel.forYouPacks) { pack in
                            ForYouCellView(
                                imageName: pack.coverURL ?? "",
                                title: pack.title,
                                author: pack.author?.username ?? "You",
                                countCards: pack.cards.count,
                                countPlays: pack.playsCount
                            )
                            .onTapGesture {
                                selectedPack = pack
                            }
                        }
                    }
                }
            }
        }
        .fullScreenCover(item: $selectedPack) { pack in
            StartGameView(packID: pack.id, gameService: env.gameService)
        }
        .task {
            await viewModel.load()
        }
    }
}

#Preview {
    NewFeedView(feedService: MockFeedService())
}
