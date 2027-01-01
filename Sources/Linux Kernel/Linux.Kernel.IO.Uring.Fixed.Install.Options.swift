#if os(Linux)

    private let _IORING_FIXED_FD_NO_CLOEXEC: UInt32 = 1 << 0

    extension Linux.Kernel.IO.Uring.Fixed.Install {

        @frozen public struct Options: OptionSet {
            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Fixed.Install.Options {

        public static let noCloseOnExec = Self(rawValue: _IORING_FIXED_FD_NO_CLOEXEC)
    }

    extension Linux.Kernel.IO.Uring.Fixed.Install.Options: Swift.Hashable {}
#endif
