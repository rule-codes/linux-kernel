#if os(Linux)

    import ISO_9945
    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO.Uring {

        @frozen public enum Clock: Sendable, Hashable {

            case monotonic

            case boottime

            case realtime
        }
    }

    extension Linux.Kernel.IO.Uring.Clock {

        @usableFromInline
        var timeoutBits: UInt32 {
            switch self {
            case .monotonic: 0
            case .boottime: UInt32(IORING_TIMEOUT_BOOTTIME)
            case .realtime: UInt32(IORING_TIMEOUT_REALTIME)
            }
        }
    }

#endif
