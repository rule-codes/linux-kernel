#if os(Linux)

    import ISO_9945

    extension Linux.Kernel.IO.Uring.Buffer.Ring {

        @frozen public struct Options: OptionSet {
            public let rawValue: UInt16

            @inlinable
            public init(rawValue: UInt16) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Buffer.Ring.Options {

        public static let mapped = Self(rawValue: 1 << 0)

        public static let incremental = Self(rawValue: 1 << 1)
    }

    extension Linux.Kernel.IO.Uring.Buffer.Ring.Options: Swift.Hashable {}
#endif
