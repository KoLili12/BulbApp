//
//  APIClient.swift
//  BulbApp
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case transport(Error)
    case http(status: Int, message: String?)
    case decoding(Error)
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .transport(let error): return error.localizedDescription
        case .http(_, let message): return message ?? "Server error"
        case .decoding: return "Failed to decode response"
        case .unauthorized: return "Session expired, please log in again"
        }
    }
}

private struct APIErrorResponse: Decodable {
    struct ErrorBody: Decodable {
        let message: String?
    }
    let error: ErrorBody?
    let message: String?
}

struct APIClient {
    static let baseURL = URL(string: "http://localhost:8080/api/v1")!

    let session: URLSession
    weak var sessionStore: SessionStore?

    init(session: URLSession = .shared, sessionStore: SessionStore? = nil) {
        self.session = session
        self.sessionStore = sessionStore
    }

    func request<Response: Decodable>(
        method: String,
        path: String,
        body: Encodable? = nil,
        authorized: Bool = false,
        as: Response.Type = Response.self
    ) async throws -> Response {
        let url = Self.baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if authorized, let token = sessionStore?.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            do {
                let encoder = JSONEncoder()
                encoder.keyEncodingStrategy = .convertToSnakeCase
                request.httpBody = try encoder.encode(AnyEncodable(body))
            } catch {
                throw APIError.transport(error)
            }
        }

        return try await send(request, authorized: authorized, as: Response.self)
    }

    func uploadMultipart<Response: Decodable>(
        method: String = "POST",
        path: String,
        fieldName: String = "file",
        fileName: String,
        mimeType: String,
        data: Data,
        authorized: Bool = false,
        as: Response.Type = Response.self
    ) async throws -> Response {
        let url = Self.baseURL.appendingPathComponent(path)
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if authorized, let token = sessionStore?.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(fileName)\"\r\n")
        body.append("Content-Type: \(mimeType)\r\n\r\n")
        body.append(data)
        body.append("\r\n--\(boundary)--\r\n")
        request.httpBody = body

        return try await send(request, authorized: authorized, as: Response.self)
    }

    private func send<Response: Decodable>(
        _ request: URLRequest,
        authorized: Bool,
        as: Response.Type
    ) async throws -> Response {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.transport(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.http(status: -1, message: "Invalid response")
        }

        guard (200..<300).contains(http.statusCode) else {
            let message = (try? JSONDecoder().decode(APIErrorResponse.self, from: data))
                .flatMap { $0.error?.message ?? $0.message }
            if http.statusCode == 401 && authorized {
                Task { @MainActor in
                    sessionStore?.clear()
                }
                throw APIError.unauthorized
            }
            throw APIError.http(status: http.statusCode, message: message ?? defaultMessage(for: http.statusCode))
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            if let date = Self.fractionalISO8601.date(from: value) ?? Self.iso8601.date(from: value) {
                return date
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(value)")
        }
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }

    private static let fractionalISO8601: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let iso8601 = ISO8601DateFormatter()
}

private extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}

private struct AnyEncodable: Encodable {
    let value: Encodable
    init(_ value: Encodable) { self.value = value }
    func encode(to encoder: Encoder) throws { try value.encode(to: encoder) }
}

private func defaultMessage(for status: Int) -> String {
    switch status {
    case 400: return "Invalid request"
    case 401: return "Invalid email or password"
    case 404: return "Not found"
    case 409: return "Already exists"
    case 429: return "Too many attempts, try again later"
    case 500..<600: return "Server error, try again later"
    default: return "Request failed (\(status))"
    }
}
