import JSON
import MCP
import Testing

@Suite
struct `MCP.Server.Parameter Tests` {

    @Test
    func `a tool's schema is built from its parameters`() throws {
        let tool = LinuxFoundation.ModelContextProtocol.Server.Tool(
            name: "search",
            description: "Searches.",
            parameters: [
                LinuxFoundation.ModelContextProtocol.Server.Parameter(name: "query", schema: .string, description: "What to look for."),
                LinuxFoundation.ModelContextProtocol.Server.Parameter(name: "limit", schema: .integer, isRequired: false),
                LinuxFoundation.ModelContextProtocol.Server.Parameter(name: "order", schema: .choice(["new", "old"]), isRequired: false),
                LinuxFoundation.ModelContextProtocol.Server.Parameter(name: "tags", schema: .array(.string)),
                LinuxFoundation.ModelContextProtocol.Server.Parameter(name: "query", schema: .boolean),
            ],
            annotations: LinuxFoundation.ModelContextProtocol.Tool.Annotations(readOnlyHint: true)
        ) { _ in .failure("unused") }
        let schema = JSON(tool.definition.inputSchema)
        let expected = try JSON.parse(
            #"""
            {"type":"object","properties":{
              "query":{"type":"string","description":"What to look for."},
              "limit":{"type":"integer"},
              "order":{"type":"string","enum":["new","old"]},
              "tags":{"type":"array","items":{"type":"string"}}
            },"required":["query","tags"]}
            """#
        )
        #expect(schema == expected)
        #expect(tool.definition.annotations?.readOnlyHint == true)
    }

    @Test
    func `a tool without parameters takes an empty object and requires nothing`() {
        let schema: JSON = [LinuxFoundation.ModelContextProtocol.Server.Parameter]().schema
        #expect(schema == .object([("type", "object"), ("properties", .object([]))]))
        #expect(schema["required"].isNull)
    }

    @Test
    func `the schemas number, boolean and object have their JSON types`() {
        #expect(LinuxFoundation.ModelContextProtocol.Server.Schema.number.json == .object([("type", "number")]))
        #expect(LinuxFoundation.ModelContextProtocol.Server.Schema.boolean.json == .object([("type", "boolean")]))
        #expect(LinuxFoundation.ModelContextProtocol.Server.Schema.object.json == .object([("type", "object")]))
    }
}
