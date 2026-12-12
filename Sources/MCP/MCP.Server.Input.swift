public import JSON
public import Linux_Foundation_Model_Context_Protocol

extension MCP.Server {
    public protocol Input: JSON.Coded, Sendable {
        static var parameters: [MCP.Server.Parameter] { get }
    }
}

extension MCP.Server.Schema {
    public static func choice<E: CaseIterable & RawRepresentable>(
        of _: E.Type
    ) -> Self where E.RawValue == String {
        .choice(E.allCases.map(\.rawValue))
    }
}

extension MCP.Server.Tool {
    public init<Input: MCP.Server.Input>(
        name: String,
        description: String,
        input _: Input.Type = Input.self,
        environment: Environment,
        call: @escaping @Sendable (Input) async -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result
    ) {
        let annotations = LinuxFoundation.ModelContextProtocol.Tool.Annotations(
            readOnlyHint: environment == .unmodified,
            destructiveHint: false,
            openWorldHint: false
        )
        self.init(
            name: name,
            description: description,
            parameters: Input.parameters,
            annotations: annotations
        ) { arguments in
            let decoded: Input
            do throws(JSON.Error) {
                decoded = try Input.coder.parse(arguments.serialize())
            } catch {
                return .failure("invalid arguments: \(error)")
            }
            return await call(decoded)
        }
    }

    public init<Input: MCP.Server.Input, Output: JSON.Coded, Failure: Swift.Error>(
        name: String,
        description: String,
        input _: Input.Type = Input.self,
        environment: Environment,
        layout: LinuxFoundation.ModelContextProtocol.Tool.Call.Result.Layout = .compact,
        call: @escaping @Sendable (Input) async throws(Failure) -> Output
    ) {
        self.init(
            name: name,
            description: description,
            input: Input.self,
            environment: environment
        ) { (decoded: Input) in
            do throws(Failure) {
                let output = try await call(decoded)
                var bytes: [UInt8] = []
                do throws(JSON.Error) {
                    try Output.coder.serialize(output, into: &bytes)
                    return LinuxFoundation.ModelContextProtocol.Tool.Call.Result(
                        value: try JSON.parse(String(decoding: bytes, as: UTF8.self)),
                        layout: layout
                    )
                } catch {
                    return .failure("invalid output: \(error)")
                }
            } catch {
                return .failure("\(error)")
            }
        }
    }
}
