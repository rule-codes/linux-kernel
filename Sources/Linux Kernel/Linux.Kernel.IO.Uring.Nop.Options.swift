#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Nop {

        @frozen public struct Options: OptionSet, Sendable {
            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Nop.Options {

        public static let injectResult = Self(rawValue: 1 << 0)
    }

#endif
