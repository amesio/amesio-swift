// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Typed errors for the Amesio API.
///
/// Each case carries the error `message`, the HTTP `statusCode` and the raw
/// response `data`; `body` decodes that data. The raw bytes, not a decoded
/// `Any`, so the error is `Sendable` and can cross tasks and actors.
public enum AmesioError: Error, Sendable {
    /// Raised when the request input is invalid (400).
    case validation(message: String, statusCode: Int, data: Data)
    /// Raised when authentication fails (401).
    case unauthorized(message: String, statusCode: Int, data: Data)
    /// Raised when the user lacks permission (403).
    case forbidden(message: String, statusCode: Int, data: Data)
    /// Raised when the resource is not found (404).
    case notFound(message: String, statusCode: Int, data: Data)
    /// Raised when a resource conflict occurs (409).
    case conflict(message: String, statusCode: Int, data: Data)
    /// Raised when the rate limit is exceeded (429).
    case rateLimit(message: String, statusCode: Int, data: Data)
    /// Raised when the server encounters an error (5xx).
    case server(message: String, statusCode: Int, data: Data)
    /// Raised for any other API error.
    case unknown(message: String, statusCode: Int, data: Data)

    /// The HTTP status code associated with this error.
    public var statusCode: Int {
        switch self {
        case .validation(_, let code, _),
             .unauthorized(_, let code, _),
             .forbidden(_, let code, _),
             .notFound(_, let code, _),
             .conflict(_, let code, _),
             .rateLimit(_, let code, _),
             .server(_, let code, _),
             .unknown(_, let code, _):
            return code
        }
    }

    /// The error message.
    public var message: String {
        switch self {
        case .validation(let msg, _, _),
             .unauthorized(let msg, _, _),
             .forbidden(let msg, _, _),
             .notFound(let msg, _, _),
             .conflict(let msg, _, _),
             .rateLimit(let msg, _, _),
             .server(let msg, _, _),
             .unknown(let msg, _, _):
            return msg
        }
    }

    /// The raw response body.
    public var data: Data {
        switch self {
        case .validation(_, _, let data),
             .unauthorized(_, _, let data),
             .forbidden(_, _, let data),
             .notFound(_, _, let data),
             .conflict(_, _, let data),
             .rateLimit(_, _, let data),
             .server(_, _, let data),
             .unknown(_, _, let data):
            return data
        }
    }

    /// The response body decoded from JSON, or nil when it is empty or not JSON.
    public var body: Any? {
        return decodeJSONBody(data)
    }
}

/// An error in what was passed to the client, thrown before any request is sent.
public enum AmesioRequestError: Error, Sendable, CustomStringConvertible, LocalizedError {
    /// The client or `send` was given both an `apiKey` and an `accessToken`.
    case conflictingCredentials

    public var description: String {
        switch self {
        case .conflictingCredentials:
            return "Pass either apiKey or accessToken to the Amesio client or to send, not both."
        }
    }

    public var errorDescription: String? {
        return description
    }
}
