#if Interface
    public import Interface
    public import MCP

    extension MCP.Server.Tool {
        @frozen public struct Description: Sendable {
            public var operation: ObjectIdentifier
            public var names: [String]?
            public var text: String

            public init<Operation: Interface::Interface.Operation.Declared>(
                _ operation: Operation.Type,
                under names: [String]? = nil,
                _ text: String
            ) {
                self.operation = ObjectIdentifier(operation)
                self.names = names
                self.text = text
            }
        }
    }
#endif
