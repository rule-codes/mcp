import JSON
import MCP
import Testing

@Suite
struct `MCP.Server.Input Tests` {

    enum Mode: String, CaseIterable, Sendable {
        case fast
        case thorough
    }

    enum Echo {
        struct Input: MCP.Server.Input {
            let text: String
            let mode: Mode

            static var parameters: [MCP.Server.Parameter] {
                [
                    .init(name: "text", schema: .string, description: "Text to echo"),
                    .init(name: "mode", schema: .choice(of: Mode.self), isRequired: false),
                ]
            }

            static func serialize(_ value: Self) -> JSON {
                .object([("text", .string(value.text)), ("mode", .string(value.mode.rawValue))])
            }

            static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
                guard json["text"].isString else {
                    throw .missingKey("text")
                }
                let text = try String(json: json["text"])
                let modeRaw: String =
                    if json["mode"].isString {
                        try String(json: json["mode"])
                    } else {
                        Mode.fast.rawValue
                    }
                guard let mode = Mode(rawValue: modeRaw) else {
                    throw .typeMismatch(expected: "Mode", got: modeRaw)
                }
                return Self(text: text, mode: mode)
            }
        }

        struct Output: JSON.Serializable, Sendable {
            let echoed: String

            static func serialize(_ value: Self) -> JSON {
                .object([("echoed", .string(value.echoed))])
            }

            static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
                guard json["echoed"].isString else { throw .missingKey("echoed") }
                return Self(echoed: try String(json: json["echoed"]))
            }
        }

        enum Failure: Swift.Error {
            case rejected
        }
    }

    @Test
    func `typed tool derives schema and decodes input and encodes output`() async throws {
        let tool = MCP.Server.Tool(
            name: "typed_echo",
            description: "Echoes with mode.",
            input: Echo.Input.self,
            environment: .unmodified
        ) { input throws(Echo.Failure) -> Echo.Output in
            if input.text.isEmpty { throw .rejected }
            return Echo.Output(echoed: "\(input.mode.rawValue):\(input.text)")
        }

        let server = MCP.Server(
            name: "typed-test",
            version: "1.0.0",
            instructions: "",
            tools: [tool]
        )

        let listRaw = try #require(await server.respond(to: #"{"jsonrpc":"2.0","id":1,"method":"tools/list"}"#))
        let list = try JSON.parse(listRaw)
        let schema = list.result.tools[0].inputSchema
        #expect(String(schema.type) == "object")
        #expect(String(schema.properties.text.type) == "string")
        #expect(schema.properties.mode.enum.array?.map(String.init) == ["fast", "thorough"])

        let okRaw = try #require(
            await server.respond(
                to: #"{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"typed_echo","arguments":{"text":"hi","mode":"thorough"}}}"#
            )
        )
        let ok = try JSON.parse(okRaw)
        #expect(Bool(ok.result.isError) == false)
        #expect(String(ok.result.structuredContent.echoed) == "thorough:hi")

        let badRaw = try #require(
            await server.respond(
                to: #"{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"typed_echo","arguments":{}}}"#
            )
        )
        let bad = try JSON.parse(badRaw)
        #expect(Bool(bad.result.isError) == true)
    }
}
