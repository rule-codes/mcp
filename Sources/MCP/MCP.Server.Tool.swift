public import JSON
public import Model_Context_Protocol
import RFC_8259

extension MCP.Server {
    public struct Tool: Sendable {
        public var definition: MCP.Tool
        public var call: @Sendable (JSON) async -> MCP.Tool.Call.Result

        public init(
            definition: MCP.Tool,
            call: @escaping @Sendable (JSON) async -> MCP.Tool.Call.Result
        ) {
            self.definition = definition
            self.call = call
        }
    }
}

extension MCP.Server.Tool {
    public init(
        name: String,
        description: String,
        input: JSON,
        environment: Environment,
        call: @escaping @Sendable (JSON) async -> MCP.Tool.Call.Result
    ) {
        let annotations = MCP.Tool.Annotations(
            readOnlyHint: environment == .unmodified,
            destructiveHint: false,
            openWorldHint: false
        )
        self.init(
            definition: MCP.Tool(
                name: name,
                description: description,
                inputSchema: IETF.RFC.`8259`.Value(input),
                annotations: annotations
            ),
            call: call
        )
    }
}

extension MCP.Server.Tool {
    /// A tool whose input schema is built from its parameters, as `[MCP.Server.Parameter].schema` describes.
    public init(
        name: String,
        description: String,
        parameters: [MCP.Server.Parameter],
        annotations: MCP.Tool.Annotations = MCP.Tool.Annotations(),
        call: @escaping @Sendable (JSON) async -> MCP.Tool.Call.Result
    ) {
        self.init(
            definition: MCP.Tool(
                name: name,
                description: description,
                inputSchema: IETF.RFC.`8259`.Value(parameters.schema),
                annotations: annotations
            ),
            call: call
        )
    }
}

extension MCP.Server.Tool {

    @available(
        *,
        deprecated,
        message: "rewrite: Tool.init(name: $0, description: $1, input: $2, environment: $3 ? .unmodified : .modified, call: $4)"
    )
    public init(
        name: String,
        description: String,
        input: JSON,
        isReadOnly: Bool,
        call: @escaping @Sendable (JSON) async -> MCP.Tool.Call.Result
    ) {
        self.init(
            name: name,
            description: description,
            input: input,
            environment: isReadOnly ? .unmodified : .modified,
            call: call
        )
    }
}
