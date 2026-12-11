#if os(Linux)

    import Error

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Event.Poll.Create {

        @frozen public struct Options: OptionSet, Sendable, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Event.Poll.Create.Options {

        public static let none: Self = []

        public static let cloexec = Self(rawValue: Int32(EPOLL_CLOEXEC))
    }

#endif
