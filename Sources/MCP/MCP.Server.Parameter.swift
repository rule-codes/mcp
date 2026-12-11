public import JSON
import Linux_Foundation_Model_Context_Protocol

extension MCP.Server {
    // UNFROZEN: a parameter is a record of schema fields still being designed (defaults, examples).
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

extension MCP.Server.Parameter {
    public var json: JSON {
        guard let description, var members = schema.json.object else { return schema.json }
        members.append((key: "description", value: .string(description)))
        return .object(members.map { ($0.key, $0.value) })
    }
}
