// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Withdraw time off the app wrote.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.staff.removeStaffTimeOff
public struct ClientV1StaffRemoveTimeOffCommand: Command {

    public let path: String = "/v1/workspaces/{workspaceId}/staff/{memberId}/time-off/{externalRef}"
    public let method: String = "delete"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1StaffRemoveTimeOffCommand.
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
