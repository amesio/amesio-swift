// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Write a staff member's time off under the app's own reference.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.staff.upsertStaffTimeOff
public struct ClientV1StaffUpsertTimeOffCommand: Command {

    public let path: String = "/v1/workspaces/{workspaceId}/staff/{memberId}/time-off/{externalRef}"
    public let method: String = "put"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1StaffUpsertTimeOffCommand.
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
