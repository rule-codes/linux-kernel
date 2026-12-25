#if os(Linux)

    extension Linux.Kernel.Socket.Virtual {

        @frozen public struct Context: RawRepresentable, Sendable, Equatable, Hashable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Socket.Virtual.Context {

        public static let any = Self(rawValue: .max)

        public static let hypervisor = Self(rawValue: 0)

        public static let local = Self(rawValue: 1)

        public static let host = Self(rawValue: 2)
    }

    extension UInt32 {

        public init(_ context: Linux.Kernel.Socket.Virtual.Context) {
            self = context.rawValue
        }
    }

#endif
