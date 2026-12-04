package import JSON_RPC_Standard
import Model_Context_Protocol

extension MCP.Server {
    /// What `MCP.Server.outcome(of:)` makes of one message.
    package enum Outcome: Sendable {
        /// The response to a request.
        case answer(JSON_RPC.Response)
        /// An error response with a null id, for text that is not JSON or JSON that is not a request.
        case refusal(JSON_RPC.Response)
        /// No answer is due: the message is a notification, or a response.
        case none
    }
}
