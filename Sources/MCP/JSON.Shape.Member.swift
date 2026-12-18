public import JSON

extension JSON.Shape.Member {
    public var schema: JSON {
        guard let description, let members = shape.schema.object else { return shape.schema }
        return .object(members.map { ($0.key, $0.value) } + [("description", .string(description))])
    }
}
