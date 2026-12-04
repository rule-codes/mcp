public import JSON
public import Model_Context_Protocol
import RFC_8259

extension MCP.Tool.Call.Result {
    public init(value: JSON, outcome: Outcome = .succeeded, layout: Layout = .compact) {
        self.init(
            content: [.text(value.serialize(pretty: layout == .pretty))],
            structuredContent: IETF.RFC.`8259`.Value(value),
            isError: outcome == .failed
        )
    }

    public static func failure(_ message: String) -> MCP.Tool.Call.Result {
        MCP.Tool.Call.Result(value: .object([("error", .string(message))]), outcome: .failed)
    }
}

extension MCP.Tool.Call.Result {

    @available(*, deprecated, message: "rewrite: Result.init(value: $0, outcome: $1 ? .failed : .succeeded)")
    @_disfavoredOverload
    public init(value: JSON, isError: Bool) {
        self.init(value: value, outcome: isError ? .failed : .succeeded)
    }

    @available(*, deprecated, message: "rewrite: Result.init(value: $0, outcome: $1 ? .failed : .succeeded, layout: $2)")
    @_disfavoredOverload
    public init(value: JSON, isError: Bool, layout: Layout) {
        self.init(value: value, outcome: isError ? .failed : .succeeded, layout: layout)
    }
}
