extension MCP.Server.Tool {
    @frozen public enum Outcome: Sendable, Hashable {
        case succeeded
        case failed
    }
}
