public import JSON

extension JSON.Shape {
    public var schema: JSON {
        switch self {
        case .any:
            return .object([])

        case .string:
            return .object([("type", .string("string"))])

        case .boolean:
            return .object([("type", .string("boolean"))])

        case .integer:
            return .object([("type", .string("integer"))])

        case .number:
            return .object([("type", .string("number"))])

        case .array(let element):
            return .object([("type", .string("array")), ("items", element.schema)])

        case .dictionary(let value):
            return .object([("type", .string("object")), ("additionalProperties", value.schema)])

        case .choice(let values):
            return .object([("type", .string("string")), ("enum", .array(values.map(JSON.string)))])

        case .optional(let wrapped):
            return .object([("anyOf", .array([wrapped.schema, .object([("type", .string("null"))])]))])

        case .object(let members):
            var seen: Set<String> = []
            var properties: [(String, JSON)] = []
            var required: [JSON] = []
            properties.reserveCapacity(members.count)
            required.reserveCapacity(members.count)
            for member in members where seen.insert(member.key).inserted {
                properties.append((member.key, member.schema))
                if member.isRequired { required.append(.string(member.key)) }
            }
            var schema: [(String, JSON)] = [("type", .string("object")), ("properties", .object(properties))]
            if !required.isEmpty { schema.append(("required", .array(required))) }
            return .object(schema)
        }
    }
}
