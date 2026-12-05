public import JSON
public import Linux_Foundation_Model_Context_Protocol
import IETF_RFC_8259

extension LinuxFoundation.ModelContextProtocol.Server {
    public struct Tool: Sendable {
        public var definition: LinuxFoundation.ModelContextProtocol.Tool
        public var call: @Sendable (JSON) async -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result

        public init(
            definition: LinuxFoundation.ModelContextProtocol.Tool,
            call: @escaping @Sendable (JSON) async -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result
        ) {
            self.definition = definition
            self.call = call
        }
    }
}

extension LinuxFoundation.ModelContextProtocol.Server.Tool {
    public init(
        name: String,
        description: String,
        input: JSON,
        environment: Environment,
        call: @escaping @Sendable (JSON) async -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result
    ) {
        let annotations = LinuxFoundation.ModelContextProtocol.Tool.Annotations(
            readOnlyHint: environment == .unmodified,
            destructiveHint: false,
            openWorldHint: false
        )
        self.init(
            definition: LinuxFoundation.ModelContextProtocol.Tool(
                name: name,
                description: description,
                inputSchema: IETF.RFC.`8259`.Value(input),
                annotations: annotations
            ),
            call: call
        )
    }
}

extension LinuxFoundation.ModelContextProtocol.Server.Tool {
    /// A tool whose input schema is built from its parameters, as `[MCP.Server.Parameter].schema` describes.
    public init(
        name: String,
        description: String,
        parameters: [LinuxFoundation.ModelContextProtocol.Server.Parameter],
        annotations: LinuxFoundation.ModelContextProtocol.Tool.Annotations = LinuxFoundation.ModelContextProtocol.Tool.Annotations(),
        call: @escaping @Sendable (JSON) async -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result
    ) {
        self.init(
            definition: LinuxFoundation.ModelContextProtocol.Tool(
                name: name,
                description: description,
                inputSchema: IETF.RFC.`8259`.Value(parameters.schema),
                annotations: annotations
            ),
            call: call
        )
    }
}

extension LinuxFoundation.ModelContextProtocol.Server.Tool {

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
