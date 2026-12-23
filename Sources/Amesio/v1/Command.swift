// Copyright (c) Amesio <support@amesio.com>

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Result of an API command execution.
public struct CommandResult: Sendable {
    /// Whether the request was successful (2xx status).
    public let success: Bool
    /// HTTP status code as a string.
    public let statusCode: String
    /// Response headers.
    public let headers: [String: String]
    /// The raw response body.
    public let data: Data

    /// The response body decoded from JSON (a `[String: Any]` or an `[Any]`),
    /// or nil when it is empty or not JSON. Decoded on each read: the result
    /// keeps only `data`, so it stays `Sendable`.
    public var body: Any? {
        return decodeJSONBody(data)
    }
}

/// Encapsulates an API request with typed input and HTTP transport logic.
public protocol Command: Sendable {
    /// URL path template for the request.
    var path: String { get }
    /// HTTP method for the request.
    var method: String { get }
    /// Request headers.
    var headers: [String: String] { get }
    /// Path parameters.
    var params: [String: String]? { get }
    /// Query string parameters.
    var query: [String: JSONValue]? { get }
    /// Request body.
    var body: JSONValue? { get }
}

/// Decode a response body; nil when it is empty or not JSON.
func decodeJSONBody(_ data: Data) -> Any? {
    guard !data.isEmpty else { return nil }

    return try? JSONSerialization.jsonObject(with: data)
}

/// RFC 3986 unreserved characters: everything else in a path value is
/// percent-encoded, so `/`, `?` and `#` cannot add a segment, start a query or
/// start a fragment. `.urlPathAllowed` would keep `/`.
private let pathSegmentAllowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

extension Command {

    /// Replace path parameter placeholders with percent-encoded values.
    func compilePath() -> String {
        guard let params = params else { return path }

        let pattern = try! NSRegularExpression(pattern: "\\{([a-zA-Z0-9]+)\\}")
        let range = NSRange(path.startIndex..., in: path)
        var result = path

        let matches = pattern.matches(in: path, range: range).reversed()
        for match in matches {
            guard let keyRange = Range(match.range(at: 1), in: path) else { continue }
            let key = String(path[keyRange])
            if let value = params[key] {
                let fullRange = Range(match.range, in: result)!
                let encoded = value.addingPercentEncoding(withAllowedCharacters: pathSegmentAllowed) ?? value
                result.replaceSubrange(fullRange, with: encoded)
            }
        }

        return result
    }

    /// Execute the command against the API.
    ///
    /// - Parameters:
    ///   - session: The URLSession to use for sending the request.
    ///   - endpoint: The base URL for the API.
    ///   - defaultHeaders: Default headers to include in the request.
    /// - Returns: A CommandResult with success flag, status code, headers, and body.
    public func send(session: URLSession, endpoint: String, defaultHeaders: [String: String]) async throws -> CommandResult {
        var urlString = endpoint + compilePath()

        if let query = query, !query.isEmpty {
            let queryItems = query.keys.sorted().compactMap { key -> URLQueryItem? in
                guard let value = query[key]?.queryItemValue else { return nil }

                return URLQueryItem(name: key, value: value)
            }
            var components = URLComponents(string: urlString)!
            components.queryItems = queryItems.isEmpty ? nil : queryItems
            urlString = components.url!.absoluteString
        }

        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.uppercased()

        for (key, value) in defaultHeaders {
            request.setValue(value, forHTTPHeaderField: key)
        }

        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        let (data, response) = try await perform(request, on: session)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        let success = (200..<300).contains(httpResponse.statusCode)

        var responseHeaders: [String: String] = [:]
        for (key, value) in httpResponse.allHeaderFields {
            responseHeaders["\(key)"] = "\(value)"
        }

        return CommandResult(
            success: success,
            statusCode: "\(httpResponse.statusCode)",
            headers: responseHeaders,
            data: data
        )
    }
}

/// Run one request through the completion-handler API, which every supported
/// platform has, Linux (swift-corelibs-foundation) included. Nothing blocks a
/// thread: the `@Sendable` handler resumes the continuation and shares no other
/// state with the caller.
private func perform(_ request: URLRequest, on session: URLSession) async throws -> (Data, URLResponse) {
    return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<(Data, URLResponse), any Error>) in
        session.dataTask(with: request) { data, response, error in
            if let error = error {
                continuation.resume(throwing: error)

                return
            }

            guard let data = data, let response = response else {
                continuation.resume(throwing: URLError(.badServerResponse))

                return
            }

            continuation.resume(returning: (data, response))
        }.resume()
    }
}
