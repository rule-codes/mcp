#if Interface
    public import Interface
    import JSON
    public import MCP

    extension Interface::Interface.Operation.Return.Nothing: MCP.Server.Tool.Returning {
        public static func result(of output: Void) -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result {
            LinuxFoundation.ModelContextProtocol.Tool.Call.Result(value: .object([]))
        }
    }
#endif
