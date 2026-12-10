import Linux_Foundation_Model_Context_Protocol

extension MCP.Server.Tool {
    @frozen public enum Environment: Sendable, Hashable {
        case unmodified
        case modified
    }
}
