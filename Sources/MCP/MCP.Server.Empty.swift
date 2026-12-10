public import JSON

extension MCP.Server {
    @frozen public struct Empty: Equatable, Hashable, Sendable {
        public init() {}
    }
}

extension MCP.Server.Empty: MCP.Server.Input {
    public static var parameters: [MCP.Server.Parameter] { [] }

    public static func serialize(_ value: Self) -> JSON {
        .object([])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self()
    }
}
