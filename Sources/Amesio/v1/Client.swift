// Copyright (c) Amesio <support@amesio.com>

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// HTTP client for communicating with the Amesio API.
///
/// `Sendable`: its configuration is immutable once created, so one client can be
/// shared by every task and actor of an app.
public final class Client: Sendable {

    /// SDK version.
    public static let version = "1.0.8"

    /// The SDK's own product, `amesio-swift/<version>`: the part of the agent
    /// string every client shares.
    static let sdkUserAgent = "amesio-swift/\(version)"

    private static let maxUserAgentProducts = 8
    private static let maxUserAgentProductLength = 64

    /// RFC 9110 token characters, as ASCII bytes.
    private static let tokenBytes = Set("!#$%&'*+-.^_`|~0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz".utf8)

    /// One `name/version` product: both halves non-empty RFC 9110 tokens, at
    /// most 64 characters in all.
    static func isUserAgentProduct(_ entry: String) -> Bool {
        guard entry.utf8.count <= maxUserAgentProductLength else { return false }

        let halves = entry.utf8.split(separator: UInt8(ascii: "/"), omittingEmptySubsequences: false)

        guard halves.count == 2 else { return false }

        return halves.allSatisfy { !$0.isEmpty && $0.allSatisfy(tokenBytes.contains) }
    }

    /// Sent as `X-User-Agent`, built once per client:
    /// `[<product>/<version> ...] amesio-swift/<version>`.
    /// An entry that is not a valid product is dropped rather than failing the
    /// client, so a library that passes an undefined version never breaks its
    /// users' requests; at most the first 8 valid entries are kept, in order.
    static func userAgent(products: [String]) -> String {
        let kept = products.filter(isUserAgentProduct).prefix(maxUserAgentProducts)

        return (kept + [sdkUserAgent]).joined(separator: " ")
    }

    /// Whether `AMESIO_TELEMETRY_DISABLED` is `1` or `true` (any case,
    /// surrounding whitespace ignored).
    static func isTelemetryDisabledByEnvironment() -> Bool {
        guard let value = ProcessInfo.processInfo.environment["AMESIO_TELEMETRY_DISABLED"] else { return false }

        let flag = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return flag == "1" || flag == "true"
    }

    private let endpoint: String
    private let defaultHeaders: [String: String]
    private let session: URLSession
    private let maxRetries: Int
    private let retryBaseDelay: Double

    /// Create a new Client with the given configuration options.
    ///
    /// - Parameters:
    ///   - endpoint: Base URL for the API.
    ///   - apiKey: Workspace API key, sent in the `X-API-Key` header.
    ///   - accessToken: OAuth access token of an installed app, sent as `Authorization: Bearer <token>`.
    ///     Pass `apiKey` or `accessToken`, not both; an empty string counts as not given.
    ///   - headers: Default headers to include in every request.
    ///   - timeout: Request timeout in seconds.
    ///   - maxRetries: Maximum number of retries for retryable errors.
    ///   - retryBaseDelay: Base delay in seconds for exponential backoff.
    ///   - userAgentProducts: `name/version` products that name what is built
    ///     on the SDK, sent in front of it: `["my-crm-sync/2.1.0"]` gives
    ///     `my-crm-sync/2.1.0 amesio-swift/<version>`. An entry that is not a
    ///     valid RFC 9110 token pair or is longer than 64 characters is ignored,
    ///     and only the first 8 valid entries are kept. An `X-User-Agent` in
    ///     `headers` still replaces the whole value.
    ///   - telemetryDisabled: Send no `X-User-Agent`, and ignore
    ///     `userAgentProducts`; headers in `headers` still go out untouched.
    ///     Setting the environment variable `AMESIO_TELEMETRY_DISABLED` to `1`
    ///     or `true` (any case) has the same effect. The SDK never sets
    ///     `User-Agent` either way: `URLSession` sends its own, or the one given
    ///     in `headers`.
    /// - Throws: `AmesioRequestError.conflictingCredentials` when both `apiKey`
    ///   and `accessToken` are given.
    public init(
        endpoint: String = "https://api.amesio.com",
        apiKey: String? = nil,
        accessToken: String? = nil,
        headers: [String: String] = [:],
        timeout: Double = 30.0,
        maxRetries: Int = 3,
        retryBaseDelay: Double = 0.5,
        userAgentProducts: [String] = [],
        telemetryDisabled: Bool = false
    ) throws {
        // Refused before anything is built: which credential to send would be ambiguous.
        if let key = apiKey, !key.isEmpty, let token = accessToken, !token.isEmpty {
            throw AmesioRequestError.conflictingCredentials
        }

        self.endpoint = endpoint
        self.maxRetries = maxRetries
        self.retryBaseDelay = retryBaseDelay

        var merged: [String: String] = [:]

        if !telemetryDisabled && !Client.isTelemetryDisabledByEnvironment() {
            merged["X-User-Agent"] = Client.userAgent(products: userAgentProducts)
        }

        // A caller header wins over the SDK's X-User-Agent, whatever its case:
        // `URLRequest` folds case, and the dictionary is applied in no set order.
        for (key, value) in headers {
            merged = merged.filter { $0.key.lowercased() != key.lowercased() }
            merged[key] = value
        }

        if let key = apiKey, !key.isEmpty {
            merged["X-API-Key"] = key
        }
        if let token = accessToken, !token.isEmpty {
            merged["Authorization"] = "Bearer \(token)"
        }
        self.defaultHeaders = merged

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = timeout
        self.session = URLSession(configuration: config)
    }

    /// The default headers for one logical call, on a copy, so the client and
    /// concurrent calls never see another call's credential. A `credential`
    /// given to `send` replaces every credential header the client would send,
    /// however it was spelled in `headers`. A POST or PATCH gets one
    /// `Idempotency-Key`, minted here, before the retry loop, so every attempt
    /// carries the same key and a retry of a request the server already applied
    /// is not applied twice. A key the caller set on the command wins (command
    /// headers are applied after these).
    private func headersForCall(_ command: any Command, credential: (name: String, value: String)?) -> [String: String] {
        var headers = defaultHeaders

        if let credential = credential {
            headers = headers.filter { !Client.isCredentialHeader($0.key) }
            headers[credential.name] = credential.value
        }

        let method = command.method.uppercased()

        guard method == "POST" || method == "PATCH" else { return headers }

        let hasKey = command.headers.keys.contains { $0.lowercased() == "idempotency-key" }

        guard !hasKey else { return headers }

        headers["Idempotency-Key"] = UUID().uuidString.lowercased()

        return headers
    }

    private static func isCredentialHeader(_ name: String) -> Bool {
        let lower = name.lowercased()

        return lower == "x-api-key" || lower == "authorization"
    }

    /// The header a credential given to `send` is sent in, or nil for the
    /// client's. An empty string counts as not given, as it does for `init`.
    private static func requestCredential(apiKey: String?, accessToken: String?) throws -> (name: String, value: String)? {
        let key = apiKey.flatMap { $0.isEmpty ? nil : $0 }
        let token = accessToken.flatMap { $0.isEmpty ? nil : $0 }

        if key != nil && token != nil {
            throw AmesioRequestError.conflictingCredentials
        }

        if let key = key {
            return (name: "X-API-Key", value: key)
        }

        if let token = token {
            return (name: "Authorization", value: "Bearer \(token)")
        }

        return nil
    }

    private func isRetryable(_ statusCode: Int) -> Bool {
        return statusCode == 429 || statusCode >= 500
    }

    private func raiseForStatus(_ result: CommandResult) throws {
        let status = Int(result.statusCode) ?? 0

        guard status < 200 || status >= 300 else { return }

        var message = ""
        if let dict = result.body as? [String: Any], let msg = dict["message"] as? String {
            message = msg
        }

        switch status {
        case 400: throw AmesioError.validation(message: message, statusCode: status, data: result.data)
        case 401: throw AmesioError.unauthorized(message: message, statusCode: status, data: result.data)
        case 403: throw AmesioError.forbidden(message: message, statusCode: status, data: result.data)
        case 404: throw AmesioError.notFound(message: message, statusCode: status, data: result.data)
        case 409: throw AmesioError.conflict(message: message, statusCode: status, data: result.data)
        case 429: throw AmesioError.rateLimit(message: message, statusCode: status, data: result.data)
        case 500...599: throw AmesioError.server(message: message, statusCode: status, data: result.data)
        default: throw AmesioError.unknown(message: message, statusCode: status, data: result.data)
        }
    }

    /// Send a command to the API with automatic retries.
    ///
    /// A credential given here authenticates this request, and every retry of
    /// it, instead of the client's: the client's `X-API-Key` and
    /// `Authorization` headers, from its credential or its `headers`, are left
    /// out. Headers set on the command still win. The client itself is
    /// unchanged.
    ///
    /// - Parameters:
    ///   - command: The command instance to execute against the API.
    ///   - raiseOnError: If true, throws typed errors on non-2xx responses.
    ///   - apiKey: Workspace API key for this request only, sent in the `X-API-Key` header.
    ///   - accessToken: OAuth access token for this request only, sent as `Authorization: Bearer <token>`.
    /// - Returns: A CommandResult with success flag, status code, headers, and body.
    /// - Throws: `AmesioRequestError.conflictingCredentials`, before any
    ///   request, when both `apiKey` and `accessToken` are given.
    public func send(
        _ command: any Command,
        raiseOnError: Bool = true,
        apiKey: String? = nil,
        accessToken: String? = nil
    ) async throws -> CommandResult {
        var lastResult: CommandResult?
        let credential = try Client.requestCredential(apiKey: apiKey, accessToken: accessToken)
        let callHeaders = headersForCall(command, credential: credential)

        for attempt in 0...maxRetries {
            let result = try await command.send(session: session, endpoint: endpoint, defaultHeaders: callHeaders)
            lastResult = result

            if result.success { return result }

            let status = Int(result.statusCode) ?? 0

            if !isRetryable(status) || attempt == maxRetries { break }

            let delay = retryBaseDelay * pow(2.0, Double(attempt))
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }

        if raiseOnError, let result = lastResult, !result.success {
            try raiseForStatus(result)
        }

        return lastResult!
    }
}
