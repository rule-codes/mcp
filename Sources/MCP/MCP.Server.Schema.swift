public import JSON
import Linux_Foundation_Model_Context_Protocol

extension MCP.Server {
    // UNFROZEN: a list of JSON Schema kinds that will grow.
    public indirect enum Schema: Sendable, Hashable {
        case string
        case integer
        case number
        case boolean
        case choice([String])
        case array(Schema)
        case object
    }
}

extension MCP.Server.Schema {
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
