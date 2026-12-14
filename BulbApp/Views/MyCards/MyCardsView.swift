//
//  MyCardsView.swift
//  BulbApp
//

import SwiftUI

/// Свои карточки truth or dare: статус модерации, отправка на проверку,
/// правка, удаление и создание новых.
struct MyCardsView: View {
    let service: TruthOrDareService

    @Environment(\.dismiss) private var dismiss
    @State private var cards: [Card] = []
    @State private var total = 0
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var cardToDelete: Card?
    @State private var isCreatePresented = false
    @State private var cardToEdit: Card?
    /// Карточки, которые сейчас отправляются на проверку.
    @State private var submittingIDs: Set<UUID> = []

    private let pageSize = 50

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.top, 13)
                .padding(.horizontal, 30)

            content

            newCardButton
                .padding(.horizontal, 30)
                .padding(.bottom, 4)
        }
        .background(Color.backMain.ignoresSafeArea())
        .interactiveCover()
        .task { await reload() }
        .sheet(isPresented: $isCreatePresented) {
            CreateCardView(service: service) { card in
                cards.insert(card, at: 0)
                total += 1
            }
        }
        .sheet(item: $cardToEdit) { card in
            CreateCardView(service: service, editing: card) { updated in
                replace(updated)
            }
        }
        .confirmationDialog(
            "Delete this card?",
            isPresented: Binding(
                get: { cardToDelete != nil },
                set: { if !$0 { cardToDelete = nil } }
            ),
            titleVisibility: .visible,
            presenting: cardToDelete
        ) { card in
            Button("Delete", role: .destructive) {
                Task { await delete(card) }
            }
        } message: { _ in
            Text("It will disappear from games for everyone.")
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { errorMessage != nil && !cards.isEmpty },
                set: { if !$0 { errorMessage = nil } }
            ),
            presenting: errorMessage
        ) { _ in
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { message in
            Text(message)
        }
    }

    private var header: some View {
        Text("My cards")
            .figmaSFPro(size: 20, weight: .semibold)
            .foregroundStyle(Color.text)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .trailing) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.text.opacity(0.7))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .offset(x: 11.5)
            }
    }

    @ViewBuilder
    private var content: some View {
        if cards.isEmpty {
            placeholder
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 30)
        } else {
            List {
                ForEach(cards) { card in
                    MyCardRow(
                        card: card,
                        isSubmitting: submittingIDs.contains(card.id),
                        onSubmit: { Task { await submit(card) } }
                    )
                        .contentShape(Rectangle())
                        .onTapGesture { cardToEdit = card }
                        .listRowInsets(EdgeInsets(top: 8, leading: 30, bottom: 8, trailing: 30))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                cardToDelete = card
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button {
                                cardToEdit = card
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.startAccent)
                        }
                        .contextMenu {
                            Button {
                                cardToEdit = card
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            if card.moderationStatus?.canSubmit == true {
                                Button {
                                    Task { await submit(card) }
                                } label: {
                                    Label("Send for review", systemImage: "paperplane")
                                }
                            }
                            Button(role: .destructive) {
                                cardToDelete = card
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .task {
                            if card.id == cards.last?.id { await loadMore() }
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .refreshable { await reload() }
            .padding(.top, 16)
        }
    }

    @ViewBuilder
    private var placeholder: some View {
        if isLoading {
            ProgressView()
        } else if let errorMessage {
            VStack(spacing: 14) {
                Text(errorMessage)
                    .figmaSFPro(size: 17, weight: .medium)
                    .foregroundStyle(Color.text.opacity(0.7))
                    .multilineTextAlignment(.center)
                Button("Try again") {
                    Task { await reload() }
                }
                .font(.system(size: 17, weight: .semibold))
                .tint(.startAccent)
            }
        } else {
            VStack(spacing: 10) {
                Text("No cards yet")
                    .figmaSFPro(size: 20, weight: .semibold)
                    .foregroundStyle(Color.text)
                Text("Write your own truth or dare. After moderation it will show up in other players' games.")
                    .figmaSFPro(size: 17, weight: .medium)
                    .foregroundStyle(Color.text.opacity(0.6))
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var newCardButton: some View {
        Button {
            isCreatePresented = true
        } label: {
            Label("New card", systemImage: "plus")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    Capsule()
                        .fill(Color.startAccent)
                        .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                        .glossyInnerShadows(Capsule(), depth: 4)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Загрузка

    private func reload() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let page = try await service.myCards(limit: pageSize, offset: 0)
            cards = page.cards
            total = page.total
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func loadMore() async {
        guard !isLoading, cards.count < total else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let page = try await service.myCards(limit: pageSize, offset: cards.count)
            let known = Set(cards.map(\.id))
            cards += page.cards.filter { !known.contains($0.id) }
            total = page.total
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func submit(_ card: Card) async {
        guard !submittingIDs.contains(card.id) else { return }
        submittingIDs.insert(card.id)
        defer { submittingIDs.remove(card.id) }
        do {
            replace(try await service.submitCard(id: card.id))
        } catch APIError.http(_, "not_submittable", _) {
            // Статус на сервере уже другой (например, отправили с другого устройства) — обновим список.
            await reload()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func replace(_ card: Card) {
        guard let index = cards.firstIndex(where: { $0.id == card.id }) else { return }
        withAnimation { cards[index] = card }
    }

    private func delete(_ card: Card) async {
        do {
            try await service.deleteCard(id: card.id)
            withAnimation {
                cards.removeAll { $0.id == card.id }
                total -= 1
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

/// Строка своей карточки: тип, статус модерации, текст и превью картинки.
private struct MyCardRow: View {
    let card: Card
    let isSubmitting: Bool
    let onSubmit: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 24)

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    CardTypeChip(type: card.type)
                    ModerationBadge(card: card)
                }

                Text(card.text)
                    .figmaSFPro(size: 17, weight: .medium)
                    .foregroundStyle(Color.text)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if card.duration > 0 {
                    Label(ChallengeTimerButton.timeLabel(Int(card.duration)), systemImage: "timer")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(Color.text.opacity(0.65))
                }
                statusFooter
            }

            if let url = card.mediaURL {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        Image(systemName: "photo")
                            .foregroundStyle(Color.text.opacity(0.4))
                    }
                }
                .frame(width: 56, height: 56)
                .background(Color.text.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(18)
        .background(StartOptionBackground(shape: shape))
    }

    @ViewBuilder
    private var statusFooter: some View {
        switch card.moderationStatus {
        case .notRequested:
            Button(action: onSubmit) {
                HStack(spacing: 6) {
                    if isSubmitting {
                        ProgressView().controlSize(.small)
                    } else {
                        Image(systemName: "paperplane.fill")
                    }
                    Text("Send for review")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.startAccent)
            }
            .buttonStyle(.plain)
            .disabled(isSubmitting)
        case .rejected:
            Text("Moderators didn't approve this card. Edit it and send it again.")
                .font(.system(size: 14))
                .foregroundStyle(Color.text.opacity(0.55))
        default:
            EmptyView()
        }
    }
}

/// Цветной ярлык Truth / Dare — цвета как у фона игры.
struct CardTypeChip: View {
    let type: CardType

    var body: some View {
        Text(type.title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.text)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(TouchGamePalette(colorScheme: .light).background(for: type).opacity(0.35), in: Capsule())
    }
}

/// Статус модерации. Одобренной карточке модератор выставляет интенсивность —
/// её и показываем вместо слова «одобрена».
private struct ModerationBadge: View {
    let card: Card

    var body: some View {
        Label(title, systemImage: icon)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(isRejected ? Color.red.opacity(0.8) : Color.text.opacity(0.6))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background((isRejected ? Color.red : Color.text).opacity(0.08), in: Capsule())
    }

    private var isRejected: Bool { card.moderationStatus == .rejected }

    private var title: String {
        switch card.moderationStatus {
        case .notRequested: "Not sent"
        case .pending: "On review"
        case .rejected: "Rejected"
        case .approved, nil: intensityTitle
        }
    }

    private var intensityTitle: String {
        switch card.intensity {
        case .safe: "Safe"
        case .wild: "Wild"
        case .pending: card.moderationStatus == .approved ? "Approved" : "On review"
        }
    }

    private var icon: String {
        switch card.moderationStatus {
        case .notRequested: "paperplane"
        case .pending: "clock"
        case .rejected: "xmark.octagon"
        case .approved: "checkmark.seal"
        case nil: card.intensity == .pending ? "clock" : "checkmark.seal"
        }
    }
}

#Preview {
    MyCardsView(service: MockTruthOrDareService())
}
