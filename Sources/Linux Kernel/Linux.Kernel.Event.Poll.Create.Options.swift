#if os(Linux)

    import Error

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Event.Poll.Create {

        @frozen public struct Options: OptionSet, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.Event.Poll.Create.Options {

        public static let none: Self = []

        public static let cloexec = Self(rawValue: Int32(truncatingIfNeeded: EPOLL_CLOEXEC))
    }

#endif
