import IETF_RFC_8259
public import JSON
public import Linux_Foundation_Model_Context_Protocol

extension LinuxFoundation.ModelContextProtocol.Tool.Call.Result {
    public init(value: JSON, outcome: MCP.Server.Tool.Outcome = .succeeded, layout: JSON.Layout = .compacted) {
        self.init(
            content: [.text(value.serialize(layout: layout))],
            structuredContent: IETF.RFC.`8259`.Value(value),
            isError: outcome == .failed
        )
    }

    public static func failure(_ message: String) -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result {
        LinuxFoundation.ModelContextProtocol.Tool.Call.Result(value: .object([("error", .string(message))]), outcome: .failed)
    }
}
