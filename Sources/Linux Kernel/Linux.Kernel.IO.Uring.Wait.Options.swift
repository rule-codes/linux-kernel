#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Wait {
        @frozen public struct Options: OptionSet {
            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Wait.Options {
        public static let none = Linux.Kernel.IO.Uring.Wait.Options([])
    }

    extension Linux.Kernel.IO.Uring.Wait.Options: Swift.Hashable {}
#endif
