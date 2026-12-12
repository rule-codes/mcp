#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import JSON
    import Linux_Foundation_Model_Context_Protocol
    import MCP
    import Testing

    extension Allocations {
        static let parameter = MCP.Server.Parameter(name: "a", schema: .string)
        static let parameters = [parameter]

        @Test
        func `failure builds its error object, its text and its structured value`() {
            Self.record("LinuxFoundation.ModelContextProtocol.Tool.Call.Result.failure(_:)", expected: 4) {
                Benchmark.consume(LinuxFoundation.ModelContextProtocol.Tool.Call.Result.failure("a"))
            }
        }

        @Test
        func `a parameter's json is its schema's object`() {
            Self.record("MCP.Server.Parameter.json", expected: 1) { Benchmark.consume(Self.parameter.json) }
        }

        @Test
        func `a schema's json builds one object`() {
            Self.record("MCP.Server.Schema.json", expected: 1) { Benchmark.consume(MCP.Server.Schema.string.json) }
        }

        @Test
        func `the schema of parameters builds its properties, its required names and the object`() {
            Self.record("Swift.Array.schema", expected: 8) { Benchmark.consume(Self.parameters.schema) }
        }
    }
#endif
