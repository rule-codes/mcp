public import Linux_Foundation_Model_Context_Protocol

extension LinuxFoundation.ModelContextProtocol.Tool.Call.Result {
    /// Whether a tool call reaches the model as a result or as a tool error (`isError`).
    public enum Outcome: Sendable, Hashable {
        case succeeded
        case failed
    }
}
