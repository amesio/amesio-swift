// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Partial update of a webhook subscription.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.webhooks.updateWebhookSubscription
public struct ClientV1WebhooksUpdateOneCommand: Command {

    public let path: String = "/v1/integrations/webhooks/{webhookId}"
    public let method: String = "patch"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1WebhooksUpdateOneCommand.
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
