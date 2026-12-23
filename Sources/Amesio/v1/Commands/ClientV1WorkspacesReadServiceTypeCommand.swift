// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Read one service.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.workspaces.readServiceType
public struct ClientV1WorkspacesReadServiceTypeCommand: Command {

    public let path: String = "/v1/workspaces/{workspaceId}/service-types/{serviceTypeId}"
    public let method: String = "get"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1WorkspacesReadServiceTypeCommand.
    ///
    /// - Parameters:
    ///   - headers: Extra request headers; the client's `apiKey` or `accessToken` authenticates.
    ///   - params: Path parameters.
    ///   - query: Query string parameters.
    public init(
        headers: [String: String] = [:],
        params: [String: String],
        query: [String: JSONValue]? = nil
    ) {
        self.headers = headers
        self.params = params
        self.query = query
        self.body = nil
    }
}
