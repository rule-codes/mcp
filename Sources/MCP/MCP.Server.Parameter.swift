public import JSON
public import Linux_Foundation_Model_Context_Protocol

extension LinuxFoundation.ModelContextProtocol.Server {
    /// One named argument of a tool, as its input schema declares it.
    public struct Parameter: Sendable, Hashable {
        public var name: String
        public var schema: Schema
        public var description: String?
        public var isRequired: Bool

        public init(name: String, schema: Schema, description: String? = nil, isRequired: Bool = true) {
            self.name = name
            self.schema = schema
            self.description = description
            self.isRequired = isRequired
        }
    }
}

extension LinuxFoundation.ModelContextProtocol.Server.Parameter {
    /// The JSON Schema of this parameter's value: its schema, with the description when there is one.
    public var json: JSON {
        guard let description, var members = schema.json.object else { return schema.json }
        members.append((key: "description", value: .string(description)))
        return .object(members.map { ($0.key, $0.value) })
    }
}
