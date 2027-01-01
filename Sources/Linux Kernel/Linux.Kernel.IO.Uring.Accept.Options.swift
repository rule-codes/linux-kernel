#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Accept {

        @frozen public struct Options: OptionSet {
            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Accept.Options {

        public static let multishot = Self(rawValue: 1 << 0)

        public static let dontWait = Self(rawValue: 1 << 1)

        public static let pollFirst = Self(rawValue: 1 << 2)
    }

    extension Linux.Kernel.IO.Uring.Accept.Options: Swift.Hashable {}
#endif
