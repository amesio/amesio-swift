// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// List the delivery history of a webhook subscription (paginated).
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.webhooks.listWebhookDeliveries
public struct ClientV1WebhooksReadDeliveriesCommand: Command {

    public let path: String = "/v1/integrations/webhooks/{webhookId}/deliveries"
    public let method: String = "get"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1WebhooksReadDeliveriesCommand.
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
