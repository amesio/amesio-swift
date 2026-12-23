# Amesio

Official Amesio Swift SDK.

📖 **[Documentation](https://amesio.com/business/docs/sdks/swift)** · 🐙 **[Source](https://github.com/amesio/amesio-swift)**

## Install

Swift Package Manager installs it from this repository's release tags:

```swift
dependencies: [
    .package(url: "https://github.com/amesio/amesio-swift.git", from: "1.0.8")
]
```

and add `.product(name: "Amesio", package: "amesio-swift")` to your target's dependencies.

## Supported runtimes

Swift 6.0 or later (Xcode 16), on macOS 13, iOS 16 and Linux. The package is in the Swift 6 language mode, and its client, commands, results and errors are `Sendable`.

## Quick start

```swift
import Amesio

let client = try Client(apiKey: ProcessInfo.processInfo.environment["AMESIO_API_KEY"])

let result = try await client.send(ClientV1UsersWhoamiCommand(params: [:]))

print(result.body ?? "")
```

The client talks to `https://api.amesio.com` unless you pass `endpoint`.

## Authentication

| Option | Sent as | For |
|---|---|---|
| `apiKey` | `X-API-Key: <key>` | Server-side code acting for your own workspace. Never ship a key to a browser or an app. |
| `accessToken` | `Authorization: Bearer <token>` | An app's OAuth access token, for workspaces and people who installed it. |

Pass one or the other: with both, `Client` throws `AmesioRequestError.conflictingCredentials`. An API key cannot book, move or cancel a booking, charge, or add a client: those take an app's access token.

To send one request with another credential, pass `apiKey` or `accessToken` to `send`:

```swift
let result = try await client.send(ClientV1UsersWhoamiCommand(params: [:]), accessToken: "<user-access-token>")
```

A credential given to `send` replaces the client's for that request only.

## Errors

`send` throws an `AmesioError` on a non-2xx answer (pass `raiseOnError: false` to get the result instead):
`.validation` (400), `.unauthorized` (401), `.forbidden` (403), `.notFound` (404), `.conflict` (409), `.rateLimit`
(429), `.server` (5xx) and `.unknown`, each with `message`, `statusCode` and the raw response `data` (`body` decodes
it).

```swift
do {
    _ = try await client.send(ClientV1WorkspacesReadWorkspaceBookingCommand(
        params: ["workspaceId": "<workspace-id>", "bookingId": "<booking-id>"]
    ))
} catch AmesioError.notFound(let message, _, _) {
    print(message)
}
```

## Request values

A command's `query` and `body` are `JSONValue`s: write them as literals (`["limit": 25, "tags": ["a"], "note": nil]`)
and wrap a variable in its case (`.string(cursor)`, `.int(limit)`).

## Pagination

A list answers `{ "items": [...], "nextCursor": "..." }`. Send the same command again with `cursor` set to
`nextCursor` until it is absent:

```swift
var cursor: String?

repeat {
    var query: [String: JSONValue] = ["limit": 100]

    if let cursor {
        query["cursor"] = .string(cursor)
    }

    let result = try await client.send(ClientV1WorkspacesReadWorkspaceBookingsCommand(
        params: ["workspaceId": "<workspace-id>"],
        query: query
    ))

    let page = result.body as? [String: Any] ?? [:]

    print(page["items"] ?? [])

    cursor = page["nextCursor"] as? String
} while cursor != nil
```

For full usage and API reference, see the [documentation](https://amesio.com/business/docs/sdks/swift).

## Telemetry

Every request this SDK sends carries an `X-User-Agent` header naming the SDK and its version, for example
`amesio-swift/1.0.0`. Nothing else about the
machine it runs on is collected: never host names, internal IP addresses, directory paths, environment variables,
installed package lists, the language or runtime version, the operating system or the user.

Amesio uses this header only for maintaining API compatibility, debugging, and planning SDK deprecations. It keeps
only aggregate counts per software name and version, never stored with your account, API key or IP address. See the
[Privacy Policy](https://amesio.com/legal/privacy).

To turn it off, pass `telemetryDisabled: true` when you create the client, or set the environment variable
`AMESIO_TELEMETRY_DISABLED=1`.

```swift
let client = try Client(
    apiKey: ProcessInfo.processInfo.environment["AMESIO_API_KEY"],
    telemetryDisabled: true
)
```

## License

[Apache 2.0](https://github.com/amesio/amesio-swift/blob/main/LICENSE)
