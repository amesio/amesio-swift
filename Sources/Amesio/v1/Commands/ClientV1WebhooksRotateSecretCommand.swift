// Copyright (c) Amesio <support@amesio.com>

import Foundation

/// Rotate the signing secret of a webhook subscription.
///
/// See: https://amesio.com/business/docs/api/operation/client.v1.webhooks.rotateWebhookSecret
public struct ClientV1WebhooksRotateSecretCommand: Command {

    public let path: String = "/v1/integrations/webhooks/{webhookId}/rotate-secret"
    public let method: String = "post"
    public let headers: [String: String]
    public let params: [String: String]?
    public let query: [String: JSONValue]?
    public let body: JSONValue?

    /// Create a new ClientV1WebhooksRotateSecretCommand.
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
