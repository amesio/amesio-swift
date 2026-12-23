// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Change a client.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.workspaces.updateClient
public struct ClientV1WorkspacesUpdateClientCommand: Command {

    public let path: String = "/v1/workspaces/{workspaceId}/clients/{clientId}"
    public let method: String = "patch"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1WorkspacesUpdateClientCommand.
    ///
    /// - Parameters:
    ///   - headers: Extra request headers; the client's `apiKey` or `accessToken` authenticates.
    ///   - params: Path parameters.
    ///   - query: Query string parameters.
    ///   - body: Request body.
    public init(
        headers: [String: String] = [:],
        params: [String: String],
        query: [String: JSONValue]? = nil,
        body: JSONValue? = nil
    ) {
        self.headers = headers
        self.params = params
        self.query = query
        self.body = body
    }
}
