// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Book a service for a client.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.workspaces.createWorkspaceBooking
public struct ClientV1WorkspacesCreateBookingCommand: Command {

    public let path: String = "/v1/workspaces/{workspaceId}/bookings"
    public let method: String = "post"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1WorkspacesCreateBookingCommand.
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
