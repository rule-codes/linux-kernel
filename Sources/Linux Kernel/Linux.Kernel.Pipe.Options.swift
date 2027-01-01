#if os(Linux)

    internal import ISO_9945_C_Library

    #if canImport(Glibc) || canImport(Musl)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Pipe {

        @frozen public struct Options: OptionSet {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Pipe.Options {

        public static let closeOnExec = Self(rawValue: O_CLOEXEC)

        public static let nonBlock = Self(rawValue: O_NONBLOCK)

        public static let direct = Self(rawValue: O_DIRECT)
    }

    extension Linux.Kernel.Pipe.Options: Swift.Hashable {}
#endif
