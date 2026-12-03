#if os(Linux)

    public import Linux_Kernel
    public import Linux_Kernel_IO_Standard
    import ISO_9945
    extension Linux.Kernel.IO.Uring.Completion.Queue {

        public struct Options: OptionSet, Sendable {
            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Completion.Queue.Options {

        public static let eventDescriptorDisabled = Self(rawValue: 1 << 0)
    }

#endif
