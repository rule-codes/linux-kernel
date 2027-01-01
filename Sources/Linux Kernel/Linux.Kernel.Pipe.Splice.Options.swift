#if os(Linux)

    internal import ISO_9945_C_Library
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Pipe.Splice {

        @frozen public struct Options: OptionSet {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Pipe.Splice.Options {

        public static let move = Self(rawValue: UInt32(truncatingIfNeeded: SPLICE_F_MOVE))

        public static let nonblock = Self(rawValue: UInt32(truncatingIfNeeded: SPLICE_F_NONBLOCK))

        public static let more = Self(rawValue: UInt32(truncatingIfNeeded: SPLICE_F_MORE))
    }

    extension Linux.Kernel.Pipe.Splice.Options: Swift.Hashable {}
#endif
