// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Send a test delivery to a webhook subscription.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.webhooks.testWebhookSubscription
public struct ClientV1WebhooksTestOneCommand: Command {

    public let path: String = "/v1/integrations/webhooks/{webhookId}/test"
    public let method: String = "post"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1WebhooksTestOneCommand.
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
