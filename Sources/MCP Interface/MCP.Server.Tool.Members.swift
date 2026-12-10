#if Interface
    public import Interface
    public import MCP

    extension MCP.Server.Tool {
        public protocol Members {
            associatedtype Parent: Interface::Interface.Structured

            static func tools<Root: Interface::Interface.Structured & Sendable>(
                of root: Root,
                below path: Interface::Interface.Path<Root, Parent>,
                descriptions: [MCP.Server.Tool.Description]
            ) -> [MCP.Server.Tool]
        }
    }

    extension Interface::Interface.Empty: MCP.Server.Tool.Members
    where Owner: Interface::Interface.Structured {
        public static func tools<Root: Interface::Interface.Structured & Sendable>(
            of root: Root,
            below path: Interface::Interface.Path<Root, Owner>,
            descriptions: [MCP.Server.Tool.Description]
        ) -> [MCP.Server.Tool] {
            []
        }
    }

    extension Interface::Interface.Cons: MCP.Server.Tool.Members
    where
        Head: Interface::Interface.Member,
        Head.Value.Structure.Operations: MCP.Server.Tool.Operations,
        Head.Value.Structure.Operations.Owner == Head.Value,
        Head.Value.Structure.Members: MCP.Server.Tool.Members,
        Head.Value.Structure.Members.Parent == Head.Value,
        Tail: MCP.Server.Tool.Members,
        Tail.Parent == Head.Owner
    {
        public static func tools<Root: Interface::Interface.Structured & Sendable>(
            of root: Root,
            below path: Interface::Interface.Path<Root, Head.Owner>,
            descriptions: [MCP.Server.Tool.Description]
        ) -> [MCP.Server.Tool] {
            let child = path.appending(Head.self)
            return Head.Value.Structure.Operations.tools(of: root, at: child, descriptions: descriptions)
                + Head.Value.Structure.Members.tools(of: root, below: child, descriptions: descriptions)
                + Tail.tools(of: root, below: path, descriptions: descriptions)
        }
    }
#endif
