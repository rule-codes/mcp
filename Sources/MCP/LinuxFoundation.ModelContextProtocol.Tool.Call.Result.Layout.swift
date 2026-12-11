public import Linux_Foundation_Model_Context_Protocol

extension LinuxFoundation.ModelContextProtocol.Tool.Call.Result {
    // UNFROZEN: a list of output layouts that may grow.
    public enum Layout: Sendable, Hashable {
        case compact
        case pretty
    }
}
