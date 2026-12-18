#if Interface
    import Interface
    import JSON
    import MCP
    import MCP_Interface
    import Synchronization
    import Testing

    enum `MCP Interface Tests` {}

    extension `MCP Interface Tests` {
        static func server(
            log: Depot.Log = Depot.Log(),
            descriptions: [MCP.Server.Tool.Description] = []
        ) -> MCP.Server {
            MCP.Server(
                name: "depot",
                version: "1.0.0",
                tools: MCP.Server.Tool.tools(of: Depot.API.fake(log: log), descriptions: descriptions)
            )
        }

        static func call(
            _ name: String,
            _ arguments: String,
            on server: MCP.Server = server()
        ) async throws(JSON.Error) -> JSON {
            let line = #"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"\#(name)","arguments":\#(arguments)}}"#
            guard let response = await server.respond(to: line) else { return JSON.null }
            return try JSON.parse(response).result
        }

        static func list(_ server: MCP.Server = server()) async throws(JSON.Error) -> [JSON] {
            let line = #"{"jsonrpc":"2.0","id":1,"method":"tools/list"}"#
            guard let response = await server.respond(to: line) else { return [] }
            return try JSON.parse(response).result.tools.array ?? []
        }

        @Suite
        struct Test {
            @Test
            func `An interface gives one tool per operation, its own first and then each child's, named by the path`() async throws {
                let tools = try await `MCP Interface Tests`.list()
                #expect(tools.map { String($0.name) } == ["ping", "parcels_create", "parcels_retrieve", "parcels_cancel", "parcels_labels"])
                #expect(tools.allSatisfy { $0.description == JSON.null && $0.annotations == JSON.null })
            }

            @Test
            func `A tool's schema is the keys its input's coder reads, with the required ones listed`() async throws {
                let tools = try await `MCP Interface Tests`.list()
                #expect(
                    tools[1].inputSchema
                        == (try JSON.parse(
                            #"""
                            {"type":"object","properties":{"draft":{"type":"object","properties":{"label":{"type":"string"},"weight":{"type":"integer"}},"required":["label","weight"]},"rush_order":{"anyOf":[{"type":"boolean"},{"type":"null"}]}},"required":["draft"]}
                            """#
                        ))
                )
                #expect(tools[0].inputSchema == (try JSON.parse(#"{"type":"object","properties":{}}"#)))
                #expect(
                    tools[4].inputSchema
                        == (try JSON.parse(#"{"type":"object","properties":{"heavier_than":{"type":"integer"}},"required":["heavier_than"]}"#))
                )
            }

            @Test
            func `A call reads its arguments by the listed keys and returns the output as structured content and text`() async throws {
                let created = try await `MCP Interface Tests`.call("parcels_create", #"{"draft":{"label":"lamp","weight":2},"rush_order":true}"#)
                #expect(Bool(created.isError) == false)
                #expect(created.structuredContent == (try JSON.parse(#"{"id":"p-1","label":"lamp","weight":2,"rush_order":true}"#)))
                #expect(try JSON.parse(String(created.content[0].text)) == created.structuredContent)

                let plain = try await `MCP Interface Tests`.call("parcels_create", #"{"draft":{"label":"lamp","weight":2}}"#)
                #expect(plain.structuredContent == (try JSON.parse(#"{"id":"p-1","label":"lamp","weight":2}"#)))

                let retrieved = try await `MCP Interface Tests`.call("parcels_retrieve", #"{"id":"p-7"}"#)
                #expect(String(retrieved.structuredContent.label) == "books")
            }

            @Test
            func `An output that is not a JSON object is text alone`() async throws {
                let ping = try await `MCP Interface Tests`.call("ping", "{}")
                #expect(Bool(ping.isError) == false)
                #expect(String(ping.content[0].text) == "true")
                #expect(ping.structuredContent == JSON.null)

                let labels = try await `MCP Interface Tests`.call("parcels_labels", #"{"heavier_than":1}"#)
                #expect(String(labels.content[0].text) == #"["books","lamp"]"#)
                #expect(labels.structuredContent == JSON.null)
            }

            @Test
            func `An operation with no output runs and returns the empty object`() async throws {
                let log = Depot.Log()
                let result = try await `MCP Interface Tests`.call("parcels_cancel", #"{"id":"p-7"}"#, on: `MCP Interface Tests`.server(log: log))
                #expect(Bool(result.isError) == false)
                #expect(result.structuredContent == (try JSON.parse("{}")))
                #expect(log.cancelled.withLock { $0 } == ["p-7"])
            }

            @Test
            func `A thrown failure and arguments the coder refuses are failed results, not protocol errors`() async throws {
                let log = Depot.Log()
                let server = `MCP Interface Tests`.server(log: log)
                let missing = try await `MCP Interface Tests`.call("parcels_retrieve", #"{"id":"none"}"#, on: server)
                #expect(Bool(missing.isError) == true)
                #expect(String(missing.structuredContent.error) == #"missing("none")"#)

                let refused = try await `MCP Interface Tests`.call("parcels_cancel", #"{"id":"none"}"#, on: server)
                #expect(Bool(refused.isError) == true)
                #expect(log.cancelled.withLock { $0 }.isEmpty)

                let unread = try await `MCP Interface Tests`.call("parcels_retrieve", #"{"identifier":"p-7"}"#, on: server)
                #expect(Bool(unread.isError) == true)
                #expect(String(unread.structuredContent.error).hasPrefix("invalid arguments: "))
            }

            @Test
            func `A description is a value given per operation`() async throws {
                let server = `MCP Interface Tests`.server(descriptions: [
                    MCP.Server.Tool.Description(Depot.Parcels.Retrieve.self, "Reads one parcel by its id."),
                    MCP.Server.Tool.Description(Depot.API.Ping.self, under: ["elsewhere"], "Never used."),
                    MCP.Server.Tool.Description(Depot.Parcels.Cancel.self, under: ["parcels"], "Cancels one parcel."),
                ])
                let tools = try await `MCP Interface Tests`.list(server)
                #expect(String(tools[2].description) == "Reads one parcel by its id.")
                #expect(String(tools[3].description) == "Cancels one parcel.")
                #expect(tools[0].description == JSON.null && tools[1].description == JSON.null && tools[4].description == JSON.null)
            }

            @Test
            func `One operation gives one tool, its name led by the description's prefix and its annotations by its environment`() async throws {
                let api = Depot.API.fake(log: Depot.Log())
                let ping = MCP.Server.Tool(
                    Depot.API.Ping.self,
                    of: api,
                    MCP.Server.Tool.Description(Depot.API.Ping.self, prefix: "depot", environment: .unmodified, "Answers whether the depot is up.")
                )
                #expect(ping.definition.name == "depot_ping")
                #expect(ping.definition.description == "Answers whether the depot is up.")
                #expect(ping.definition.annotations?.readOnlyHint == true)
                let plain = MCP.Server.Tool(Depot.API.Ping.self, of: api)
                #expect(plain.definition.name == "ping")
                #expect(plain.definition.annotations == nil)
                let answer = await ping.call(.object([]))
                #expect(answer.isError != true)
            }

            @Test
            func `A member's description and a choice of values are in the schema`() throws {
                let shape = JSON.Shape.object([
                    JSON.Shape.Member(key: "size", shape: .choice(["small", "large"]), isRequired: true, description: "How large.")
                ])
                #expect(
                    shape.schema
                        == (try JSON.parse(
                            #"{"type":"object","properties":{"size":{"type":"string","enum":["small","large"],"description":"How large."}},"required":["size"]}"#
                        ))
                )
            }
        }
    }
#endif
