#if os(Linux)

    private let _IORING_MSG_RING_CQE_SKIP: UInt32 = 1 << 0

    private let _IORING_MSG_RING_FLAGS_PASS: UInt32 = 1 << 1

    extension Linux.Kernel.IO.Uring.Message {

        @frozen public struct Options: OptionSet {
            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Message.Options {

        public static let cqeSkip = Self(rawValue: _IORING_MSG_RING_CQE_SKIP)

        public static let flagsPass = Self(rawValue: _IORING_MSG_RING_FLAGS_PASS)
    }

    extension Linux.Kernel.IO.Uring.Message.Options: Swift.Hashable {}
#endif
