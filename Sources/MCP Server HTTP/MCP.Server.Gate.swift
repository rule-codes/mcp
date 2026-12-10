#if HTTP
    public import Byte
    public import MCP
    public import IETF_RFC_6454
    public import IETF_RFC_6750
    public import IETF_RFC_9110

    extension MCP.Server {
        @frozen public struct Gate: Sendable {
            public var refuse: @Sendable (IETF.RFC.`9110`.Message.Request<[Byte]>) async -> IETF.RFC.`9110`.Message.Response<[Byte]>?

            public init(
                refuse:
                    @escaping @Sendable (IETF.RFC.`9110`.Message.Request<[Byte]>) async -> IETF.RFC.`9110`.Message
                    .Response<[Byte]>?
            ) {
                self.refuse = refuse
            }
        }
    }

    extension MCP.Server.Gate {
        public static func bearer(
            realm: String? = nil,
            accepts: @escaping @Sendable (IETF.RFC.`6750`.Bearer) async -> Bool
        ) -> Self {
            Self { request in
                let fields = request.headers[.authorization]
                guard fields.count <= 1 else {
                    return challenge(.badRequest, realm: realm, error: .invalidRequest)
                }
                guard let field = fields.first else {
                    return challenge(.unauthorized, realm: realm, error: nil)
                }
                let bearer: IETF.RFC.`6750`.Bearer
                do throws(IETF.RFC.`6750`.Bearer.Error) {
                    bearer = try IETF.RFC.`6750`.Bearer.parse(from: field.text)
                } catch {
                    return switch error {
                    case .invalidRequest: challenge(.unauthorized, realm: realm, error: nil)
                    case .invalidToken, .insufficientScope: challenge(.unauthorized, realm: realm, error: .invalidToken)
                    }
                }
                guard await accepts(bearer) else {
                    return challenge(.unauthorized, realm: realm, error: .invalidToken)
                }
                return nil
            }
        }

        public static func origin(
            allows: @escaping @Sendable (IETF.RFC.`6454`.Origin) -> Bool
        ) -> Self {
            Self { request in
                let fields = request.headers[.origin]
                guard !fields.isEmpty else { return nil }
                guard fields.count == 1, let origin = IETF.RFC.`6454`.Origin(field: fields[0]), allows(origin) else {
                    return IETF.RFC.`9110`.Message.Response(status: .forbidden, content: [])
                }
                return nil
            }
        }

        public static func origin(_ origins: [IETF.RFC.`6454`.Origin]) -> Self {
            origin { origin in origins.contains { origin.isSame(as: $0) } }
        }

        static func challenge(
            _ status: IETF.RFC.`9110`.Status,
            realm: String?,
            error code: IETF.RFC.`6750`.Bearer.ErrorCode?
        ) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            let challenge = IETF.RFC.`6750`.Bearer.Challenge(realm: realm, error: code)
            let value: IETF.RFC.`9110`.Field.Value
            do throws(IETF.RFC.`9110`.Field.Error) {
                value = try IETF.RFC.`9110`.Field.Value(challenge.wwwAuthenticateHeaderValue())
            } catch {
                value = IETF.RFC.`9110`.Field.Value(
                    unchecked: IETF.RFC.`6750`.Bearer.Challenge(error: code).wwwAuthenticateHeaderValue()
                )
            }
            return IETF.RFC.`9110`.Message.Response(
                status: status,
                headers: [IETF.RFC.`9110`.Field(name: .wwwAuthenticate, value: value)],
                content: []
            )
        }
    }
#endif
