public import JSON
public import Linux_Foundation_Model_Context_Protocol

extension LinuxFoundation.ModelContextProtocol.Server {
    /// The JSON type of a tool parameter's value.
    public indirect enum Schema: Sendable, Hashable {
        case string
        case integer
        case number
        case boolean
        /// A string that is one of the given values.
        case choice([String])
        /// An array whose elements all have one schema.
        case array(Schema)
        /// A JSON object with no further schema.
        case object
    }
}

extension LinuxFoundation.ModelContextProtocol.Server.Schema {
    /// This schema as JSON Schema.
    public var json: JSON {
        switch self {
        case .string: .object([("type", .string("string"))])
        case .integer: .object([("type", .string("integer"))])
        case .number: .object([("type", .string("number"))])
        case .boolean: .object([("type", .string("boolean"))])
        case .choice(let values): .object([("type", .string("string")), ("enum", .array(values.map(JSON.string)))])
        case .array(let element): .object([("type", .string("array")), ("items", element.json)])
        case .object: .object([("type", .string("object"))])
        }
    }
}
