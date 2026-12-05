#if HTTP
    public import Byte
    public import MCP
    public import IETF_RFC_9110

    extension LinuxFoundation.ModelContextProtocol.Server {
        /// The Streamable HTTP transport of the Model Context Protocol: one JSON-RPC message per POST, answered in the
        /// body of the HTTP response. It is a function of a request to a response, so any HTTP server can mount it.
        ///
        /// Server-sent events and sessions are not offered yet: a GET is refused with 405, and no `Mcp-Session-Id` is
        /// issued or read.
        public struct HTTP: Sendable {
            public var server: LinuxFoundation.ModelContextProtocol.Server
            /// Checks every request passes before its body is read, in order. The first gate that refuses answers.
            public var gates: [LinuxFoundation.ModelContextProtocol.Server.Gate]

            public init(server: LinuxFoundation.ModelContextProtocol.Server, gates: [LinuxFoundation.ModelContextProtocol.Server.Gate] = []) {
                self.server = server
                self.gates = gates
            }
        }
    }

    extension LinuxFoundation.ModelContextProtocol.Server.HTTP {
        public func respond(
            to request: IETF.RFC.`9110`.Message.Request<[Byte]>
        ) async -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            var response = await answer(request)
            response.headers.remove(.cacheControl)
            response.headers.append(IETF.RFC.`9110`.Field(name: .cacheControl, value: Self.noStore))
            return response
        }

        func answer(
            _ request: IETF.RFC.`9110`.Message.Request<[Byte]>
        ) async -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            for gate in gates {
                if let refusal = await gate.refuse(request) { return refusal }
            }
            guard request.method == .post else {
                return IETF.RFC.`9110`.Message.Response(
                    status: .methodNotAllowed,
                    headers: [IETF.RFC.`9110`.Field(name: .allow, value: Self.post)],
                    content: []
                )
            }
            let line = String(decoding: request.content ?? [], as: UTF8.self)
            switch await server.outcome(of: line) {
            case .answer(let message):
                return Self.json(.ok, LinuxFoundation.ModelContextProtocol.Server.line(message))

            case .refusal(let message):
                return Self.json(.badRequest, LinuxFoundation.ModelContextProtocol.Server.line(message))

            case .none:
                return IETF.RFC.`9110`.Message.Response(status: .accepted, content: [])
            }
        }

        static func json(
            _ status: IETF.RFC.`9110`.Status,
            _ text: String
        ) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            IETF.RFC.`9110`.Message.Response(
                status: status,
                headers: [IETF.RFC.`9110`.Field(name: .contentType, value: Self.applicationJSON)],
                content: [Byte](utf8: text)
            )
        }

        static let noStore = IETF.RFC.`9110`.Field.Value(unchecked: "no-store")
        static let post = IETF.RFC.`9110`.Field.Value(unchecked: "POST")
        static let applicationJSON = IETF.RFC.`9110`.Field.Value(unchecked: "application/json")
    }
#endif
