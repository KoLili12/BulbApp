//
//  PackStatus.swift
//  BulbApp
//

import Foundation

enum PackStatus: String, Codable, Hashable {
    case draft
    case pending
    case published
    case rejected
}
