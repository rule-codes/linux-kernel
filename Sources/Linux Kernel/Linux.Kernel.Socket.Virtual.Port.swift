#if os(Linux)

    extension Linux.Kernel.Socket.Virtual {

        @frozen public struct Port: RawRepresentable, Sendable, Equatable, Hashable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Socket.Virtual.Port {

        public static let any = Self(rawValue: .max)
    }

    extension UInt32 {

        public init(_ port: Linux.Kernel.Socket.Virtual.Port) {
            self = port.rawValue
        }
    }

#endif
