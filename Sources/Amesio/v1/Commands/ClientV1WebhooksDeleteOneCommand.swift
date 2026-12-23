// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Delete a webhook subscription.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.webhooks.deleteWebhookSubscription
public struct ClientV1WebhooksDeleteOneCommand: Command {

    public let path: String = "/v1/integrations/webhooks/{webhookId}"
    public let method: String = "delete"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1WebhooksDeleteOneCommand.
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
