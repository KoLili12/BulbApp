//
//  MyGamesView.swift
//  BulbApp
//

import SwiftUI

struct MyGamesView: View {
    @Environment(\.dismiss) private var dismiss

    private let gameService: GameService

    @State private var packs: [Pack] = []
    @State private var selectedPack: Pack?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let columns = [
        GridItem(.fixed(174), spacing: 14),
        GridItem(.fixed(174), spacing: 14)
    ]

    init(gameService: GameService) {
        self.gameService = gameService
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if isLoading && packs.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                    } else if let errorMessage, packs.isEmpty {
                        Text(errorMessage)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.red)
                            .padding(.horizontal, 20)
                    } else if packs.isEmpty {
                        Text("You have not created any packs yet")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.black.opacity(0.55))
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(packs) { pack in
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
            .navigationTitle("My packs")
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
                StartGameView(packID: pack.id, gameService: gameService)
            }
            .task {
                await loadPacks()
            }
        }
    }

    private func loadPacks() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let list = try await gameService.fetchMyPacks()
            packs = await fetchDetails(for: list)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func fetchDetails(for list: [Pack]) async -> [Pack] {
        await withTaskGroup(of: (Int, Pack).self) { group in
            for (index, pack) in list.enumerated() {
                group.addTask {
                    let detailed = try? await gameService.fetchPack(id: pack.id)
                    return (index, detailed ?? pack)
                }
            }

            var results = Array(repeating: Pack?.none, count: list.count)
            for await (index, pack) in group {
                results[index] = pack
            }
            return results.compactMap { $0 }
        }
    }
}

#Preview {
    MyGamesView(gameService: MockGameService())
}
