#if Interface
    import IETF_RFC_8259
    public import Interface
    public import JSON
    public import JSON_Operation
    public import MCP
    public import Operation

    extension MCP.Server.Tool {
        public protocol Operations: Interface::Interface.List.Operations {
            static func tools<Root: Interface::Interface.Structured & Sendable>(
                of root: Root,
                at path: Interface::Interface.Path<Root, Owner>,
                descriptions: [MCP.Server.Tool.Description]
            ) -> [MCP.Server.Tool]
        }
    }

    extension Interface::Interface.Empty: MCP.Server.Tool.Operations
    where Owner: Interface::Interface.Structured {
        public static func tools<Root: Interface::Interface.Structured & Sendable>(
            of root: Root,
            at path: Interface::Interface.Path<Root, Owner>,
            descriptions: [MCP.Server.Tool.Description]
        ) -> [MCP.Server.Tool] {
            []
        }
    }

    extension Interface::Interface.Cons: MCP.Server.Tool.Operations
    where
        Head: Interface::Interface.Operation.Declared,
        Head.Input: JSON.Coded,
        Head.Returned: JSON.Service.Returning,
        Head.Returned.Output == Head.Output,
        Tail: MCP.Server.Tool.Operations,
        Tail.Owner == Head.Owner
    {
        public static func tools<Root: Interface::Interface.Structured & Sendable>(
            of root: Root,
            at path: Interface::Interface.Path<Root, Head.Owner>,
            descriptions: [MCP.Server.Tool.Description]
        ) -> [MCP.Server.Tool] {
            [tool(of: root, at: path, descriptions: descriptions)] + Tail.tools(of: root, at: path, descriptions: descriptions)
        }

        static func tool<Root: Interface::Interface.Structured & Sendable>(
            of root: Root,
            at path: Interface::Interface.Path<Root, Head.Owner>,
            descriptions: [MCP.Server.Tool.Description]
        ) -> MCP.Server.Tool {
            let shape = Head.Input.coder.shape
            let schema: JSON =
                if case .object = shape {
                    shape.schema
                } else {
                    .object([("type", .string("object"))])
                }
            let description = descriptions.first {
                $0.operation == ObjectIdentifier(Head.self) && ($0.names == nil || $0.names == path.names)
            }
            return MCP.Server.Tool(
                definition: LinuxFoundation.ModelContextProtocol.Tool(
                    name: (path.names + [Head.name]).joined(separator: "_"),
                    description: description?.text,
                    inputSchema: IETF.RFC.`8259`.Value(schema)
                )
            ) { arguments in
                switch await Head.serve(arguments, on: path.child(of: root)) {
                case .invalid(let error):
                    return .failure("invalid arguments: \(error)")

                case .failed(let error):
                    return .failure("\(error)")

                case .returned(.none):
                    return LinuxFoundation.ModelContextProtocol.Tool.Call.Result(value: .object([]))

                case .returned(.some(let value)):
                    guard value.isObject else {
                        return LinuxFoundation.ModelContextProtocol.Tool.Call.Result(content: [.text(value.serialize())])
                    }
                    return LinuxFoundation.ModelContextProtocol.Tool.Call.Result(value: value)
                }
            }
        }
    }
#endif
