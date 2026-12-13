public import JSON

extension MCP.Server.Empty {
    @frozen
    public struct Coder: Sendable {
        @inlinable
        public init() {}
    }
}

extension MCP.Server.Empty.Coder: JSON.Coding {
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
