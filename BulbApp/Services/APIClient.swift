//
//  APIClient.swift
//  BulbApp
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case transport(Error)
    /// `code` — машинный код ошибки бэкенда (`{"error":{"code","message"}}`).
    case http(status: Int, code: String?, message: String?)
    case decoding(Error)
    case unauthorized

    var code: String? {
        if case .http(_, let code, _) = self { return code }
        return nil
    }

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .transport(let error): return error.localizedDescription
        case .http(let status, let code, let message):
            return code.flatMap(Self.friendlyMessage(for:)) ?? message ?? defaultMessage(for: status)
        case .decoding: return "Failed to decode response"
        case .unauthorized: return "Session expired, please log in again"
        }
    }

    /// Тексты для кодов ошибок, на которые реагирует клиент (README сервисов).
    private static func friendlyMessage(for code: String) -> String? {
        switch code {
        case "email_taken": "An account with this e-mail already exists. Log in instead."
        case "username_taken": "This nickname is already taken"
        case "invalid_credentials": "Invalid e-mail or password"
        case "email_not_verified": "Confirm your e-mail before logging in"
        case "invalid_code": "Wrong code, try again"
        case "too_many_attempts": "Too many attempts. Request a new code."
        case "send_limit": "Too many codes sent. Try again in an hour."
        case "invalid_setup_token": "The sign-up session has expired. Start again."
        case "invalid_reset_token": "The reset link has expired. Request a new one."
        case "mail_delivery_failed": "Couldn't send the e-mail. Try again later."
        case "image_too_large": "The image is too large (max 2 MB)"
        case "unsupported_media_type": "Only JPEG, PNG and WebP images are supported"
        case "card_not_found": "Card not found"
        case "not_submittable": "This card is already sent for review"
        case "monthly_limit": "Monthly limit reached"
        case "generation_in_progress": "Analysis is already in progress"
        case "generation_limit", "generation_unavailable": "Analysis is temporarily unavailable. Please try again later."
        case "missing_attempt": "This result is no longer available"
        case "version_conflict": "This test has changed. Open the updated test to start again."
        case "session_not_found": "The game has expired. Start a new one."
        default: nil
        }
    }
}

private struct APIErrorResponse: Decodable {
    struct ErrorBody: Decodable {
        let code: String?
        let message: String?
    }
    let error: ErrorBody?
    let message: String?
}

/// Ответ без тела (204) или тело, которое клиенту не нужно.
struct EmptyResponse: Decodable {
    init() {}
    init(from decoder: Decoder) throws {}
}

/// Файл для multipart-запроса.
struct MultipartFile {
    let fieldName: String
    let fileName: String
    let mimeType: String
    let data: Data
}

struct APIClient {
    /// Все сервисы за шлюзом Traefik: `auth` — `/api/v1/auth`, truth or dare — `/api/v1/tod`.
    #if DEBUG
    static let usesLocalServer = ProcessInfo.processInfo.environment["BALB_USE_LOCAL_API"] == "1"
    #else
    static let usesLocalServer = false
    #endif

    static let baseURL = usesLocalServer
        ? URL(string: "http://api.localhost/api/v1")!
        : URL(string: "https://api.balb.app/api/v1")!

    let session: URLSession
    weak var sessionStore: SessionStore?

    init(session: URLSession = .shared, sessionStore: SessionStore? = nil) {
        self.session = session
        self.sessionStore = sessionStore
    }

    func request<Response: Decodable>(
        method: String,
        path: String,
        query: [URLQueryItem] = [],
        acceptLanguage: String? = nil,
        body: Encodable? = nil,
        authorized: Bool = false,
        as: Response.Type = Response.self
    ) async throws -> Response {
        var bodyData: Data?
        if let body {
            do {
                let encoder = JSONEncoder()
                encoder.keyEncodingStrategy = .convertToSnakeCase
                bodyData = try encoder.encode(AnyEncodable(body))
            } catch {
                throw APIError.transport(error)
            }
        }

        return try await send(authorized: authorized) { accessToken in
            var request = URLRequest(url: try url(path: path, query: query))
            request.httpMethod = method
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.setBearer(accessToken)
            if let acceptLanguage { request.setValue(acceptLanguage, forHTTPHeaderField: "Accept-Language") }
            request.httpBody = bodyData
            return request
        }
    }

    func uploadMultipart<Response: Decodable>(
        method: String = "POST",
        path: String,
        fields: [String: String] = [:],
        file: MultipartFile?,
        authorized: Bool = false,
        as: Response.Type = Response.self
    ) async throws -> Response {
        let boundary = "Boundary-\(UUID().uuidString)"
        var body = Data()
        for (name, value) in fields.sorted(by: { $0.key < $1.key }) {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }
        if let file {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(file.fieldName)\"; filename=\"\(file.fileName)\"\r\n")
            body.append("Content-Type: \(file.mimeType)\r\n\r\n")
            body.append(file.data)
            body.append("\r\n")
        }
        body.append("--\(boundary)--\r\n")

        return try await send(authorized: authorized) { accessToken in
            var request = URLRequest(url: try url(path: path, query: []))
            request.httpMethod = method
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.setBearer(accessToken)
            request.httpBody = body
            return request
        }
    }

    /// Отправляет запрос. Если access-токен протух (401), один раз обновляет
    /// пару токенов и повторяет запрос; не вышло — сессия сбрасывается.
    private func send<Response: Decodable>(
        authorized: Bool,
        makeRequest: (_ accessToken: String?) throws -> URLRequest
    ) async throws -> Response {
        let token = authorized ? sessionStore?.accessToken : nil
        let (data, http) = try await perform(makeRequest(token))

        if http.statusCode == 401, authorized, let sessionStore {
            try await sessionStore.refreshTokens(using: self)
            let (retryData, retryHTTP) = try await perform(makeRequest(sessionStore.accessToken))
            if retryHTTP.statusCode == 401 {
                sessionStore.clear()
                throw APIError.unauthorized
            }
            return try decode(retryData, http: retryHTTP)
        }

        return try decode(data, http: http)
    }

    private func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.transport(error)
        }
        guard let http = response as? HTTPURLResponse else {
            throw APIError.http(status: -1, code: nil, message: "Invalid response")
        }
        return (data, http)
    }

    private func decode<Response: Decodable>(_ data: Data, http: HTTPURLResponse) throws -> Response {
        guard (200..<300).contains(http.statusCode) else {
            let body = try? JSONDecoder().decode(APIErrorResponse.self, from: data)
            throw APIError.http(
                status: http.statusCode,
                code: body?.error?.code,
                message: body?.error?.message ?? body?.message
            )
        }

        if Response.self == EmptyResponse.self, let empty = EmptyResponse() as? Response {
            return empty
        }

        do {
            return try Self.decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }

    private func url(path: String, query: [URLQueryItem]) throws -> URL {
        let url = Self.baseURL.appendingPathComponent(path)
        guard !query.isEmpty else { return url }
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }
        components.queryItems = query
        guard let result = components.url else { throw APIError.invalidURL }
        return result
    }

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            if let date = fractionalISO8601.date(from: value) ?? iso8601.date(from: value) {
                return date
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(value)")
        }
        return decoder
    }()

    nonisolated(unsafe) private static let fractionalISO8601: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    nonisolated(unsafe) private static let iso8601 = ISO8601DateFormatter()
}

private extension URLRequest {
    mutating func setBearer(_ token: String?) {
        if let token {
            setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }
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
    case 401: return "Invalid e-mail or password"
    case 403: return "You can't do that"
    case 404: return "Not found"
    case 409: return "Already exists"
    case 413: return "The file is too large"
    case 429: return "Too many attempts, try again later"
    case 500..<600: return "Server error, try again later"
    default: return "Request failed (\(status))"
    }
}
