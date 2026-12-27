#if os(Linux)

    internal import ISO_9945_C_Library

    extension Linux.Kernel.Socket.Shutdown {

        @frozen public struct Mode: RawRepresentable, Equatable, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Socket.Shutdown.Mode {

        public static let read = Self(rawValue: Int32(truncatingIfNeeded: SHUT_RD))

        public static let write = Self(rawValue: Int32(truncatingIfNeeded: SHUT_WR))

        public static let both = Self(rawValue: Int32(truncatingIfNeeded: SHUT_RDWR))
    }

#endif
