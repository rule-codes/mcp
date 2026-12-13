import IETF_RFC_8259
public import JSON
public import Model_Context_Protocol

extension MCP.Server {
    @frozen public struct Tool: Sendable {
        public var definition: ModelContextProtocol.Tool
        public var call: @Sendable (JSON) async -> ModelContextProtocol.Tool.Call.Result

        public init(
            definition: ModelContextProtocol.Tool,
            call: @escaping @Sendable (JSON) async -> ModelContextProtocol.Tool.Call.Result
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
        call: @escaping @Sendable (JSON) async -> ModelContextProtocol.Tool.Call.Result
    ) {
        let annotations = ModelContextProtocol.Tool.Annotations(
            readOnlyHint: environment == .unmodified,
            destructiveHint: false,
            openWorldHint: false
        )
        self.init(
            definition: ModelContextProtocol.Tool(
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
    public init(
        name: String,
        description: String,
        parameters: [MCP.Server.Parameter],
        annotations: ModelContextProtocol.Tool.Annotations = ModelContextProtocol.Tool.Annotations(),
        call: @escaping @Sendable (JSON) async -> ModelContextProtocol.Tool.Call.Result
    ) {
        self.init(
            definition: ModelContextProtocol.Tool(
                name: name,
                description: description,
                inputSchema: IETF.RFC.`8259`.Value(parameters.schema),
                annotations: annotations
            ),
            call: call
        )
    }
}
