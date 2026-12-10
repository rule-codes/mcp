package import JSON_RPC
import Linux_Foundation_Model_Context_Protocol

extension MCP.Server {
    package enum Outcome: Sendable {
        case answer(JSON_RPC::JSON_RPC.Response)
        case refusal(JSON_RPC::JSON_RPC.Response)
        case none
    }
}
