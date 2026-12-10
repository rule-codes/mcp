import JSON
import MCP
import Testing

@Suite
struct `MCP.Server.Parameter Tests` {

    @Test
    func `a tool's schema is built from its parameters`() throws {
        let tool = MCP.Server.Tool(
            name: "search",
            description: "Searches.",
            parameters: [
                MCP.Server.Parameter(name: "query", schema: .string, description: "What to look for."),
                MCP.Server.Parameter(name: "limit", schema: .integer, isRequired: false),
                MCP.Server.Parameter(name: "order", schema: .choice(["new", "old"]), isRequired: false),
                MCP.Server.Parameter(name: "tags", schema: .array(.string)),
                MCP.Server.Parameter(name: "query", schema: .boolean),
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
        let schema: JSON = [MCP.Server.Parameter]().schema
        #expect(schema == .object([("type", "object"), ("properties", .object([]))]))
        #expect(schema["required"].isNull)
    }

    @Test
    func `the schemas number, boolean and object have their JSON types`() {
        #expect(MCP.Server.Schema.number.json == .object([("type", "number")]))
        #expect(MCP.Server.Schema.boolean.json == .object([("type", "boolean")]))
        #expect(MCP.Server.Schema.object.json == .object([("type", "object")]))
    }
}
