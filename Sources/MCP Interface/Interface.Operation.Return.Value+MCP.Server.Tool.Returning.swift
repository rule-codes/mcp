#if Interface
    public import Interface
    public import JSON
    public import MCP

    extension Interface::Interface.Operation.Return.Value: MCP.Server.Tool.Returning
    where Output: JSON.Serializable {
        public static func result(of output: Output) -> LinuxFoundation.ModelContextProtocol.Tool.Call.Result {
            let value = Output.serialize(output)
            guard value.isObject else {
                return LinuxFoundation.ModelContextProtocol.Tool.Call.Result(content: [.text(value.serialize())])
            }
            return LinuxFoundation.ModelContextProtocol.Tool.Call.Result(value: value)
        }
    }
#endif
