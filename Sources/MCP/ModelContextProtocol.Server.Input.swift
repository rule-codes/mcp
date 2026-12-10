public import JSON
public import Linux_Foundation_Model_Context_Protocol

extension ModelContextProtocol.Server {
    /// A typed tool input whose JSON Schema parameters are declared alongside its `JSON.Serializable` decoding.
    public protocol Input: JSON.Serializable, Sendable {
        static var parameters: [ModelContextProtocol.Server.Parameter] { get }
    }

    /// Empty input for tools that take no arguments.
    public struct Empty: Input, Equatable, Hashable {
        public static var parameters: [ModelContextProtocol.Server.Parameter] { [] }

        public init() {}

        public static func serialize(_ value: Self) -> JSON {
            .object([])
        }

        public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
            Self()
        }
    }
}

extension ModelContextProtocol.Server.Schema {
    /// A string choice schema derived from a `CaseIterable` string-backed enum.
    public static func choice<E: CaseIterable & RawRepresentable>(
        of _: E.Type
    ) -> Self where E.RawValue == String {
        .choice(E.allCases.map(\.rawValue))
    }
}

extension ModelContextProtocol.Server.Tool {
    /// A typed tool whose input schema is derived from `Input.parameters` and whose arguments are decoded into `Input`.
    public init<Input: ModelContextProtocol.Server.Input>(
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
                decoded = try Input(json: arguments)
            } catch {
                return .failure("invalid arguments: \(error)")
            }
            return await call(decoded)
        }
    }

    /// A typed tool that decodes `Input`, runs a throwing handler returning a `JSON.Serializable` `Output`,
    /// and encodes the result (or error) into an MCP tool result.
    public init<Input: ModelContextProtocol.Server.Input, Output: JSON.Serializable, Failure: Swift.Error>(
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
                return LinuxFoundation.ModelContextProtocol.Tool.Call.Result(
                    value: output.json,
                    layout: layout
                )
            } catch {
                return .failure("\(error)")
            }
        }
    }
}
