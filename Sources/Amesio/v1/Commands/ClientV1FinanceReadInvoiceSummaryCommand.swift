// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Get one workspace invoice without the payer.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.finance.getWorkspaceInvoiceSummary
public struct ClientV1FinanceReadInvoiceSummaryCommand: Command {

    public let path: String = "/v1/workspaces/{workspaceId}/invoice-summaries/{invoiceId}"
    public let method: String = "get"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1FinanceReadInvoiceSummaryCommand.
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
