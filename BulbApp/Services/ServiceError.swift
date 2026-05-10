//
//  ServiceError.swift
//  BulbApp
//

import Foundation

enum ServiceError: Error, LocalizedError {
    case notFound
    case network
    case decoding
    case unknown

    var errorDescription: String? {
        switch self {
        case .notFound: return "Resource not found"
        case .network: return "Network error"
        case .decoding: return "Failed to decode response"
        case .unknown: return "Unknown error"
        }
    }
}
