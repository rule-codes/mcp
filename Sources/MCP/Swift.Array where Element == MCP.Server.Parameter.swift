public import JSON
public import Linux_Foundation_Model_Context_Protocol

extension Swift.Array where Element == LinuxFoundation.ModelContextProtocol.Server.Parameter {
    /// The JSON Schema of a tool's arguments: an object with one property per parameter, in order, and the names
    /// of the required ones. A name given twice keeps its first parameter.
    public var schema: JSON {
        var seen: Set<String> = []
        var properties: [(String, JSON)] = []
        var required: [JSON] = []
        for parameter in self where seen.insert(parameter.name).inserted {
            properties.append((parameter.name, parameter.json))
            if parameter.isRequired { required.append(.string(parameter.name)) }
        }
        var members: [(String, JSON)] = [("type", .string("object")), ("properties", .object(properties))]
        if !required.isEmpty { members.append(("required", .array(required))) }
        return .object(members)
    }
}
