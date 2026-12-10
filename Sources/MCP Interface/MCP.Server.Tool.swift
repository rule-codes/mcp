#if Interface
    public import Interface
    public import MCP

    extension MCP.Server.Tool {
        public static func tools<Root: Interface::Interface.Structured & Sendable>(
            of implementation: Root,
            descriptions: [Description] = []
        ) -> [Self]
        where
            Root.Structure.Operations: Operations,
            Root.Structure.Operations.Owner == Root,
            Root.Structure.Members: Members,
            Root.Structure.Members.Parent == Root
        {
            Root.Structure.Operations.tools(of: implementation, at: .root, descriptions: descriptions)
                + Root.Structure.Members.tools(of: implementation, below: .root, descriptions: descriptions)
        }
    }
#endif
