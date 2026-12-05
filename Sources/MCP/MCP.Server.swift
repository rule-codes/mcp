import JSON
package import JSONRPC_JSON_RPC
public import Linux_Foundation_Model_Context_Protocol
import IETF_RFC_8259

extension LinuxFoundation.ModelContextProtocol {
    public struct Server: Sendable {
        public var info: LinuxFoundation.ModelContextProtocol.Implementation
        public var instructions: String?
        public var tools: [LinuxFoundation.ModelContextProtocol.Server.Tool]
        /// The protocol versions this server speaks, in any order. On `initialize` a client asking for another
        /// version gets the newest of these (MCP versions are `YYYY-MM-DD` dates, so the greatest is the newest);
        /// an empty list answers `initialize` with an internal error.
        public var versions: [LinuxFoundation.ModelContextProtocol.Version]

        public init(
            info: LinuxFoundation.ModelContextProtocol.Implementation,
            instructions: String? = nil,
            tools: [LinuxFoundation.ModelContextProtocol.Server.Tool],
            versions: [LinuxFoundation.ModelContextProtocol.Version] = LinuxFoundation.ModelContextProtocol.Version.all
        ) {
            self.info = info
            self.instructions = instructions
            self.tools = tools
            self.versions = versions
        }
    }
}

extension LinuxFoundation.ModelContextProtocol.Server {
    public init(
        name: String,
        // swift-linter:disable:next raw concept
        // REASON: MCP Implementation.version is a free string in the protocol (Version.Semantic and Version.Tools refuse what servers may send); MCP.Implementation holds it raw for the same reason.
        version: String,
        instructions: String? = nil,
        tools: [LinuxFoundation.ModelContextProtocol.Server.Tool]
    ) {
        self.init(
            info: LinuxFoundation.ModelContextProtocol.Implementation(name: name, version: version),
            instructions: instructions,
            tools: tools
        )
    }
}

extension LinuxFoundation.ModelContextProtocol.Server {
    public func respond(to line: String) async -> String? {
        switch await outcome(of: line) {
        case .answer(let response), .refusal(let response):
            return Self.line(response)

        case .none:
            return nil
        }
    }

    /// What the server makes of one message: an answer to a request, a refusal of a message it could not read
    /// as a request (a parse error or an invalid request, with a null id), or nothing for a notification or a
    /// response. Transports read the difference; `respond(to:)` writes both answers the same way.
    package func outcome(of line: String) async -> Outcome {
        let message: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            message = try JSON.Decode.parse(line)
        } catch {
            return .refusal(
                JSON_RPC.Response(
                    id: .null,
                    result: .failure(JSON_RPC.Error(code: .parseError, message: "Parse error"))
                )
            )
        }
        if message.object != nil, message["method"] == nil { return .none }
        let request: JSON_RPC.Request
        do throws(JSON_RPC.Error) {
            request = try JSON_RPC.Request(message)
        } catch {
            return .refusal(JSON_RPC.Response(id: .null, result: .failure(error)))
        }
        guard let id = request.id else { return .none }
        let result: Swift::Result<IETF.RFC.`8259`.Value, JSON_RPC.Error>
        do throws(JSON_RPC.Error) {
            result = .success(try await answer(request))
        } catch {
            result = .failure(error)
        }
        return .answer(JSON_RPC.Response(id: id, result: result))
    }

    func answer(_ request: JSON_RPC.Request) async throws(JSON_RPC.Error) -> IETF.RFC.`8259`.Value {
        switch LinuxFoundation.ModelContextProtocol.Method(rawValue: request.method) {
        case .initialize:
            let requested = try LinuxFoundation.ModelContextProtocol.Initialize.Parameters(request.params?.value).protocolVersion
            guard let newest = versions.max() else {
                throw JSON_RPC.Error(code: .internalError, message: "Server supports no protocol version")
            }
            return LinuxFoundation.ModelContextProtocol.Initialize.Result(
                protocolVersion: versions.contains(requested) ? requested : newest,
                capabilities: LinuxFoundation.ModelContextProtocol.Capabilities(tools: LinuxFoundation.ModelContextProtocol.Capabilities.Tools()),
                serverInfo: info,
                instructions: instructions
            ).value

        case .ping:
            return .object(IETF.RFC.`8259`.Object())

        case .toolsList:
            return LinuxFoundation.ModelContextProtocol.Tool.List.Result(tools: tools.map(\.definition)).value

        case .toolsCall:
            let call = try LinuxFoundation.ModelContextProtocol.Tool.Call(request.params?.value)
            guard let tool = tools.first(where: { $0.definition.name == call.name }) else {
                throw JSON_RPC.Error(code: .invalidParams, message: "Unknown tool: \(call.name)")
            }
            return await tool.call(JSON(.object(call.arguments))).value

        default:
            throw JSON_RPC.Error(code: .methodNotFound, message: "Method not found")
        }
    }

    package static func line(_ response: JSON_RPC.Response) -> String {
        JSON(response.value).serialize()
    }
}
