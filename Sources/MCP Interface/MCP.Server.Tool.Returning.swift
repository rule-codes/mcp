#if Interface
    public import MCP

    extension MCP.Server.Tool {
        public protocol Returning {
            associatedtype Output

            static func result(of output: Output) -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result
        }
    }
#endif
