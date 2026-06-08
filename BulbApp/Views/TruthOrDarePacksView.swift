//
//  TruthOrDarePacksView.swift
//  BulbApp
//

import SwiftUI

struct TruthOrDarePacksView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel: NewFeedViewModel
    @State private var selectedPack: Pack?

    private let columns = [
        GridItem(.fixed(174), spacing: 14),
        GridItem(.fixed(174), spacing: 14)
    ]

    init(feedService: FeedService) {
        _viewModel = StateObject(wrappedValue: NewFeedViewModel(feedService: feedService))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if viewModel.isLoading && viewModel.forYouPacks.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                    } else if let errorMessage = viewModel.errorMessage, viewModel.forYouPacks.isEmpty {
                        Text(errorMessage)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.red)
                            .padding(.horizontal, 20)
                    } else if viewModel.forYouPacks.isEmpty {
                        Text("No packs yet")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.black.opacity(0.55))
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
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
                        .padding(.horizontal, 20)
                        .padding(.top, 18)
                    }
                }
            }
            .background(Color.white)
            .navigationTitle("Truth or Dare")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.black.opacity(0.7))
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
}

#Preview {
    TruthOrDarePacksView(feedService: MockFeedService())
}
