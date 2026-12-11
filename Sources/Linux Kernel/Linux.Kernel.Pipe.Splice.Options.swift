#if os(Linux)

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Pipe.Splice {

        @frozen public struct Options: OptionSet, Sendable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Pipe.Splice.Options {

        public static let move = Self(rawValue: UInt32(SPLICE_F_MOVE))

        public static let nonblock = Self(rawValue: UInt32(SPLICE_F_NONBLOCK))

        public static let more = Self(rawValue: UInt32(SPLICE_F_MORE))
    }

#endif
