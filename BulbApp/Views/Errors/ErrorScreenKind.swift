//
//  ErrorScreenKind.swift
//  BulbApp
//

import Foundation

/// Что пошло не так: от этого зависят «число» в поле точек и тексты экрана.
enum ErrorScreenKind: Equatable {
    /// Ресурс не найден (HTTP 404).
    case notFound
    /// Нет интернета или сервер недоступен.
    case offline
    /// Недоступно в регионе пользователя (HTTP 451).
    case unavailableInRegion

    /// Слово, с которого стартует «Жизнь» в поле точек.
    var seed: String {
        switch self {
        case .notFound: "404"
        case .offline: "OFF"
        case .unavailableInRegion: "451"
        }
    }

    var title: String {
        switch self {
        case .notFound: "Nothing here"
        case .offline: "No connection"
        case .unavailableInRegion: "Not available here"
        }
    }

    var message: String {
        switch self {
        case .notFound: "This page wandered off. The dots are playing Life while you decide where to go next."
        case .offline: "Check your internet and try again. The dots will keep living in the meantime."
        case .unavailableInRegion: "Balb isn't available in your region yet. We're working on it."
        }
    }

    /// Сопоставляет ошибку сетевого слоя с экраном. `nil` — ошибка не из этих трёх.
    init?(error: Error) {
        if let apiError = error as? APIError {
            switch apiError {
            case .transport(let underlying):
                guard let urlError = underlying as? URLError,
                      Self.offlineCodes.contains(urlError.code) else { return nil }
                self = .offline
            case .http(let status, let code, _):
                if status == 451 || code == "region_unavailable" {
                    self = .unavailableInRegion
                } else if status == 404 {
                    self = .notFound
                } else {
                    return nil
                }
            default:
                return nil
            }
            return
        }

        if let urlError = error as? URLError, Self.offlineCodes.contains(urlError.code) {
            self = .offline
            return
        }

        if let serviceError = error as? ServiceError {
            switch serviceError {
            case .notFound: self = .notFound
            case .network: self = .offline
            default: return nil
            }
            return
        }

        return nil
    }

    private static let offlineCodes: Set<URLError.Code> = [
        .notConnectedToInternet,
        .networkConnectionLost,
        .timedOut,
        .cannotFindHost,
        .cannotConnectToHost,
        .dataNotAllowed,
        .internationalRoamingOff
    ]
}
