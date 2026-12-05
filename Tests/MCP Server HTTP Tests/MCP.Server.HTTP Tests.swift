#if HTTP
    import Byte
    import JSON
    import MCP
    import MCP_Server_HTTP
    import IETF_RFC_3986
    import IETF_RFC_6454
    import IETF_RFC_6750
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `MCP.Server.HTTP Tests` {

        static let server = LinuxFoundation.ModelContextProtocol.Server(
            name: "test",
            version: "1.0.0",
            tools: [
                LinuxFoundation.ModelContextProtocol.Server.Tool(
                    name: "echo",
                    description: "Echoes.",
                    parameters: [LinuxFoundation.ModelContextProtocol.Server.Parameter(name: "text", schema: .string)]
                ) { arguments in
                    LinuxFoundation.ModelContextProtocol.Tool.Call.Result(value: .object([("said", arguments["text"])]))
                }
            ]
        )

        static let transport = LinuxFoundation.ModelContextProtocol.Server.HTTP(
            server: server,
            gates: [
                .origin([IETF.RFC.`6454`.Origin(serialized: "https://app.example")!]),
                .bearer(realm: "mcp") { $0.token == "secret" },
            ]
        )

        static func request(
            _ body: String,
            method: IETF.RFC.`9110`.Method = .post,
            fields: [(IETF.RFC.`9110`.Field.Name, String)] = [(.authorization, "Bearer secret")]
        ) -> IETF.RFC.`9110`.Message.Request<[Byte]> {
            IETF.RFC.`9110`.Message.Request(
                method: method,
                target: .origin(path: ["mcp"], query: nil),
                headers: IETF.RFC.`9110`.Message.Headers(
                    fields.map { IETF.RFC.`9110`.Field(name: $0.0, value: IETF.RFC.`9110`.Field.Value(unchecked: $0.1)) }
                ),
                content: [Byte](utf8: body)
            )
        }

        static func text(_ response: IETF.RFC.`9110`.Message.Response<[Byte]>) -> String {
            String(decoding: response.content ?? [], as: UTF8.self)
        }

        static func field(
            _ name: IETF.RFC.`9110`.Field.Name,
            _ response: IETF.RFC.`9110`.Message.Response<[Byte]>
        ) -> [String] {
            response.headers[name].map(\.text)
        }

        @Test
        func `a request is answered with 200 and its response`() async throws {
            let response = await Self.transport.respond(
                to: Self.request(
                    #"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"echo","arguments":{"text":"hi"}}}"#
                )
            )
            #expect(response.status == .ok)
            #expect(Self.field(.contentType, response) == ["application/json"])
            #expect(Self.field(.cacheControl, response) == ["no-store"])
            let message = try JSON.parse(Self.text(response))
            #expect(Int(message.id) == 1)
            #expect(String(message.result.structuredContent.said) == "hi")
        }

        @Test(arguments: [
            #"{"jsonrpc":"2.0","method":"notifications/initialized"}"#,
            #"{"jsonrpc":"2.0","id":9,"result":{}}"#,
        ])
        func `a notification or a response is answered with 202 and no body`(body: String) async {
            let response = await Self.transport.respond(to: Self.request(body))
            #expect(response.status == .accepted)
            #expect(response.content?.isEmpty ?? true)
            #expect(Self.field(.cacheControl, response) == ["no-store"])
        }

        @Test
        func `a missing Bearer token is refused with a bare challenge`() async {
            let response = await Self.transport.respond(
                to: Self.request(#"{"jsonrpc":"2.0","id":1,"method":"ping"}"#, fields: [])
            )
            #expect(response.status == .unauthorized)
            #expect(Self.field(.wwwAuthenticate, response) == [#"Bearer realm="mcp""#])
            #expect(Self.field(.cacheControl, response) == ["no-store"])
        }

        @Test(arguments: ["Bearer wrong", "Bearer ", "Basic c2VjcmV0"])
        func `a wrong Bearer token is refused`(authorization: String) async throws(IETF.RFC.`6750`.Bearer.Error) {
            let response = await Self.transport.respond(
                to: Self.request(#"{"jsonrpc":"2.0","id":1,"method":"ping"}"#, fields: [(.authorization, authorization)])
            )
            #expect(response.status == .unauthorized)
            let challenge = try IETF.RFC.`6750`.Bearer.Challenge.parse(
                from: Self.field(.wwwAuthenticate, response).first ?? ""
            )
            #expect(challenge.realm == "mcp")
            if authorization == "Bearer wrong" {
                #expect(challenge.error == .invalidToken)
            }
        }

        @Test
        func `two Authorization fields are an invalid request`() async {
            let response = await Self.transport.respond(
                to: Self.request(
                    #"{"jsonrpc":"2.0","id":1,"method":"ping"}"#,
                    fields: [(.authorization, "Bearer secret"), (.authorization, "Bearer secret")]
                )
            )
            #expect(response.status == .badRequest)
        }

        @Test(arguments: ["https://evil.example", "null", "https://app.example, https://evil.example", "not an origin"])
        func `a cross-origin request is refused with 403`(origin: String) async {
            let response = await Self.transport.respond(
                to: Self.request(
                    #"{"jsonrpc":"2.0","id":1,"method":"ping"}"#,
                    fields: [(.origin, origin), (.authorization, "Bearer secret")]
                )
            )
            #expect(response.status == .forbidden)
        }

        @Test
        func `a request from an allowed origin passes`() async {
            let response = await Self.transport.respond(
                to: Self.request(
                    #"{"jsonrpc":"2.0","id":1,"method":"ping"}"#,
                    fields: [(.origin, "https://APP.example:443"), (.authorization, "Bearer secret")]
                )
            )
            #expect(response.status == .ok)
        }

        @Test(arguments: [(#"{"jsonrpc":"2.0","id":7,"#, -32700), ("", -32700), ("[1,2]", -32600)])
        func `a malformed body is answered with 400 and the JSON-RPC error`(body: String, code: Int) async throws {
            let response = await Self.transport.respond(to: Self.request(body))
            #expect(response.status == .badRequest)
            #expect(Self.field(.contentType, response) == ["application/json"])
            let message = try JSON.parse(Self.text(response))
            #expect(message.id.isNull)
            #expect(Int(message.error.code) == code)
        }

        @Test
        func `a protocol error in a request is still answered with 200`() async throws {
            let response = await Self.transport.respond(
                to: Self.request(#"{"jsonrpc":"2.0","id":6,"method":"resources/list"}"#)
            )
            #expect(response.status == .ok)
            #expect(Int(try JSON.parse(Self.text(response)).error.code) == -32601)
        }

        @Test
        func `a GET is refused with 405 until server-sent events exist`() async {
            let response = await Self.transport.respond(to: Self.request("", method: .get))
            #expect(response.status == .methodNotAllowed)
            #expect(Self.field(.allow, response) == ["POST"])
        }

        @Test
        func `a transport without gates admits every request`() async {
            let response = await LinuxFoundation.ModelContextProtocol.Server.HTTP(server: Self.server).respond(
                to: Self.request(#"{"jsonrpc":"2.0","id":1,"method":"ping"}"#, fields: [])
            )
            #expect(response.status == .ok)
        }
    }
#endif
