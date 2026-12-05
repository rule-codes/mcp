public import Linux_Foundation_Model_Context_Protocol

extension LinuxFoundation.ModelContextProtocol.Server.Tool {
    /// Whether a tool leaves its environment as it found it: the protocol's `readOnlyHint`.
    public enum Environment: Sendable, Hashable {
        case unmodified
        case modified
    }
}
