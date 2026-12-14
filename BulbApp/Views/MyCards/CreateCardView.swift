//
//  CreateCardView.swift
//  BulbApp
//

import PhotosUI
import SwiftUI
import UIKit

/// Новая карточка truth or dare или правка своей: текст, тип, таймер и картинка по желанию.
/// После сохранения карточка отправляется на модерацию (`POST /cards/{id}/submit`):
/// сама по себе она создаётся неотправленной, а любая правка снова сбрасывает статус.
struct CreateCardView: View {
    let service: TruthOrDareService
    /// Карточка, которую правим; `nil` — создаём новую.
    var editing: Card?
    let onSaved: (Card) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var type: CardType
    @State private var timerEnabled: Bool
    @State private var seconds: String
    @State private var photoItem: PhotosPickerItem?
    @State private var image: UIImage?
    /// Картинка карточки на сервере — показываем, пока её не заменили или не убрали.
    @State private var remoteImageURL: URL?
    @State private var isPublishing = false
    @State private var errorMessage: String?
    @FocusState private var isTextFocused: Bool

    init(service: TruthOrDareService, editing: Card? = nil, onSaved: @escaping (Card) -> Void) {
        self.service = service
        self.editing = editing
        self.onSaved = onSaved
        _text = State(initialValue: editing?.text ?? "")
        _type = State(initialValue: editing?.type ?? .truth)
        let duration = editing?.duration ?? 30
        _timerEnabled = State(initialValue: duration > 0)
        _seconds = State(initialValue: duration > 0 ? String(duration) : "30")
        _remoteImageURL = State(initialValue: editing?.mediaURL)
    }

    private var isEditing: Bool { editing != nil }

    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var duration: UInt16? {
        guard timerEnabled else { return 0 }
        guard let value = UInt16(seconds), value > 0 else { return nil }
        return value
    }

    private var canPublish: Bool {
        CardLimits.textLength.contains(trimmedText.count) && duration != nil && !isPublishing
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                header
                    .padding(.top, 20)

                textEditor
                typePicker
                timerPicker
                imagePicker

                Text(isEditing
                     ? "After saving, the card goes back to moderators for review."
                     : "Cards are checked by moderators before they show up in other players' games.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.text.opacity(0.5))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            publishButton
                .padding(.horizontal, 30)
                .padding(.bottom, 4)
        }
        .background(Color.backMain.ignoresSafeArea())
        .onChange(of: photoItem) { _, item in
            Task { await loadPhoto(item) }
        }
        .alert(
            isEditing ? "Couldn't save the card" : "Couldn't publish the card",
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
        Text(isEditing ? "Edit card" : "New card")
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

    private var textEditor: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(type == .truth ? "Ask something honest…" : "Dare them to…")
                    .figmaSFPro(size: 18, weight: .medium)
                    .foregroundStyle(Color.text.opacity(0.35))
                    .padding(.top, 8)
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
            }

            TextEditor(text: $text)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.text)
                .scrollContentBackground(.hidden)
                .focused($isTextFocused)
                .onChange(of: text) { _, value in
                    if value.count > CardLimits.textLength.upperBound {
                        text = String(value.prefix(CardLimits.textLength.upperBound))
                    }
                }
        }
        .frame(minHeight: 150)
        .padding(14)
        .overlay(alignment: .bottomTrailing) {
            Text("\(text.count)/\(CardLimits.textLength.upperBound)")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.text.opacity(0.45))
                .monospacedDigit()
                .padding(16)
        }
        .background(StartOptionBackground(shape: RoundedRectangle(cornerRadius: 32), fill: .backgroundButCateg))
        .onTapGesture { isTextFocused = true }
    }

    private var typePicker: some View {
        HStack(spacing: 13) {
            ForEach(CardType.allCases, id: \.self) { option in
                Button {
                    type = option
                } label: {
                    Text(option.title)
                        .figmaSFPro(size: 18, weight: .medium)
                        .foregroundStyle(Color.text)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            StartOptionBackground(
                                shape: RoundedRectangle(cornerRadius: 32),
                                fill: type == option
                                    ? Color.surfaceSelected
                                    : .backgroundButCateg,
                                glow: type == option ? .soft : nil
                            )
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 32))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var timerPicker: some View {
        VStack(spacing: 12) {
            Toggle(isOn: $timerEnabled) {
                Label("Timer", systemImage: "timer")
                    .figmaSFPro(size: 18, weight: .medium)
            }
            .tint(.startAccent)
            if timerEnabled {
                HStack {
                    Text("Seconds")
                    Spacer()
                    TextField("1–65535", text: $seconds)
                        .accessibilityLabel("Timer in seconds")
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .monospacedDigit()
                        .frame(width: 100)
                        .padding(8)
                        .background(Color.text.opacity(0.06), in: Capsule())
                }
                if duration == nil {
                    Text("Enter a whole number from 1 to 65,535.")
                        .font(.footnote).foregroundStyle(.red)
                }
            }
        }
        .foregroundStyle(Color.text)
        .padding(.horizontal, 22)
        .padding(.vertical, 15)
        .background(StartOptionBackground(shape: RoundedRectangle(cornerRadius: 30)))
    }

    @ViewBuilder
    private var imagePicker: some View {
        if let image {
            imagePreview(Image(uiImage: image).resizable().scaledToFill())
        } else if let remoteImageURL {
            imagePreview(
                AsyncImage(url: remoteImageURL) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        Color.text.opacity(0.06).overlay(ProgressView())
                    }
                }
            )
        } else {
            PhotosPicker(selection: $photoItem, matching: .images) {
                Label("Add image", systemImage: "photo.badge.plus")
                    .figmaSFPro(size: 18, weight: .medium)
                    .foregroundStyle(Color.text)
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .background(StartOptionBackground(shape: RoundedRectangle(cornerRadius: 32)))
            }
            .buttonStyle(.plain)
        }
    }

    private func imagePreview(_ content: some View) -> some View {
        content
            .frame(height: 220)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(alignment: .topTrailing) {
                Button {
                    image = nil
                    remoteImageURL = nil
                    photoItem = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 26))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .black.opacity(0.5))
                }
                .padding(10)
            }
    }

    private var publishButton: some View {
        Button {
            Task { await publish() }
        } label: {
            ZStack {
                Text(isEditing ? "save and send" : "publish")
                    .font(.custom("Arial", size: 19).weight(.bold))
                    .opacity(isPublishing ? 0 : 1)
                if isPublishing {
                    ProgressView().tint(.white)
                }
            }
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
        .disabled(!canPublish)
        .opacity(canPublish || isPublishing ? 1 : 0.5)
    }

    // MARK: - Действия

    private func loadPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let picked = UIImage(data: data) else { return }
            image = picked
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func publish() async {
        guard canPublish, let duration else { return }
        isPublishing = true
        defer { isPublishing = false }

        do {
            let upload = try image.map(Self.prepareUpload)
            var card: Card
            if let editing {
                card = try await saveChanges(to: editing, duration: duration, upload: upload)
            } else {
                card = try await service.createCard(text: trimmedText, type: type, duration: duration, image: upload)
            }
            // Карточка уже сохранена; если отправка на проверку не прошла (например, пропала сеть),
            // она останется в списке как «Not sent» с кнопкой повторной отправки.
            if card.moderationStatus?.canSubmit ?? true {
                card = (try? await service.submitCard(id: card.id)) ?? card
            }
            onSaved(card)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Отправляет на сервер только то, что изменилось.
    private func saveChanges(to card: Card, duration: UInt16, upload: CardImage?) async throws -> Card {
        var result = card
        if trimmedText != card.text || type != card.type || duration != card.duration {
            result = try await service.updateCard(id: card.id, text: trimmedText, type: type, duration: duration)
        }
        if let upload {
            result = try await service.setCardImage(id: card.id, image: upload)
        } else if card.mediaURL != nil, remoteImageURL == nil {
            result = try await service.removeCardImage(id: card.id)
        }
        return result
    }

    /// Сжимает картинку в JPEG, чтобы уложиться в лимит бэкенда (2 МБ).
    private static func prepareUpload(_ image: UIImage) throws -> CardImage {
        let maxSide: CGFloat = 2048
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        // Масштаб 1: иначе рендерер умножит размер на плотность экрана (×3)
        // и вместо 2048 пикселей по длинной стороне получится 6144.
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }

        for quality in [0.85, 0.7, 0.5, 0.3] {
            if let data = resized.jpegData(compressionQuality: quality), data.count <= CardImage.maxSize {
                return CardImage(data: data, mimeType: "image/jpeg")
            }
        }
        throw APIError.http(status: 413, code: "image_too_large", message: nil)
    }
}

#Preview {
    CreateCardView(service: MockTruthOrDareService()) { _ in }
}
