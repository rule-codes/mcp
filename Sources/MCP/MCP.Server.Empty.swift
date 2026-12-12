public import JSON

extension MCP.Server {
    @frozen public struct Empty: Equatable, Hashable, Sendable {
        public init() {}
    }
}

extension MCP.Server.Empty {
    @frozen
    public struct Coder: JSON.Coding, Sendable {
        @inlinable
        public init() {}

        @inlinable
        public var shape: JSON.Shape { .object([]) }

        @inlinable
        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> MCP.Server.Empty {
            try input.skip()
            return MCP.Server.Empty()
        }

        @inlinable
        public func serialize(_ output: borrowing MCP.Server.Empty, into buffer: inout [UInt8]) throws(JSON.Error) {
            buffer.append(contentsOf: "{}".utf8)
        }
    }
}

extension MCP.Server.Empty: MCP.Server.Input {
    public static var parameters: [MCP.Server.Parameter] { [] }

    @inlinable
    public static var coder: Coder { Coder() }
}
