import JSON

extension MCP.Server {
    @frozen public struct Empty: Equatable, Hashable, Sendable {
        public init() {}
    }
}

extension MCP.Server.Empty: MCP.Server.Input {
    public static var parameters: [MCP.Server.Parameter] { [] }

    @inlinable
    public static var coder: Coder { Coder() }
}
