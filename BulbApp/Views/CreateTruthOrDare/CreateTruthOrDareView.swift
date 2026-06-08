//
//  CreateTruthOrDareView.swift
//  BulbApp
//

import PhotosUI
import SwiftUI
import UIKit

struct CreateTruthOrDareView: View {
    private enum Step {
        case cards
        case image
    }

    private let service: TruthOrDareCreationService

    @Environment(\.dismiss) private var dismiss
    @State private var step: Step = .cards
    @State private var name = ""
    @State private var cards: [TruthOrDareDraftCard] = []
    @State private var editingCardID: UUID?
    @State private var cardText = ""
    @State private var selectedCardType: CardType?
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var selectedImage: UIImage?
    @State private var isPublishing = false
    @State private var errorMessage: String?

    init(service: TruthOrDareCreationService) {
        self.service = service
    }

    private var isEditingCard: Bool {
        editingCardID != nil || !cardText.isEmpty || selectedCardType != nil
    }

    private var canSaveCard: Bool {
        cardText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10 && selectedCardType != nil
    }

    private var canContinue: Bool {
        !cards.isEmpty && !isEditingCard && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var canPublish: Bool {
        canContinue && !isPublishing
    }

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Group {
                    switch step {
                    case .cards:
                        cardsStep
                    case .image:
                        imageStep
                    }
                }
            }
        }
        .alert(
            "Unable to publish",
            isPresented: Binding(
                get: { errorMessage != nil },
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
        HStack {
            if step == .image {
                Button {
                    step = .cards
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.7))
                }
            } else {
                Color.clear.frame(width: 28, height: 28)
            }

            Spacer()

            Text("New Truth or Dare")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.black)

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 27, weight: .medium))
                    .foregroundStyle(.black.opacity(0.7))
            }
        }
        .padding(.horizontal, 32)
        .padding(.top, 30)
        .padding(.bottom, 34)
    }

    private var cardsStep: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 18) {
                nameField
                cardsHeader

                if isEditingCard {
                    cardEditor
                }
            }
            .padding(.horizontal, 32)

            if cards.isEmpty {
                Spacer(minLength: 0)
            } else {
                List {
                    ForEach(cards) { card in
                        SavedTruthOrDareCardRow(card: card, isLocked: isEditingCard)
                            .onTapGesture {
                                beginEditing(card)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteCard(card)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .disabled(isEditingCard)
                            }
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 9, leading: 32, bottom: 9, trailing: 32))
                            .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .padding(.top, 10)
            }

            primaryButton(title: "Next", isEnabled: canContinue) {
                step = .image
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 30)
        }
    }

    private var imageStep: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 40)

            Text("Upload image")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(.black)
                .padding(.bottom, 42)

            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                coverPreview
            }
            .buttonStyle(.plain)
            .onChange(of: selectedPhotoItem) { item in
                Task { await loadPhoto(item) }
            }

            HStack(spacing: 14) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Text(selectedImageData == nil ? "Choose from Gallery" : "Change image")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                if selectedImageData != nil {
                    Button(role: .destructive) {
                        selectedPhotoItem = nil
                        selectedImageData = nil
                        selectedImage = nil
                    } label: {
                        Text("Delete")
                            .font(.system(size: 15, weight: .semibold))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(Color.red.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.top, 22)

            Spacer()

            primaryButton(title: isPublishing ? "Publishing..." : "Publish", isEnabled: canPublish) {
                Task { await publish() }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 30)
        }
    }

    private var nameField: some View {
        TextField("Name", text: $name, axis: .vertical)
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(.black)
            .lineLimit(1...3)
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
            .frame(minHeight: 122, alignment: .topLeading)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.24), radius: 10, x: 4, y: 8)
            .onChange(of: name) { value in
                if value.count > 100 {
                    name = String(value.prefix(100))
                }
            }
    }

    private var cardsHeader: some View {
        HStack(alignment: .center) {
            Text("Cards")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.black)

            Text("\(cards.count)")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.black.opacity(0.7))
                .padding(.leading, 4)

            Spacer()

            if !isEditingCard {
                Button {
                    beginNewCard()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 23, weight: .medium))
                        .foregroundStyle(.black)
                        .frame(width: 58, height: 58)
                        .background(Color(.systemGray6))
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.2), radius: 6, x: 4, y: 4)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var cardEditor: some View {
        VStack(spacing: 16) {
            ZStack(alignment: .bottomTrailing) {
                TextEditor(text: $cardText)
                    .font(.system(size: 16))
                    .foregroundStyle(.black)
                    .scrollContentBackground(.hidden)
                    .padding(14)
                    .frame(minHeight: 164)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .onChange(of: cardText) { value in
                        if value.count > 300 {
                            cardText = String(value.prefix(300))
                        }
                    }

                Text("\(cardText.count)/300")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.black)
                    .padding(.trailing, 12)
                    .padding(.bottom, 10)
            }

            HStack(spacing: 14) {
                cardTypeButton(.truth)
                cardTypeButton(.dare)
            }

            HStack(spacing: 12) {
                Button {
                    cancelEditingCard()
                } label: {
                    Text("Cancel")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.75))
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(Color.white)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                if selectedCardType != nil {
                    Button {
                        saveCard()
                    } label: {
                        Text("Save")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .glossyBackground(color: createPurple)
                    }
                    .buttonStyle(.plain)
                    .disabled(!canSaveCard)
                    .opacity(canSaveCard ? 1 : 0.45)
                }
            }
        }
        .padding(18)
        .background(Color(.systemGray5))
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: .black.opacity(0.24), radius: 8, x: 4, y: 6)
    }

    private func cardTypeButton(_ type: CardType) -> some View {
        let isSelected = selectedCardType == type
        let color = type == .truth ? createGreen : createPurple

        return Button {
            selectedCardType = type
        } label: {
            Text(type == .truth ? "Truth" : "Dare")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(isSelected ? color.opacity(0.2) : Color.white)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? color : .clear, lineWidth: 3)
                )
                .shadow(color: isSelected ? color.opacity(0.55) : .clear, radius: 5, x: 0, y: 0)
        }
        .buttonStyle(.plain)
    }

    private var coverPreview: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(red: 1, green: 0.86, blue: 0.88))
                .frame(width: 280, height: 420)
                .overlay {
                    if let selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 280, height: 420)
                            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    }
                }
                .overlay(alignment: .bottom) {
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.58)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                }
                .shadow(color: .black.opacity(0.24), radius: 10, x: 4, y: 8)

            VStack(alignment: .leading, spacing: 10) {
                Text(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "TRUTH OR DARE" : name.uppercased())
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundStyle(.white)
                    .lineLimit(3)

                Text("MeatCanyon")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))

                Label("\(cards.count)", systemImage: "rectangle.fill.on.rectangle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.24))
                    .clipShape(Capsule())
            }
            .padding(24)
        }
    }

    private func primaryButton(title: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 62)
                .glossyBackground(color: createPurple)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.45)
    }

    private func beginNewCard() {
        guard !isEditingCard else { return }
        editingCardID = UUID()
        cardText = ""
        selectedCardType = nil
    }

    private func beginEditing(_ card: TruthOrDareDraftCard) {
        guard !isEditingCard else { return }
        editingCardID = card.id
        cardText = card.text
        selectedCardType = card.type
    }

    private func saveCard() {
        guard let selectedCardType, let editingCardID, canSaveCard else { return }
        let text = cardText.trimmingCharacters(in: .whitespacesAndNewlines)
        let card = TruthOrDareDraftCard(id: editingCardID, type: selectedCardType, text: text)

        if let index = cards.firstIndex(where: { $0.id == editingCardID }) {
            cards[index] = card
        } else {
            cards.append(card)
        }

        cancelEditingCard()
    }

    private func cancelEditingCard() {
        editingCardID = nil
        cardText = ""
        selectedCardType = nil
    }

    private func deleteCard(_ card: TruthOrDareDraftCard) {
        guard !isEditingCard else { return }
        cards.removeAll { $0.id == card.id }
    }

    private func loadPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else { return }
            await MainActor.run {
                selectedImageData = data
                selectedImage = UIImage(data: data)
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func publish() async {
        guard canPublish else { return }
        isPublishing = true
        defer { isPublishing = false }

        do {
            _ = try await service.publishPack(
                title: name.trimmingCharacters(in: .whitespacesAndNewlines),
                cards: cards,
                coverImageData: selectedImageData
            )
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct SavedTruthOrDareCardRow: View {
    let card: TruthOrDareDraftCard
    let isLocked: Bool

    private var color: Color {
        card.type == .truth ? createGreen : createPurple
    }

    var body: some View {
        Text(card.text)
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(.black)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(color.opacity(0.18))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(color, lineWidth: 3)
            )
            .shadow(color: color.opacity(0.35), radius: 4, x: 0, y: 3)
            .opacity(isLocked ? 0.55 : 1)
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private let createGreen = Color(red: 0.55, green: 0.78, blue: 0.06)
private let createPurple = Color(red: 0.55, green: 0.35, blue: 0.78)

#Preview {
    CreateTruthOrDareView(service: MockTruthOrDareCreationService())
}
