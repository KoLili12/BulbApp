//
//  TruthOrDareCreationService.swift
//  BulbApp
//

import Foundation

struct TruthOrDareDraftCard: Identifiable, Hashable {
    let id: UUID
    var type: CardType
    var text: String

    init(id: UUID = UUID(), type: CardType, text: String) {
        self.id = id
        self.type = type
        self.text = text
    }
}

protocol TruthOrDareCreationService {
    func publishPack(
        title: String,
        cards: [TruthOrDareDraftCard],
        coverImageData: Data?
    ) async throws -> Pack
}

struct LiveTruthOrDareCreationService: TruthOrDareCreationService {
    let api: APIClient

    private struct CreatePackRequest: Encodable {
        let title: String
        let locale: String
    }

    private struct CreateCardRequest: Encodable {
        let type: CardType
        let text: String
    }

    private struct CreatedPackResponse: Decodable {
        let id: UUID

        private enum CodingKeys: String, CodingKey {
            case id
            case uppercaseID = "ID"
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decodeIfPresent(UUID.self, forKey: .id)
                ?? container.decode(UUID.self, forKey: .uppercaseID)
        }
    }

    private struct IgnoredResponse: Decodable {
        init(from decoder: Decoder) throws { }
    }

    func publishPack(
        title: String,
        cards: [TruthOrDareDraftCard],
        coverImageData: Data?
    ) async throws -> Pack {
        let createdPack: CreatedPackResponse = try await api.request(
            method: "POST",
            path: "packs/packs",
            body: CreatePackRequest(title: title, locale: supportedLocale),
            authorized: true
        )

        for card in cards {
            let _: IgnoredResponse = try await api.request(
                method: "POST",
                path: "packs/packs/\(createdPack.id.uuidString)/cards",
                body: CreateCardRequest(type: card.type, text: card.text),
                authorized: true
            )
        }

        let _: IgnoredResponse = try await api.request(
            method: "POST",
            path: "packs/packs/\(createdPack.id.uuidString)/publish",
            authorized: true
        )

        var didUploadCover = false
        if let coverImageData {
            didUploadCover = (try? await api.uploadMultipart(
                path: "packs/packs/\(createdPack.id.uuidString)/cover",
                fileName: "cover.jpg",
                mimeType: "image/jpeg",
                data: coverImageData,
                authorized: true,
                as: IgnoredResponse.self
            )) != nil
        }

        return Pack(
            id: createdPack.id,
            title: title,
            coverURL: didUploadCover ? "uploaded-cover" : nil,
            locale: supportedLocale,
            cards: cards.enumerated().map { index, card in
                Card(
                    id: card.id,
                    packID: createdPack.id,
                    type: card.type,
                    text: card.text,
                    sortOrder: index
                )
            }
        )
    }

    private var supportedLocale: String {
        let languageCode = Locale.current.language.languageCode?.identifier ?? "en"
        return ["en", "es", "ru"].contains(languageCode) ? languageCode : "en"
    }
}

struct MockTruthOrDareCreationService: TruthOrDareCreationService {
    var artificialDelay: Duration = .milliseconds(300)

    func publishPack(
        title: String,
        cards: [TruthOrDareDraftCard],
        coverImageData: Data?
    ) async throws -> Pack {
        try await Task.sleep(for: artificialDelay)
        let packID = UUID()
        return Pack(
            id: packID,
            title: title,
            coverURL: coverImageData == nil ? nil : "local-cover",
            cards: cards.enumerated().map { index, card in
                Card(
                    id: card.id,
                    packID: packID,
                    type: card.type,
                    text: card.text,
                    sortOrder: index
                )
            }
        )
    }
}
