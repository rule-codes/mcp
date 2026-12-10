#if Interface
    import IETF_RFC_8259
    public import Interface
    public import JSON
    public import MCP
    public import Operation

    extension MCP.Server.Tool {
        public protocol Operations {
            associatedtype Owner: Interface::Interface.Structured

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
        Head.Returned: MCP.Server.Tool.Returning,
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
                let input: Head.Input
                do throws(JSON.Error) {
                    input = try Head.Input.deserialize(arguments)
                } catch {
                    return .failure("invalid arguments: \(error)")
                }
                do throws(Head.Failure) {
                    return Head.Returned.result(of: try await Head.run(path.child(of: root), input))
                } catch {
                    return .failure("\(error)")
                }
            }
        }
    }
#endif
