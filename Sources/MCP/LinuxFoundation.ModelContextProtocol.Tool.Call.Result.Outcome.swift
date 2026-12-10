public import Linux_Foundation_Model_Context_Protocol

extension LinuxFoundation.ModelContextProtocol.Tool.Call.Result {
    @frozen public enum Outcome: Sendable, Hashable {
        case succeeded
        case failed
    }
}
