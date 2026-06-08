//
//  SearchView.swift
//  BulbApp
//

import SwiftUI

struct SearchView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss

    @State private var query = ""
    @State private var packs: [Pack] = []
    @State private var selectedPack: Pack?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let columns = [
        GridItem(.fixed(174), spacing: 14),
        GridItem(.fixed(174), spacing: 14)
    ]

    private var filteredPacks: [Pack] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else { return packs }
        return packs.filter { $0.title.localizedCaseInsensitiveContains(trimmedQuery) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    searchField

                    if isLoading && packs.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                    } else if let errorMessage, packs.isEmpty {
                        Text(errorMessage)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.red)
                            .padding(.horizontal, 20)
                    } else if filteredPacks.isEmpty {
                        Text(query.isEmpty ? "No packs yet" : "No packs found")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.black.opacity(0.55))
                            .padding(.horizontal, 20)
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(filteredPacks) { pack in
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
                    }
                }
                .padding(.top, 18)
            }
            .background(Color.white)
            .navigationTitle("Search")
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
                await loadPacks()
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.black.opacity(0.55))

            TextField("Search packs by name", text: $query)
                .font(.system(size: 17, weight: .medium))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.black.opacity(0.35))
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 50)
        .background(Color(.systemGray6))
        .clipShape(Capsule())
        .padding(.horizontal, 20)
    }

    private func loadPacks() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            async let publicPacks = env.gameService.fetchPacks()
            async let myPacks = env.gameService.fetchMyPacks()
            let ownedPacks = try await myPacks
            let listedPacks = try await publicPacks
            let combinedPacks = ownedPacks + listedPacks

            var seenIDs = Set<UUID>()
            let uniquePacks = combinedPacks.filter { pack in
                seenIDs.insert(pack.id).inserted
            }
            packs = await fetchDetails(for: uniquePacks)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func fetchDetails(for list: [Pack]) async -> [Pack] {
        await withTaskGroup(of: (Int, Pack).self) { group in
            for (index, pack) in list.enumerated() {
                group.addTask {
                    let detailed = try? await env.gameService.fetchPack(id: pack.id)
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
    SearchView()
}
