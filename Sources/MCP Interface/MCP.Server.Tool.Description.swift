#if Interface
    public import Interface
    public import MCP

    extension MCP.Server.Tool {
        // UNFROZEN: the description of a tool will gain fields (title, further annotations).
        public struct Description: Sendable {
            public var operation: ObjectIdentifier
            public var names: [String]?
            public var text: String
            public var prefix: String?
            public var environment: MCP.Server.Tool.Environment?
            public var members: [String: String]

            public init<Operation: Interface::Interface.Operation.Declared>(
                _ operation: Operation.Type,
                under names: [String]? = nil,
                prefix: String? = nil,
                environment: MCP.Server.Tool.Environment? = nil,
                members: [String: String] = [:],
                _ text: String
            ) {
                self.operation = ObjectIdentifier(operation)
                self.names = names
                self.prefix = prefix
                self.environment = environment
                self.text = text
                self.members = members
            }
        }
    }
#endif
