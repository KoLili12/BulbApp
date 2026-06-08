//
//  FlexibleCodingKey.swift
//  BulbApp
//

import Foundation

struct FlexibleCodingKey: CodingKey {
    let stringValue: String
    let intValue: Int?

    init?(stringValue: String) {
        self.stringValue = stringValue
        self.intValue = nil
    }

    init?(intValue: Int) {
        self.stringValue = String(intValue)
        self.intValue = intValue
    }
}

extension KeyedDecodingContainer where Key == FlexibleCodingKey {
    func decodeFlexible<T: Decodable>(_ type: T.Type, keys: String...) throws -> T {
        for key in keys {
            guard let codingKey = FlexibleCodingKey(stringValue: key) else { continue }
            if let value = try decodeIfPresent(type, forKey: codingKey) {
                return value
            }
        }
        throw DecodingError.keyNotFound(
            FlexibleCodingKey(stringValue: keys.first ?? "")!,
            DecodingError.Context(codingPath: codingPath, debugDescription: "Missing keys: \(keys.joined(separator: ", "))")
        )
    }

    func decodeFlexibleIfPresent<T: Decodable>(_ type: T.Type, keys: String...) throws -> T? {
        for key in keys {
            guard let codingKey = FlexibleCodingKey(stringValue: key) else { continue }
            if let value = try decodeIfPresent(type, forKey: codingKey) {
                return value
            }
        }
        return nil
    }
}
