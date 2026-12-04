public import Model_Context_Protocol

extension MCP.Tool.Call.Result {
    /// Whether a tool call reaches the model as a result or as a tool error (`isError`).
    public enum Outcome: Sendable, Hashable {
        case succeeded
        case failed
    }
}
